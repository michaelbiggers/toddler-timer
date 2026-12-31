import SwiftUI

enum GateMethod: String {
    case math, pin
}

struct GateMethodPicker: View {
    let editGate: (@escaping () -> Void) -> Void
    @AppStorage("gateMethod") private var method = GateMethod.math
    @State private var settingPIN = false

    @State private var removalFailed = false

    var body: some View {
        Picker("Method", selection: Binding(get: { method }, set: { choice in editGate { select(choice) } })) {
            Text("Math Question").tag(GateMethod.math)
            Text("PIN").tag(GateMethod.pin)
        }
        .pickerStyle(.menu)
        .alert("Couldn’t remove the PIN. Try again.", isPresented: $removalFailed) {
            Button("OK", role: .cancel) {}
        }
        .sheet(isPresented: $settingPIN) {
            PINSetup {
                PINAttempts.shared.reset()
                method = .pin
            }
        }
    }

    private func select(_ choice: GateMethod) {
        guard choice != method else { return }
        switch choice {
        case .math:
            if GatePIN.clear() { method = .math }
            else { removalFailed = true }
        case .pin: settingPIN = true
        }
    }
}
