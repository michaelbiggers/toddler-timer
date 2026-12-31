import LocalAuthentication
import SwiftUI

enum DeviceUnlock: String {
    case success, failed, unavailable

    static func authenticate() async -> Self {
        #if DEBUG
        if let outcome = ProcessInfo.processInfo.environment["UITestDeviceUnlock"] {
            return Self(rawValue: outcome) ?? .failed
        }
        #endif
        let context = LAContext()
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: nil) else { return .unavailable }
        do {
            let passed = try await context.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: "Confirm this caregiver action."
            )
            return passed ? .success : .failed
        } catch {
            return .failed
        }
    }
}

struct DeviceUnlockCheck: View {
    let onSuccess: () -> Void
    let onCancel: () -> Void

    @State private var unavailable = false
    @State private var resetting = false

    var body: some View {
        if resetting {
            ResetGateView(onSuccess: onSuccess, onCancel: onCancel)
        } else if unavailable {
            ScrollView {
                VStack(spacing: 20) {
                    Text("Device Unlock is unavailable").font(.headline)
                    Button("Reset to Math Question") { resetting = true }
                        .buttonStyle(.borderedProminent)
                    Button("Cancel", role: .cancel, action: onCancel)
                        .frame(minHeight: 44)
                }
                .multilineTextAlignment(.center)
                .padding(24)
            }
            .presentationDetents([.medium, .large])
        } else {
            ProgressView("Device Unlock")
                .presentationDetents([.medium])
                .task {
                    let result = await DeviceUnlock.authenticate()
                    guard !Task.isCancelled else { return }
                    switch result {
                    case .success: onSuccess()
                    case .failed: onCancel()
                    case .unavailable: unavailable = true
                    }
                }
        }
    }
}
