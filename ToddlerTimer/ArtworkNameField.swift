import SwiftUI

struct ArtworkNameField: View {
    @Binding var text: String

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Text("Name")
                Spacer()
                Text("\(text.count)/\(ArtworkName.limit)")
                    .monospacedDigit()
                    .accessibilityLabel("\(text.count) of \(ArtworkName.limit) characters")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
            LimitedNameInput(text: $text)
                .frame(minHeight: 44)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// Enforce the limit before UIKit inserts text, including rapid keystrokes between SwiftUI updates.
private struct LimitedNameInput: UIViewRepresentable {
    @Binding var text: String

    func makeCoordinator() -> Coordinator { Coordinator(text: $text) }

    func makeUIView(context: Context) -> UITextField {
        let field = UITextField()
        field.placeholder = "Name"
        field.borderStyle = .roundedRect
        if let font = UIFont(name: "Fredoka-Regular", size: 17) {
            field.font = UIFontMetrics.default.scaledFont(for: font)
        } else {
            field.font = .preferredFont(forTextStyle: .body)
        }
        field.adjustsFontForContentSizeCategory = true
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        field.delegate = context.coordinator
        field.addTarget(context.coordinator, action: #selector(Coordinator.changed), for: .editingChanged)
        return field
    }

    func updateUIView(_ field: UITextField, context: Context) {
        context.coordinator.text = $text
        if field.markedTextRange == nil, field.text != text { field.text = text }
    }

    @MainActor
    final class Coordinator: NSObject, UITextFieldDelegate {
        var text: Binding<String>

        init(text: Binding<String>) { self.text = text }

        @objc func changed(_ field: UITextField) {
            guard field.markedTextRange == nil else { return }
            text.wrappedValue = field.text ?? ""
        }

        func textField(_ field: UITextField, shouldChangeCharactersIn range: NSRange,
                       replacementString input: String) -> Bool {
            let current = field.text ?? ""
            guard let selection = Range(range, in: current) else { return false }
            let proposed = current.replacingCharacters(in: selection, with: input)
            if proposed.count <= ArtworkName.limit || proposed.count < current.count { return true }

            // Paste only what fits, preserving text on either side of the selection.
            let room = ArtworkName.limit - current.count + current[selection].count
            if room > 0 {
                let insertion = String(input.prefix(room))
                field.text = current.replacingCharacters(in: selection, with: insertion)
                if let cursor = field.position(from: field.beginningOfDocument,
                                               offset: range.location + insertion.utf16.count) {
                    field.selectedTextRange = field.textRange(from: cursor, to: cursor)
                }
                changed(field)
            }
            return false
        }

        func textFieldShouldReturn(_ field: UITextField) -> Bool {
            field.resignFirstResponder()
            return true
        }
    }
}

struct RenameArtwork: View {
    let piece: CustomPiece
    let save: (String) throws -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var draft: String
    @State private var failed = false
    @FocusState private var focused: Bool

    init(piece: CustomPiece, save: @escaping (String) throws -> Void) {
        self.piece = piece
        self.save = save
        _draft = State(initialValue: piece.name)
    }

    private var name: String { draft.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            ScrollView {
                ArtworkNameField(text: $draft)
                    .focused($focused)
                    .padding()
                if failed { Text("Couldn’t rename artwork. Please try again.") }
            }
            .font(.fredokaRegular)
            .navigationTitle(piece.record.kind == .image ? "Rename portrait" : "Rename background")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        do {
                            try save(name)
                            dismiss()
                        } catch {
                            failed = true
                        }
                    }
                    .disabled(!ArtworkName.isValid(name) || name == piece.name)
                }
            }
            .onAppear { focused = true }
        }
        .presentationDetents([.height(210), .large])
    }
}
