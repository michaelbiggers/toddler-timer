import ImagePlayground
import PhotosUI
import SwiftUI

struct CustomArtworkEditor: View {
    let kind: Artwork.Kind
    let replacement: CustomPiece?
    let number: Int
    let portrait: Artwork
    let save: (UIImage, String) -> Bool
    @State private var manualName: String?
    @State private var suggestion: String?
    private var name: String { manualName ?? suggestion ?? fallback }
    private var savedName: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? fallback : trimmed
    }
    @State private var saveFailed = false

    private var fallback: String {
        kind == .image ? "Custom portrait \(number)" : "Custom background \(number)"
    }
    @Environment(\.dismiss) private var dismiss
    @State private var candidate: UIImage?
    @State private var previewID: UUID?
    @State private var photo: PhotosPickerItem?
    @State private var openingPlayground = false
    @State private var showingPhotos = false
    @State private var failed = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if let replacement { Text("Replacing \(replacement.name)") }
                    if let candidate {
                        if kind == .background {
                            BackgroundPreview(candidate: candidate, portrait: portrait)
                        } else {
                            Circle().fill(.clear)
                                .aspectRatio(1, contentMode: .fit)
                                .overlay {
                                    Image(uiImage: candidate).resizable().scaledToFill()
                                        .allowsHitTesting(false)
                                        .accessibilityHidden(true)
                                }
                                .clipShape(Circle())
                                .contentShape(Circle())
                                .frame(maxWidth: 320)
                                .accessibilityElement(children: .ignore)
                                .accessibilityLabel("Portrait preview")
                                .accessibilityAddTraits(.isImage)
                        }
                        TextField("Name", text: Binding(get: { name }, set: { manualName = $0 }))
                            .textFieldStyle(.roundedBorder)
                        if savedName != name {
                            Text("Will save as “\(savedName)”")
                        }
                        if saveFailed { Text("Couldn’t save artwork. Please try again.") }
                    }
                    Button(candidate == nil ? "Choose Photo" : "Choose Different Photo") {
                        #if DEBUG
                        if ProcessInfo.processInfo.arguments.contains("-UITestPhotoPicker") {
                            receive(UIImage(named: candidate == nil ? "Meadow" : "Orchard"))
                            return
                        }
                        #endif
                        showingPhotos = true
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(photo != nil || openingPlayground)
                    if photo != nil { ProgressView() }
                    if #available(iOS 18.4, *), photo == nil {
                        GenerationControls(kind: kind, opening: $openingPlayground, receive: receive)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
            }
            .font(.fredokaRegular)
            .navigationTitle(kind == .image ? "Custom portrait" : "Custom background")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if let candidate {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(replacement == nil ? "Save" : "Save Replacement") {
                            if save(candidate, savedName) {
                                previewID = nil
                                dismiss()
                            } else {
                                saveFailed = true
                            }
                        }
                        .disabled(photo != nil || openingPlayground)
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        previewID = nil
                        dismiss()
                    }
                }
            }
        }
        .photosPicker(isPresented: $showingPhotos, selection: $photo, matching: .images)
        .task(id: previewID) {
            guard let id = previewID, let candidate,
                  let title = await ArtworkName.suggestion(for: candidate),
                  !Task.isCancelled, id == previewID, manualName == nil else { return }
            suggestion = title
        }
        .task(id: photo) {
            guard let photo else { return }
            let data = try? await photo.loadTransferable(type: Data.self)
            guard !Task.isCancelled else { return }
            receive(data.flatMap { UIImage(data: $0) })
            self.photo = nil
        }
        .alert("Couldn’t open image", isPresented: $failed) {
            Button("OK", role: .cancel) {}
        }
    }

    private func receive(_ image: UIImage?) {
        guard let image else {
            failed = true
            return
        }
        suggestion = nil
        candidate = image
        previewID = UUID()
    }
}

@available(iOS 18.4, *)
private struct GenerationControls: View {
    let kind: Artwork.Kind
    @Binding var opening: Bool
    let receive: (UIImage?) -> Void
    @Environment(\.supportsImagePlayground) private var supported
    @State private var presenting = false

    private var available: Bool {
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-UITestPhotoPicker") {
            return arguments.contains("-UITestImagePlayground")
        }
        #endif
        return supported
    }

    var body: some View {
        if available {
            Button {
                opening = true
            } label: {
                if opening {
                    HStack {
                        ProgressView()
                        Text("Opening Image Playground…")
                    }
                } else {
                    Label("Generate Image", systemImage: "sparkles")
                }
            }
            .buttonStyle(.bordered)
            .disabled(opening)
            .task(id: opening) {
                guard opening else { return }
                // Let the progress indicator render before starting the system editor.
                try? await Task.sleep(for: .milliseconds(50))
                guard !Task.isCancelled else { return }
                #if DEBUG
                if ProcessInfo.processInfo.arguments.contains("-UITestImagePlayground") {
                    receive(UIImage(named: "Fox"))
                    opening = false
                    return
                }
                #endif
                presenting = true
            }
            .sheet(isPresented: $presenting, onDismiss: { opening = false }) {
                ArtworkPlayground(square: kind == .image, receive: receive)
            }
            Text("Describe an image or add a photo in Image Playground. You can preview it here before saving.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }
}

@available(iOS 18.4, *)
private struct ArtworkPlayground: UIViewControllerRepresentable {
    let square: Bool
    let receive: (UIImage?) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIViewController(context: Context) -> ImagePlaygroundViewController {
        let controller = ImagePlaygroundViewController()
        controller.delegate = context.coordinator
        controller.allowedGenerationStyles = [.animation, .illustration, .sketch]
        controller.selectedGenerationStyle = .animation
        if #available(iOS 27, *), square {
            controller.options.sizeSpecification = .closest(to: CGSize(width: 1024, height: 1024))
        }
        return controller
    }

    func updateUIViewController(_ controller: ImagePlaygroundViewController, context: Context) {}

    @MainActor
    final class Coordinator: NSObject, ImagePlaygroundViewController.Delegate {
        let playground: ArtworkPlayground

        init(_ playground: ArtworkPlayground) {
            self.playground = playground
        }

        func imagePlaygroundViewController(
            _ controller: ImagePlaygroundViewController, didCreateImageAt url: URL
        ) {
            playground.receive((try? Data(contentsOf: url)).flatMap { UIImage(data: $0) })
            playground.dismiss()
        }

        func imagePlaygroundViewControllerDidCancel(_ controller: ImagePlaygroundViewController) {
            playground.dismiss()
        }
    }
}

struct TimerFrame: EnvironmentKey {
    static let defaultValue = TimerFrame(size: .zero, insets: EdgeInsets())
    let size: CGSize
    let insets: EdgeInsets
}

extension EnvironmentValues {
    var timerFrame: TimerFrame {
        get { self[TimerFrame.self] }
        set { self[TimerFrame.self] = newValue }
    }
}

private struct BackgroundPreview: View {
    let candidate: UIImage
    let portrait: Artwork
    @Environment(\.timerFrame) private var timer
    @AppStorage("configuredDuration") private var duration = 120
    @AppStorage("showHours") private var showHours = false
    @AppStorage("selectedCelebration") private var finale = Celebration.bow

    var body: some View {
        let width = timer.size.width + timer.insets.leading + timer.insets.trailing
        let height = timer.size.height + timer.insets.top + timer.insets.bottom
        if width > 0, height > 0 {
            Color.clear
                .aspectRatio(width / height, contentMode: .fit)
                .frame(maxWidth: 340 * width / height)
                .overlay {
                    GeometryReader { preview in
                        TimerLayout(countingDown: false) {
                            TimerPortrait(image: portrait, sample: TimerSession().sample(at: 0))
                        } panel: {
                            ReadyPanel(
                                duration: .constant(duration), showHours: showHours, finale: finale,
                                start: {}, customizeFinale: {}, customize: {}, shuffle: {}
                            )
                            .accessibilityHidden(true)
                        }
                        .frame(width: timer.size.width, height: timer.size.height)
                        .padding(timer.insets)
                        .background {
                            TimerBackdrop(image: Image(uiImage: candidate), label: "Background preview")
                        }
                        .scaleEffect(preview.size.width / width, anchor: .topLeading)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .allowsHitTesting(false)
        }
    }
}
