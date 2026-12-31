import SwiftUI

struct PINSetup: View {
    let onSave: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var pin = ""
    @State private var confirmation = ""
    @State private var error: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Enter four digits") {
                    SecureField("New PIN", text: $pin)
                    SecureField("Confirm PIN", text: $confirmation)
                }
                .keyboardType(.numberPad)
                if let error { Text(error) }
            }
            .navigationTitle("Set PIN")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if pin != confirmation {
                            error = "PINs don’t match"
                        } else if GatePIN.save(pin) {
                            onSave()
                            dismiss()
                        } else {
                            error = "Couldn’t save the PIN. Try again."
                        }
                    }
                    .disabled(!pin.isPIN || !confirmation.isPIN)
                }
            }
        }
    }
}

extension String {
    var isPIN: Bool {
        utf8.count == 4 && utf8.allSatisfy { (48...57).contains($0) }
    }
}
