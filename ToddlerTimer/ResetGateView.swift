import SwiftUI

struct ResetGateView: View {
    let onSuccess: () -> Void
    let onCancel: () -> Void
    @AppStorage("gateMethod") private var method = GateMethod.math

    var body: some View {
        MathQuestionCheck(
            onSuccess: {
                method = .math
                onSuccess()
            },
            onCancel: onCancel,
            explanation: "Resetting changes the method to Math Question for every protected action on this device."
        )
    }
}
