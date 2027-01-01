import SwiftUI

@MainActor @Observable
final class PINAttempts {
    static let shared = PINAttempts()
    private var failures = 0
    private var deadline: ContinuousClock.Instant?

    #if DEBUG
    var testTime: ContinuousClock.Instant? = ProcessInfo.processInfo.environment["UITestClockSteps"] == nil ? nil : .now
    #endif

    private var now: ContinuousClock.Instant {
        #if DEBUG
        if let testTime { return testTime }
        #endif
        return .now
    }

    var secondsLeft: Int {
        guard let deadline, deadline > now else { return 0 }
        let duration = now.duration(to: deadline).components
        return Int(duration.seconds) + (duration.attoseconds > 0 ? 1 : 0)
    }

    func check(_ pin: String) -> Bool {
        guard secondsLeft == 0 else { return false }
        if GatePIN.matches(pin) {
            reset()
            return true
        }
        failures += 1
        if failures == 5 {
            failures = 0
            deadline = now.advanced(by: .seconds(30))
        }
        return false
    }

    func reset() {
        failures = 0
        deadline = nil
    }
}

struct PINCheck: View {
    let onSuccess: () -> Void
    let onCancel: () -> Void
    private let attempts = PINAttempts.shared
    @State private var pin = ""
    @State private var incorrect = false
    @State private var resetting = false

    var body: some View {
        if resetting {
            ResetGateView(onSuccess: onSuccess, onCancel: onCancel)
        } else {
            prompt
        }
    }

    private var prompt: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Parental gate").font(.headline)
                TimelineView(.animation(minimumInterval: 1, paused: attempts.secondsLeft == 0)) { _ in
                    let seconds = attempts.secondsLeft
                    if seconds > 0 {
                        Text(seconds == 1 ? "Too many attempts. Try again in 1 second." : "Too many attempts. Try again in \(seconds) seconds.")
                    } else {
                        let digits = pin.normalizedPIN
                        SecureField(
                            "PIN", text: $pin,
                            prompt: Text("PIN").foregroundColor(.primary.opacity(0.8))
                        )
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                        .onChange(of: pin) { if !pin.isEmpty { incorrect = false } }
                        if incorrect { Text("Incorrect PIN") }
                        Button {
                            guard let digits else { return }
                            if attempts.check(digits) {
                                onSuccess()
                            } else {
                                pin = ""
                                incorrect = attempts.secondsLeft == 0
                            }
                        } label: {
                            Text("Continue")
                                .foregroundStyle(digits == nil ? Color.primary.opacity(0.85) : .white)
                        }
                        .disabled(digits == nil)
                        .buttonStyle(.borderedProminent)
                        .tint(Color.accentColor)
                    }
                }
                Button("Reset to Math Question") { resetting = true }
                Button("Cancel", role: .cancel, action: onCancel)
            }
            .padding(24)
        }
        .presentationDetents([.medium, .large])
    }
}
