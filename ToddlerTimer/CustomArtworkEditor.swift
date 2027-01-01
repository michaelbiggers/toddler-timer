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
                    .disabled(photo != nil)
                    if photo != nil { ProgressView() }
                    if #available(iOS 18.4, *), photo == nil {
                        GenerationControls(kind: kind, receive: receive)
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
                        .disabled(photo != nil)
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
    let receive: (UIImage?) -> Void
    @Environment(\.supportsImagePlayground) private var supported
    @State private var idea = ""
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

    private var concepts: [ImagePlaygroundConcept] {
        let guidance = kind == .image
            ? "Preschool picture book, one friendly subject centered in a circle"
            : "Preschool picture book, a gentle landscape with a calm center"
        let trimmed = idea.trimmingCharacters(in: .whitespacesAndNewlines)
        return [guidance, trimmed].filter { !$0.isEmpty }.map { .text($0) }
    }

    var body: some View {
        if available {
            Divider()
            Text("Start with an idea or add a photo in Apple’s Image Playground. Try different looks, then bring a favorite back here for approval.")
            TextField("Optional idea", text: $idea)
                .textFieldStyle(.roundedBorder)
            Button("Generate Image") {
                #if DEBUG
                if ProcessInfo.processInfo.arguments.contains("-UITestImagePlayground") {
                    receive(UIImage(named: "Fox"))
                    return
                }
                #endif
                presenting = true
            }
            .buttonStyle(.bordered)
            .imagePlaygroundSheet(isPresented: $presenting, concepts: concepts, onCompletion: { url in
                receive((try? Data(contentsOf: url)).flatMap { UIImage(data: $0) })
            })
            .imagePlaygroundGenerationStyle(.animation, in: [.animation, .illustration, .sketch])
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
