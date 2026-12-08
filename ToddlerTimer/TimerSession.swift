import Foundation

struct TimerSession {
    static let skipInterval = 10

    enum SkipDirection {
        case back
        case ahead
    }

    enum Phase {
        case ready
        case running
        case paused
        case finished
    }

    struct Sample {
        let phase: Phase
        let remaining: TimeInterval
        let duration: TimeInterval

        var displayedSeconds: Int { Int(remaining.rounded(.up)) }

        var spokenTime: String {
            Duration.seconds(displayedSeconds).formatted(.units(allowed: [.hours, .minutes, .seconds], width: .wide))
        }

        var revealFraction: Double {
            guard duration > 0 else { return 1 }
            return min(1, max(0, 1 - remaining / duration))
        }
    }

    private var state: State = .ready

    private enum State {
        case ready
        case running(duration: TimeInterval, deadline: TimeInterval)
        case paused(duration: TimeInterval, remaining: TimeInterval)
        case finished(duration: TimeInterval)
    }

    var phase: Phase {
        switch state {
        case .ready: .ready
        case .running: .running
        case .paused: .paused
        case .finished: .finished
        }
    }

    mutating func start(duration: Int, at now: TimeInterval) {
        guard duration > 0, phase == .ready || phase == .finished else { return }
        let duration = TimeInterval(duration)
        state = .running(duration: duration, deadline: now + duration)
    }

    mutating func pause(at now: TimeInterval) {
        reconcile(at: now)
        guard case let .running(duration, deadline) = state else { return }
        state = .paused(duration: duration, remaining: min(duration, deadline - now))
    }

    mutating func resume(at now: TimeInterval) {
        guard case let .paused(duration, remaining) = state else { return }
        state = .running(duration: duration, deadline: now + remaining)
    }

    mutating func skip(_ direction: SkipDirection, at now: TimeInterval) {
        reconcile(at: now)
        guard case let .running(duration, deadline) = state else { return }
        let interval = TimeInterval(Self.skipInterval)
        let adjustment = direction == .back ? interval : -interval
        let remaining = min(duration, deadline - now)
        let adjusted = min(duration, max(0, remaining + adjustment))
        state = adjusted == 0
            ? .finished(duration: duration)
            : .running(duration: duration, deadline: now + adjusted)
    }

    mutating func stop() {
        state = .ready
    }

    mutating func reconcile(at now: TimeInterval) {
        guard case let .running(duration, deadline) = state, now >= deadline else { return }
        state = .finished(duration: duration)
    }

    func sample(at now: TimeInterval) -> Sample {
        return switch state {
        case .ready:
            Sample(phase: .ready, remaining: 0, duration: 0)
        case let .running(duration, deadline):
            Sample(phase: .running, remaining: min(duration, max(0, deadline - now)), duration: duration)
        case let .paused(duration, remaining):
            Sample(phase: .paused, remaining: remaining, duration: duration)
        case let .finished(duration):
            Sample(phase: .finished, remaining: 0, duration: duration)
        }
    }
}
