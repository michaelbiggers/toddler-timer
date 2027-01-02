import SwiftUI
import UIKit

struct TimerScreen: View {
    @Environment(ArtworkStore.self) private var artworkStore
    @AppStorage("playFinaleOnStop") private var playFinaleOnStop = false
    @AppStorage("showHours") private var showHours = false
    @AppStorage("configuredDuration") private var configuredDuration = 120
    @AppStorage("selectedCelebration") private var selectedFinale = Celebration.bow
    @AppStorage("finalePlacement") private var finalePlacement = FinalePlacement.inFront
    @AppStorage("reduceCelebrationMotion") private var reduceFinaleMotion = false
    @Environment(\.accessibilityReduceMotion) private var accessibilityReduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var sessionArtwork: (image: Artwork, background: Artwork)?
    @State private var artwork = ArtworkSelection(preferences: TimerPreferences.defaults)
    @State private var customization: ArtworkCustomization.Category?
    @State private var gate = ParentalGate()
    @AppStorage("checkWhenOpeningSettings") private var checkWhenOpeningSettings = true
    @State private var showingSettings = false
    @State private var session = TimerSession()
    @State private var sampledAt: TimeInterval = 0
    @State private var finaleStartedAt: TimeInterval?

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
        let image = sessionArtwork?.image ?? artwork.selected(for: .image, access: artworkStore.access)
        let background = sessionArtwork?.background ?? artwork.selected(for: .background, access: artworkStore.access)
        let portrait = TimerPortrait(image: image, sample: sample)
        TimerLayout(countingDown: sample.phase.allowsSkipping) {
            if sample.phase == .ready {
                Button {
                    customization = .image
                } label: {
                    portrait
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Change character")
                .accessibilityValue(Text(image.name))
            } else {
                portrait
            }
        } panel: {
            if sample.phase == .ready {
                ReadyPanel(
                    duration: $configuredDuration, showHours: showHours, finale: selectedFinale,
                    start: start, customizeFinale: { customization = .finale },
                    customize: { customization = .image },
                    shuffle: { artwork.shuffle(access: artworkStore.access) }
                )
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
        .accessibilityHidden(showingSettings)
        .overlay {
            if showsFinaleInFront { finale }
        }
        .background {
            if !showsFinaleInFront { finale }
        }
        .background {
            GeometryReader { geometry in
                TimerBackdrop(image: background.timerImage, label: background.name)
                    .ignoresSafeArea()
                    .sheet(item: $customization) { category in
                        ArtworkCustomization(category: category, selection: artwork)
                            .environment(\.timerFrame, TimerFrame(size: geometry.size, insets: geometry.safeAreaInsets))
                    }
            }
        }
        .overlay(alignment: .topTrailing) {
            if sample.phase == .ready {
                Button {
                    gate.request(requiresCheck: checkWhenOpeningSettings) { showingSettings = true }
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
        .parentalGate(gate)
        .sheet(isPresented: $showingSettings) {
            TimerSettings(checkWhenOpeningSettings: $checkWhenOpeningSettings)
        }
        .onChange(of: showHours, initial: true) {
            if !showHours && configuredDuration >= 3_600 {
                configuredDuration %= 3_600
            }
        }
        .onChange(of: artworkStore.access, initial: true) {
            if session.phase == .ready {
                artwork.replaceUnavailable(access: artworkStore.access)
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
            while !Task.isCancelled, session.phase == .running || isPlayingFinale {
                refresh(at: readTime())
                try? await Task.sleep(for: .milliseconds(16))
            }
        }
        #if DEBUG
        .overlay(alignment: .topTrailing) {
            if artworkStore.pendingCollection != nil {
                VStack {
                    Button("Stale approval") { artworkStore.simulateApproval(stale: true) }
                    Button("Offline approval") { artworkStore.simulateApproval(offline: true) }
                    Button("Approve purchase") { artworkStore.simulateApproval() }
                }
                .buttonStyle(.bordered)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            if artworkStore.pendingRefresh != nil {
                Button("Finish store refresh", action: artworkStore.finishControlledRefresh)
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
        if let finaleElapsed, reduceMotion || finaleElapsed < CelebrationEffect.duration {
            CelebrationEffect(
                finale: selectedFinale,
                elapsed: finaleElapsed,
                reduceMotion: reduceMotion,
                accessibilityName: Text("\(Text(selectedFinale.name)) finale")
            )
            .ignoresSafeArea()
        }
    }

    private var reduceMotion: Bool {
        reduceFinaleMotion || accessibilityReduceMotion
    }

    private var finaleElapsed: TimeInterval? {
        finaleStartedAt.map { sampledAt - $0 }
    }

    private var isPlayingFinale: Bool {
        guard let finaleElapsed else { return false }
        return finaleElapsed < CelebrationEffect.duration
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
            finaleStartedAt = finaleStartedAt ?? instant
        } else {
            finaleStartedAt = nil
        }
        sampledAt = instant
    }

    private func start() {
        let replacedArtwork = artwork.replaceUnavailable(access: artworkStore.access)
        if session.phase == .finished && replacedArtwork {
            stop()
            return
        }
        sessionArtwork = (
            artwork.selected(for: .image, access: artworkStore.access),
            artwork.selected(for: .background, access: artworkStore.access)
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
            artwork.replaceUnavailable(access: artworkStore.access)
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
        PINAttempts.shared.testTime = PINAttempts.shared.testTime?.advanced(by: .seconds(advance))
        refresh(at: instant)
    }
    #endif
}

struct ReadyPanel: View {
    @AppStorage("timerPresets") private var presets = TimerPresets()
    @AppStorage("showPresets") private var showPresets = true
    @Binding var duration: Int
    let showHours: Bool
    let finale: Celebration
    let start: () -> Void
    let customizeFinale: () -> Void
    let customize: () -> Void
    let shuffle: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(spacing: 12) {
            controls
            ArtworkSetupActions(customize: customize, shuffle: shuffle)
        }
    }

    private var controls: some View {
        VStack(spacing: 8) {
            TimerHeading(title: "Set Timer")

            if showPresets {
                ViewThatFits(in: .horizontal) {
                    if !dynamicTypeSize.isAccessibilitySize {
                        PresetRow {
                            presetButtons
                        }
                    }
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 2), spacing: 4) {
                        presetButtons
                    }
                    .minimumScaleFactor(0.65)
                }
                .padding(.bottom, 8)
            }

            DurationPicker(duration: $duration, showHours: showHours)

            Button(action: start) {
                Text("Start")
                    .font(.fredokaPrimary(size: 22))
                    .foregroundStyle(duration == 0 ? TimerPalette.ink : .white)
                    .frame(minWidth: 140, minHeight: 50)
            }
            .buttonStyle(.borderedProminent)
            .disabled(duration == 0)

            Button(action: customizeFinale) {
                Text(finale.rawValue)
                    .font(.title2)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Change finale")
            .accessibilityValue(Text(finale.name))
        }
    }

    private var presetButtons: some View {
        ForEach(presets.seconds.indices, id: \.self) { index in
            let title = presets.title(at: index)
            Button {
                duration = presets.seconds[index]
            } label: {
                Text(title)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, minHeight: 34)
            }
            .font(.fredokaSecondary(size: 15, relativeTo: .subheadline))
            .buttonStyle(.bordered)
            .accessibilityIdentifier(title)
            .accessibilityLabel(presets.spokenTime(at: index))
        }
    }
}

// ViewThatFits must measure four equal columns, even when only one title is long.
private struct PresetRow: Layout {
    private let spacing: CGFloat = 4

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let count = CGFloat(sizes.count)
        let width = (sizes.map(\.width).max() ?? 0) * count + spacing * (count - 1)
        let proposed = proposal.width ?? width
        return CGSize(width: proposed.isFinite ? max(width, proposed) : width,
                      height: sizes.map(\.height).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let stride = (bounds.width + spacing) / CGFloat(subviews.count)
        let size = ProposedViewSize(width: stride - spacing, height: bounds.height)
        for (index, button) in subviews.enumerated() {
            button.place(at: CGPoint(x: bounds.minX + CGFloat(index) * stride, y: bounds.minY), proposal: size)
        }
    }
}
