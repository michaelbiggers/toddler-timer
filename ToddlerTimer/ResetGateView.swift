import SwiftUI

struct ResetGateView: View {
    let onSuccess: () -> Void
    let onCancel: () -> Void
    @AppStorage("gateMethod") private var method = GateMethod.math
    @State private var removalFailed = false

    var body: some View {
        MathQuestionCheck(
            onSuccess: {
                guard method != .pin || GatePIN.clear() else {
                    removalFailed = true
                    return
                }
                PINAttempts.shared.reset()
                method = .math
                onSuccess()
            },
            onCancel: onCancel,
            explanation: "Resetting changes the method to Math Question for every protected action on this device."
        )
        .alert("Couldn’t remove the PIN. Try again.", isPresented: $removalFailed) {
            Button("OK", role: .cancel) {}
        }
    }
}
