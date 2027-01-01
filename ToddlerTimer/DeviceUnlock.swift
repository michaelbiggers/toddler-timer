import LocalAuthentication
import SwiftUI

enum DeviceUnlock {
    case success, failed, unavailable

    static func authenticate() async -> Self {
        #if DEBUG
        if let outcome = ProcessInfo.processInfo.environment["UITestDeviceUnlock"] {
            var available = outcome != "unavailable"
            return await authenticate(isAvailable: { available }) {
                if outcome == "success" { return true }
                available = outcome != "lostAvailability"
                throw CancellationError()
            }
        }
        #endif
        let context = LAContext()
        return await authenticate(isAvailable: {
            context.canEvaluatePolicy(.deviceOwnerAuthentication, error: nil)
        }) {
            try await context.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: "Confirm this caregiver action."
            )
        }
    }

    private static func authenticate(
        isAvailable: () -> Bool,
        evaluate: () async throws -> Bool
    ) async -> Self {
        guard isAvailable() else { return .unavailable }
        do {
            return try await evaluate() ? .success : .failed
        } catch {
            return isAvailable() ? .failed : .unavailable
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
                        .tint(Color.accentColor)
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
