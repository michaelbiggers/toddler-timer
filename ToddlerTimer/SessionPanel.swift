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
            if sample.phase == .finished {
                TimerHeading(title: "Time’s up!")
            }

            if sample.phase.allowsSkipping {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) {
                        skipBack
                        timeDisplay.fixedSize(horizontal: true, vertical: false)
                        skipAhead
                    }
                    VStack(spacing: 12) {
                        timeDisplay
                        HStack {
                            skipBack
                            Spacer()
                            skipAhead
                        }
                    }
                }
            } else {
                timeDisplay
            }

            HStack(spacing: 8) {
                switch sample.phase {
                case .ready:
                    EmptyView()
                case .running:
                    primary("Pause", symbol: "pause.fill", action: pause)
                    secondary("Stop", symbol: "stop.fill", action: stop)
                case .paused:
                    primary("Resume", symbol: "play.fill", action: resume)
                    secondary("Stop", symbol: "stop.fill", action: stop)
                case .finished:
                    primary("Again", symbol: "arrow.clockwise", action: start)
                    secondary("Done", symbol: "checkmark", action: stop)
                }
            }
        }
    }

    private var timeDisplay: some View {
        ClockDisplay(time: clock)
            .accessibilityRepresentation {
                Text("Remaining time")
                    .accessibilityValue(sample.spokenTime)
            }
    }

    private var skipBack: some View {
        skipButton("Skip back \(TimerSession.skipInterval) seconds",
                   symbol: "gobackward.\(TimerSession.skipInterval)", direction: .back)
            .disabled(sample.remaining >= sample.duration)
    }

    private var skipAhead: some View {
        skipButton("Skip ahead \(TimerSession.skipInterval) seconds",
                   symbol: "goforward.\(TimerSession.skipInterval)", direction: .ahead)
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

    private func primary(_ title: LocalizedStringKey, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            actionLabel(title, symbol: symbol)
                .foregroundStyle(.white)
        }
        .buttonStyle(.borderedProminent)
    }

    private func secondary(_ title: LocalizedStringKey, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            actionLabel(title, symbol: symbol)
        }
        .buttonStyle(.bordered)
    }

    private func actionLabel(_ title: LocalizedStringKey, symbol: String) -> some View {
        Label(title, systemImage: symbol)
            .labelStyle(.iconOnly)
            .font(.title2.weight(.semibold))
            .frame(maxWidth: .infinity, minHeight: 44)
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
        let width = time.reduce(CGFloat.zero) { $0 + advance(for: $1) }
        GeometryReader { geometry in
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
        .frame(idealWidth: width * clockSize, maxWidth: .infinity)
        .frame(height: clockSize)
    }

    private func advance(for character: Character) -> CGFloat {
        character == ":" ? colonWidth : digitWidth
    }
}
