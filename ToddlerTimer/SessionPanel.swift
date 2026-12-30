import SwiftUI

struct SessionPanel: View {
    let sample: TimerSession.Sample
    let start: () -> Void
    let pause: () -> Void
    let resume: () -> Void
    let stop: () -> Void
    let skip: (TimerSession.SkipDirection) -> Void

    var body: some View {
        VStack(spacing: 12) {
            TimerHeading(title: heading)

            ClockDisplay(time: clock)
                .accessibilityRepresentation {
                    Text("Remaining time")
                        .accessibilityValue(sample.spokenTime)
                }

            HStack(spacing: 8) {
                switch sample.phase {
                case .ready:
                    EmptyView()
                case .running:
                    primary("Pause", action: pause)
                    secondary("Stop", action: stop)
                case .paused:
                    primary("Resume", action: resume)
                    secondary("Stop", action: stop)
                case .finished:
                    primary("Again", action: start)
                    secondary("Done", action: stop)
                }
            }

            if sample.phase.allowsSkipping {
                HStack {
                    skipButton("Skip back \(TimerSession.skipInterval) seconds",
                               symbol: "gobackward.\(TimerSession.skipInterval)", direction: .back)
                        .disabled(sample.remaining >= sample.duration)
                    Spacer()
                    skipButton("Skip ahead \(TimerSession.skipInterval) seconds",
                               symbol: "goforward.\(TimerSession.skipInterval)", direction: .ahead)
                }
            }
        }
    }

    private var heading: LocalizedStringKey {
        switch sample.phase {
        case .ready: "Ready"
        case .running: "Running"
        case .paused: "Paused"
        case .finished: "Time’s up!"
        }
    }

    private var clock: String {
        let displayedSeconds = sample.displayedSeconds
        let hours = displayedSeconds / 3_600
        let minutes = displayedSeconds / 60 % 60
        let seconds = displayedSeconds % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%d:%02d", minutes, seconds)
    }

    private func skipButton(_ title: LocalizedStringKey, symbol: String, direction: TimerSession.SkipDirection) -> some View {
        Button {
            skip(direction)
        } label: {
            Label(title, systemImage: symbol)
                .labelStyle(.iconOnly)
                .font(.title3)
                .frame(minWidth: 44, minHeight: 44)
        }
        .buttonStyle(.bordered)
        .buttonBorderShape(.circle)
    }

    private func primary(_ title: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            actionLabel(title)
                .font(.fredokaPrimary())
                .foregroundStyle(.white)
        }
        .buttonStyle(.borderedProminent)
    }

    private func secondary(_ title: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            actionLabel(title)
                .font(.fredokaSecondary())
        }
        .buttonStyle(.bordered)
    }

    private func actionLabel(_ title: LocalizedStringKey) -> some View {
        Text(title)
            .frame(maxWidth: .infinity, minHeight: 36)
    }
}

struct TimerHeading: View {
    let title: LocalizedStringKey
    @ScaledMetric(relativeTo: .title2) private var size = 22

    var body: some View {
        Text(title)
            .font(.fredokaDisplay(size: size))
            .accessibilityAddTraits(.isHeader)
    }
}

private struct ClockDisplay: View {
    let time: String
    @ScaledMetric(relativeTo: .largeTitle) private var clockSize = 64

    // Size the slots to Fredoka's visible glyphs at weight 650, excluding side bearings.
    private let digitWidth: CGFloat = 0.55
    private let colonWidth: CGFloat = 0.20

    var body: some View {
        GeometryReader { geometry in
            let width = time.reduce(CGFloat.zero) { $0 + advance(for: $1) }
            let size = min(clockSize, geometry.size.width / width)
            HStack(spacing: 0) {
                ForEach(Array(time.enumerated()), id: \.offset) { _, character in
                    Text(String(character))
                        .fixedSize(horizontal: true, vertical: false)
                        .frame(width: size * advance(for: character))
                }
            }
            .accessibilityHidden(true)
            .font(.fredokaDisplay(size: size))
            .lineLimit(1)
            .minimumScaleFactor(0.35)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(height: clockSize)
    }

    private func advance(for character: Character) -> CGFloat {
        character == ":" ? colonWidth : digitWidth
    }
}
