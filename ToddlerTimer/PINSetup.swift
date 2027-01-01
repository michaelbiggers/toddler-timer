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
                        guard let pin = pin.normalizedPIN,
                              let confirmation = confirmation.normalizedPIN else { return }
                        if pin != confirmation {
                            error = "PINs don’t match"
                        } else if GatePIN.save(pin) {
                            onSave()
                            dismiss()
                        } else {
                            error = "Couldn’t save the PIN. Try again."
                        }
                    }
                    .disabled(pin.normalizedPIN == nil || confirmation.normalizedPIN == nil)
                }
            }
        }
    }
}

extension String {
    var normalizedPIN: String? {
        guard unicodeScalars.count == 4 else { return nil }
        var digits = ""
        for scalar in unicodeScalars {
            guard scalar.properties.numericType == .decimal,
                  let value = Character(scalar).wholeNumberValue else { return nil }
            digits += String(value)
        }
        return digits
    }
}
