import SwiftUI

struct PINCheck: View {
    let onSuccess: () -> Void
    let onCancel: () -> Void
    @State private var pin = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Parental gate").font(.headline)
                SecureField("PIN", text: $pin)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
                Button("Continue") {
                    if GatePIN.matches(pin) { onSuccess() }
                }
                .disabled(!pin.isPIN)
                .buttonStyle(.borderedProminent)
                Button("Cancel", role: .cancel, action: onCancel)
            }
            .padding(24)
        }
        .presentationDetents([.medium, .large])
    }
}
