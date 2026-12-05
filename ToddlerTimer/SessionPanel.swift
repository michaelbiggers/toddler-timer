import SwiftUI

struct SessionPanel: View {
    let phase: TimerSession.Phase
    let displayedSeconds: Int
    let start: () -> Void
    let pause: () -> Void
    let resume: () -> Void
    let stop: () -> Void

    @ScaledMetric(relativeTo: .largeTitle) private var clockSize = 64

    var body: some View {
        VStack(spacing: 12) {
            Text(heading)
                .font(.title2.weight(.semibold))
                .accessibilityAddTraits(.isHeader)

            Text(clock)
                .font(.system(size: clockSize, weight: .bold, design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.35)
                .accessibilityLabel("Remaining time")
                .accessibilityValue(spokenTime)

            HStack(spacing: 8) {
                switch phase {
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
        }
    }

    private var heading: LocalizedStringKey {
        switch phase {
        case .ready: "Ready"
        case .running: "Running"
        case .paused: "Paused"
        case .finished: "Time’s up!"
        }
    }

    private var clock: String {
        let hours = displayedSeconds / 3_600
        let minutes = displayedSeconds / 60 % 60
        let seconds = displayedSeconds % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%d:%02d", minutes, seconds)
    }

    private var spokenTime: String {
        Duration.seconds(displayedSeconds).formatted(.units(allowed: [.hours, .minutes, .seconds], width: .wide))
    }

    private func primary(_ title: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            actionLabel(title)
                .foregroundStyle(.white)
        }
        .buttonStyle(.borderedProminent)
    }

    private func secondary(_ title: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            actionLabel(title)
        }
        .buttonStyle(.bordered)
    }

    private func actionLabel(_ title: LocalizedStringKey) -> some View {
        Text(title)
            .frame(maxWidth: .infinity, minHeight: 36)
    }
}
