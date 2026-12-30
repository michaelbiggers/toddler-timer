import SwiftUI
import UIKit

struct TimerScreen: View {
    @Environment(ArtworkSubscription.self) private var subscription
    @AppStorage("playFinaleOnStop") private var playFinaleOnStop = false
    @AppStorage("showHours") private var showHours = false
    @AppStorage("configuredDuration") private var configuredDuration = 120
    @AppStorage("selectedCelebration") private var celebration = Celebration.bow
    @AppStorage("finalePlacement") private var finalePlacement = FinalePlacement.inFront
    @AppStorage("reduceCelebrationMotion") private var reduceCelebrationMotion = false
    @Environment(\.accessibilityReduceMotion) private var accessibilityReduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var sessionArtwork: (image: Artwork, background: Artwork)?
    @State private var artwork = ArtworkSelection(preferences: TimerPreferences.defaults)
    @State private var customization: ArtworkCustomization.Category?
    @State private var showingSettings = false
    @State private var session = TimerSession()
    @State private var sampledAt: TimeInterval = 0
    @State private var celebrationStartedAt: TimeInterval?

    private static let clockOrigin = ContinuousClock.now
    private let now: @MainActor () -> TimeInterval

    #if DEBUG
    @State private var testTime: TimeInterval = 0
    private let testClockSteps = (ProcessInfo.processInfo.environment["UITestClockSteps"] ?? "")
        .split(separator: ",").map(String.init)
    #endif

    init(now: @escaping @MainActor () -> TimeInterval = Self.monotonicTime) {
        self.now = now
    }

    var body: some View {
        let sample = session.sample(at: sampledAt)
        let image = sessionArtwork?.image ?? artwork.selected(for: .image, access: subscription.access)
        let background = sessionArtwork?.background ?? artwork.selected(for: .background, access: subscription.access)
        TimerLayout(countingDown: sample.phase.allowsSkipping) {
            if sample.phase == .ready {
                Button {
                    customization = .image
                } label: {
                    TimerPortrait(image: image, sample: sample)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Change character")
                .accessibilityValue(Text(image.name))
            } else {
                TimerPortrait(image: image, sample: sample)
            }
        } panel: {
            if sample.phase == .ready {
                VStack(spacing: 12) {
                    ReadyPanel(duration: $configuredDuration, showHours: showHours, celebration: celebration, start: start) {
                        customization = .celebration
                    }
                    ArtworkSetupActions(
                        customize: { customization = .image },
                        shuffle: { artwork.shuffle(access: subscription.access) }
                    )
                }
            } else {
                SessionPanel(
                    sample: sample,
                    start: start,
                    pause: pause,
                    resume: resume,
                    stop: stop,
                    skip: skip
                )
            }
        }
        .overlay {
            if showsFinaleInFront { finale }
        }
        .background {
            if !showsFinaleInFront { finale }
        }
        .background {
            TimerBackdrop(asset: background.asset, label: background.name)
        }
        .overlay(alignment: .topTrailing) {
            if sample.phase == .ready {
                Button {
                    showingSettings = true
                } label: {
                    Label("Settings", systemImage: "gearshape")
                        .labelStyle(.iconOnly)
                        .font(.title3.weight(.semibold))
                        .frame(width: 44, height: 44)
                        .foregroundStyle(TimerPalette.ink)
                        .background(TimerPalette.panel, in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .padding(.top, 8)
                .padding(.trailing, 16)
            }
        }
        .tint(Color.accentColor)
        .sheet(item: $customization) { category in
            ArtworkCustomization(category: category, selection: artwork)
        }
        .sheet(isPresented: $showingSettings) {
            TimerSettings(showHours: $showHours, playFinaleOnStop: $playFinaleOnStop)
        }
        .onChange(of: showHours, initial: true) {
            if !showHours && configuredDuration >= 3_600 {
                configuredDuration %= 3_600
            }
        }
        .onChange(of: subscription.access, initial: true) {
            if session.phase == .ready {
                artwork.replaceUnavailable(access: subscription.access)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
            refresh(at: readTime())
        }
        .onChange(of: scenePhase, initial: true) {
            if scenePhase == .active { refresh(at: readTime()) }
        }
        .onChange(of: scenePhase == .active && session.phase == .running, initial: true) {
            UIApplication.shared.isIdleTimerDisabled = scenePhase == .active && session.phase == .running
        }
        .onChange(of: session.phase, announceTransition)
        .task(id: scenePhase == .active ? session.phase : .ready) {
            guard scenePhase == .active else { return }
            while !Task.isCancelled, session.phase == .running || isPlayingCelebration {
                refresh(at: readTime())
                try? await Task.sleep(for: .milliseconds(16))
            }
        }
        #if DEBUG
        .overlay(alignment: .topTrailing) {
            if subscription.canSimulateExpiry {
                Button("Expire artwork access", action: subscription.simulateExpiry)
                    .buttonStyle(.bordered)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .overlay(alignment: .topTrailing) {
            if !testClockSteps.isEmpty {
                Menu("Test clock") {
                    ForEach(testClockSteps, id: \.self) { step in
                        Button("Advance \(step) seconds") { advanceTestClock(by: step) }
                    }
                }
                .buttonStyle(.bordered)
                .padding(.trailing, sample.phase == .ready ? 68 : 16)
            }
        }
        #endif
    }

    private var showsFinaleInFront: Bool {
        finalePlacement == .inFront && !reduceMotion
    }

    @ViewBuilder
    private var finale: some View {
        if let celebrationElapsed, reduceMotion || celebrationElapsed < CelebrationEffect.duration {
            CelebrationEffect(
                celebration: celebration,
                elapsed: celebrationElapsed,
                reduceMotion: reduceMotion,
                accessibilityName: Text("\(Text(celebration.name)) finale")
            )
            .ignoresSafeArea()
        }
    }

    private var reduceMotion: Bool {
        reduceCelebrationMotion || accessibilityReduceMotion
    }

    private var celebrationElapsed: TimeInterval? {
        celebrationStartedAt.map { sampledAt - $0 }
    }

    private var isPlayingCelebration: Bool {
        guard let celebrationElapsed else { return false }
        return celebrationElapsed < CelebrationEffect.duration
    }

    private static func monotonicTime() -> TimeInterval {
        let components = clockOrigin.duration(to: .now).components
        return TimeInterval(components.seconds) + TimeInterval(components.attoseconds) / 1e18
    }

    private func readTime() -> TimeInterval {
        #if DEBUG
        if !testClockSteps.isEmpty { return testTime }
        #endif
        return now()
    }

    private func refresh(at instant: TimeInterval) {
        session.reconcile(at: instant)
        if session.phase == .finished {
            celebrationStartedAt = celebrationStartedAt ?? instant
        } else {
            celebrationStartedAt = nil
        }
        sampledAt = instant
    }

    private func start() {
        let replacedArtwork = artwork.replaceUnavailable(access: subscription.access)
        if session.phase == .finished && replacedArtwork {
            stop()
            return
        }
        sessionArtwork = (
            artwork.selected(for: .image, access: subscription.access),
            artwork.selected(for: .background, access: subscription.access)
        )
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

    private func skip(_ direction: TimerSession.SkipDirection) {
        let instant = readTime()
        session.skip(direction, at: instant)
        refresh(at: instant)
        let sample = session.sample(at: instant)
        if sample.phase.allowsSkipping {
            AccessibilityNotification.Announcement(sample.spokenTime).post()
        }
    }

    private func stop() {
        session.stop(playFinale: playFinaleOnStop)
        if session.phase == .ready {
            sessionArtwork = nil
            artwork.replaceUnavailable(access: subscription.access)
        }
        refresh(at: readTime())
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
    private func advanceTestClock(by step: String) {
        guard let advance = TimeInterval(step), advance.isFinite, advance >= 0 else {
            return
        }
        let instant = testTime + advance
        guard instant.isFinite else { return }
        testTime = instant
        refresh(at: instant)
    }
    #endif
}

struct ReadyPanel: View {
    @Binding var duration: Int
    let showHours: Bool
    let celebration: Celebration
    let start: () -> Void
    let customizeFinale: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(spacing: 8) {
            TimerHeading(title: "Set Timer")

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: dynamicTypeSize.isAccessibilitySize ? 2 : 4), spacing: 4) {
                preset("10 sec", seconds: 10)
                preset("1 min", seconds: 60)
                preset("2 min", seconds: 120)
                preset("5 min", seconds: 300)
            }

            DurationPicker(duration: $duration, showHours: showHours)
                .padding(.top, 8)

            Button(action: start) {
                Text("Start")
                    .font(.fredokaPrimary(size: 22))
                    .foregroundStyle(duration == 0 ? TimerPalette.ink : .white)
                    .frame(minWidth: 140, minHeight: 50)
            }
            .buttonStyle(.borderedProminent)
            .disabled(duration == 0)

            Button(action: customizeFinale) {
                Text(celebration.rawValue)
                    .font(.title2)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Change finale")
            .accessibilityValue(Text(celebration.name))
        }
    }

    private func preset(_ title: LocalizedStringKey, seconds: Int) -> some View {
        Button {
            duration = seconds
        } label: {
            Text(title)
                .frame(maxWidth: .infinity, minHeight: 34)
        }
        .font(.fredokaSecondary(size: 15, relativeTo: .subheadline))
        .buttonStyle(.bordered)
    }
}
