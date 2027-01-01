import SwiftUI

enum GateMethod: String {
    case math, deviceUnlock, pin

    @MainActor
    mutating func replace(with choice: GateMethod) -> Bool {
        guard self != choice else { return true }
        guard self != .pin || GatePIN.clear() else { return false }
        PINAttempts.shared.reset()
        self = choice
        return true
    }
}

struct GateMethodPicker: View {
    let editGate: (@escaping () -> Void) -> Void
    @AppStorage("gateMethod") private var method = GateMethod.math
    @State private var checking = false

    @State private var settingPIN = false
    @State private var removalFailed = false
    @State private var setupFailed = false

    var body: some View {
        Picker("Method", selection: Binding(get: { method }, set: { choice in editGate { select(choice) } })) {
            Text("Math Question").tag(GateMethod.math)
            Text("Device Unlock").tag(GateMethod.deviceUnlock)
            Text("PIN").tag(GateMethod.pin)
        }
        .pickerStyle(.menu)
        .disabled(checking)
        .sheet(isPresented: $settingPIN) {
            PINSetup { activate(.pin) }
        }
        .alert("Couldn’t remove the PIN. Try again.", isPresented: $removalFailed) {
            Button("OK", role: .cancel) {}
        }
        .task(id: checking) {
            guard checking else { return }
            let result = await DeviceUnlock.authenticate()
            guard !Task.isCancelled else { return }
            checking = false
            if result == .success {
                activate(.deviceUnlock)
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
        case .math: activate(.math)
        case .pin: settingPIN = true
        case .deviceUnlock: checking = true
        }
    }

    private func activate(_ choice: GateMethod) {
        removalFailed = !method.replace(with: choice)
    }
}
