import SwiftUI

struct TimerScreen: View {
    @Environment(ArtworkSubscription.self) private var subscription
    @AppStorage("configuredDuration") private var configuredDuration = 120
    @State private var artwork = ArtworkSelection(preferences: TimerPreferences.defaults)
    @State private var showingCustomization = false
    @State private var session = TimerSession()
    @State private var sampledAt: TimeInterval = 0

    private static let clockOrigin = ContinuousClock.now
    private let now: @MainActor () -> TimeInterval

    #if DEBUG
    @State private var testTime: TimeInterval? = ProcessInfo.processInfo.arguments.contains("-UITestClock") ? 0 : nil
    @State private var showingTestClock = false
    @State private var testClockAdvance = ""
    #endif

    init(now: @escaping @MainActor () -> TimeInterval = Self.monotonicTime) {
        self.now = now
    }

    var body: some View {
        let sample = session.sample(at: sampledAt)
        let image = artwork.selected(for: .image, access: subscription.access)
        let background = artwork.selected(for: .background, access: subscription.access)
        TimerLayout {
            Image(image.asset, label: Text(image.name))
                .resizable()
                .scaledToFill()
        } panel: {
            if sample.phase == .ready {
                VStack(spacing: 12) {
                    ReadyPanel(duration: $configuredDuration, start: start)
                    ArtworkSetupActions(
                        customize: { showingCustomization = true },
                        shuffle: { artwork.shuffle(access: subscription.access) }
                    )
                }
            } else {
                SessionPanel(
                    phase: sample.phase,
                    displayedSeconds: sample.displayedSeconds,
                    start: start,
                    pause: pause,
                    resume: resume,
                    stop: { session.stop() }
                )
            }
        }
        .background {
            TimerBackdrop(asset: background.asset, label: background.name)
        }
        .tint(Color.accentColor)
        .sheet(isPresented: $showingCustomization) {
            ArtworkCustomization(selection: artwork)
        }
        .onChange(of: session.phase, announceTransition)
        .task(id: session.phase) {
            while session.phase == .running, !Task.isCancelled {
                refresh(at: readTime())
                try? await Task.sleep(for: .milliseconds(16))
            }
        }
        #if DEBUG
        .overlay(alignment: .topTrailing) {
            if testTime != nil {
                Button("Test clock") {
                    testClockAdvance = ""
                    showingTestClock = true
                }
                .buttonStyle(.bordered)
                .padding(.horizontal)
            }
        }
        .alert("Test clock", isPresented: $showingTestClock) {
            TextField("Seconds to advance", text: $testClockAdvance)
                .keyboardType(.decimalPad)
            Button("Advance", action: advanceTestClock)
            Button("Cancel", role: .cancel) {}
        }
        #endif
    }

    private static func monotonicTime() -> TimeInterval {
        let components = clockOrigin.duration(to: .now).components
        return TimeInterval(components.seconds) + TimeInterval(components.attoseconds) / 1e18
    }

    private func readTime() -> TimeInterval {
        #if DEBUG
        if let testTime { return testTime }
        #endif
        return now()
    }

    private func refresh(at instant: TimeInterval) {
        session.reconcile(at: instant)
        sampledAt = instant
    }

    private func start() {
        let instant = readTime()
        session.start(duration: configuredDuration, at: instant)
        refresh(at: instant)
    }

    private func pause() {
        let instant = readTime()
        session.pause(at: instant)
        refresh(at: instant)
    }

    private func resume() {
        let instant = readTime()
        session.resume(at: instant)
        refresh(at: instant)
    }

    private func announceTransition(from oldPhase: TimerSession.Phase, to phase: TimerSession.Phase) {
        let announcement: String
        switch phase {
        case .ready: return
        case .running:
            announcement = oldPhase == .paused ? String(localized: "Timer resumed") : String(localized: "Timer started")
        case .paused:
            announcement = String(localized: "Timer paused")
        case .finished:
            announcement = String(localized: "Time’s up!")
        }
        AccessibilityNotification.Announcement(announcement).post()
    }

    #if DEBUG
    private func advanceTestClock() {
        guard let testTime, let advance = TimeInterval(testClockAdvance), advance.isFinite, advance >= 0 else {
            return
        }
        let instant = testTime + advance
        guard instant.isFinite else { return }
        self.testTime = instant
        refresh(at: instant)
    }
    #endif
}

struct ReadyPanel: View {
    @Binding var duration: Int
    let start: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(spacing: 8) {
            Text("Ready")
                .font(.title2.weight(.semibold))
                .accessibilityAddTraits(.isHeader)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: dynamicTypeSize.isAccessibilitySize ? 2 : 4), spacing: 4) {
                preset("10 sec", seconds: 10)
                preset("1 min", seconds: 60)
                preset("2 min", seconds: 120)
                preset("5 min", seconds: 300)
            }

            DurationPicker(duration: $duration)

            Button(action: start) {
                Text("Start")
                    .frame(maxWidth: .infinity, minHeight: 36)
            }
            .buttonStyle(.borderedProminent)
            .disabled(duration == 0)

            Text("🎀")
                .font(.title)
                .accessibilityLabel("Bow")
        }
    }

    private func preset(_ title: LocalizedStringKey, seconds: Int) -> some View {
        Button {
            duration = seconds
        } label: {
            Text(title)
                .frame(maxWidth: .infinity, minHeight: 34)
        }
        .font(.subheadline.weight(.medium))
        .buttonStyle(.bordered)
    }
}
