import SwiftUI

enum GateMethod: String {
    case math, deviceUnlock
}

struct GateMethodPicker: View {
    let editGate: (@escaping () -> Void) -> Void
    @AppStorage("gateMethod") private var method = GateMethod.math
    @State private var checking = false

    @State private var setupFailed = false

    var body: some View {
        Picker("Method", selection: Binding(get: { method }, set: { choice in editGate { select(choice) } })) {
            Text("Math Question").tag(GateMethod.math)
            Text("Device Unlock").tag(GateMethod.deviceUnlock)
        }
        .pickerStyle(.menu)
        .disabled(checking)
        .task(id: checking) {
            guard checking else { return }
            let result = await DeviceUnlock.authenticate()
            guard !Task.isCancelled else { return }
            checking = false
            if result == .success {
                method = .deviceUnlock
            } else {
                setupFailed = true
            }
        }
        .alert("Couldn’t enable Device Unlock", isPresented: $setupFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your method hasn’t changed. Make sure this device has a passcode and try again.")
        }
    }

    private func select(_ choice: GateMethod) {
        guard choice != method else { return }
        switch choice {
        case .math: method = .math
        case .deviceUnlock: checking = true
        }
    }
}
