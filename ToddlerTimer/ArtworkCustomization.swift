import SwiftUI

struct ArtworkCustomization: View {
    @Environment(ArtworkStore.self) private var artworkStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State var category: Category
    @State private var requestedArtwork: Artwork?
    @State private var restoreResult: RestoreResult?
    @State private var showingRestoreResult = false

    enum Category: String, CaseIterable, Identifiable {
        case image = "Character"
        case background = "Background"
        case finale = "Finale"

        var id: Self { self }
    }

    let selection: ArtworkSelection

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                categories
                    .frame(maxWidth: 480)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)

                Divider()

                Group {
                    switch category {
                    case .image: artworkChoices(for: .image)
                    case .background: artworkChoices(for: .background)
                    case .finale: CelebrationPicker(columns: columns)
                    }
                }
                .id(category)
            }
            .navigationTitle("Customize")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Customize").font(.fredokaSecondary())
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Close") { dismiss() }
                        .font(.fredokaSecondary())
                }
            }
        }
        .sheet(item: $requestedArtwork, onDismiss: {
            showingRestoreResult = restoreResult != nil
        }) { artwork in
            if case .bundled(let collection) = artwork.origin {
                ArtworkPaywall(collection: collection) {
                    selection.select(artwork, access: artworkStore.access)
                } restored: { result in
                    restoreResult = result
                }
            }
        }
        .alert("Collections", isPresented: $showingRestoreResult, presenting: restoreResult) { _ in
            Button("OK", role: .cancel) { restoreResult = nil }
        } message: { result in
            Text(result.message)
        }
    }

    private func artworkChoices(for kind: Artwork.Kind) -> some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    CustomArtworkSection(kind: kind, columns: columns, selection: selection)
                    Divider()
                    artworkGrid(for: kind)
                }
                    .padding(20)
                    .frame(maxWidth: 520)
                    .frame(maxWidth: .infinity)
            }
            .onChange(of: selection.library.items(for: kind).map(\.record.file)) { old, current in
                if let saved = current.first(where: { !old.contains($0) }) {
                    proxy.scrollTo(saved, anchor: .center)
                }
            }
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private func artworkGrid(for kind: Artwork.Kind) -> some View {
        LazyVGrid(columns: columns, spacing: 20) {
            ForEach(ArtworkCatalog.choices(for: kind)) { artwork in
                ArtworkTile(
                    artwork: artwork,
                    isSelected: selection.selected(for: kind, access: artworkStore.access) == artwork,
                    isLocked: !artworkStore.access.permits(artwork)
                ) {
                    if artworkStore.access.permits(artwork) {
                        selection.select(artwork, access: artworkStore.access)
                    } else {
                        requestedArtwork = artwork
                    }
                }
            }
        }
    }

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 8, alignment: .top), count: 4)
    }

    @ViewBuilder
    private var categories: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(spacing: 8) {
                ForEach(Category.allCases) { kind in
                    Button {
                        category = kind
                    } label: {
                        HStack {
                            Text(kind.rawValue)
                                .font(.fredokaSecondary())
                            Spacer()
                            if category == kind {
                                Image(systemName: "checkmark")
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityLabel(kind.rawValue)
                    .accessibilityAddTraits(category == kind ? .isSelected : [])
                }
            }
        } else {
            Picker("Customize category", selection: $category) {
                ForEach(Category.allCases) { kind in
                    Text(kind.rawValue).tag(kind)
                }
            }
            .pickerStyle(.segmented)
        }
    }
}

private struct ArtworkTile: View {
    let artwork: Artwork
    let isSelected: Bool
    let isLocked: Bool
    let select: () -> Void

    var body: some View {
        Button(action: select) {
            VStack(spacing: 8) {
                ArtworkThumbnail(artwork: artwork, isSelected: isSelected, isLocked: isLocked)
                Text(artwork.name)
                    .font(.fredokaSecondary(size: 12, relativeTo: .caption))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isLocked ? Text("\(artwork.name), Locked") : Text(artwork.name))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

struct ArtworkThumbnail: View {
    let artwork: Artwork
    let isSelected: Bool
    let isLocked: Bool

    var body: some View {
        switch artwork.kind {
        case .image: thumbnail(aspectRatio: 1, shape: Circle())
        case .background: thumbnail(aspectRatio: 5.0 / 6, shape: RoundedRectangle(cornerRadius: 16))
        }
    }

    private func thumbnail(aspectRatio: CGFloat, shape: some InsettableShape) -> some View {
        Color.clear
            .aspectRatio(aspectRatio, contentMode: .fit)
            .overlay {
                GeometryReader { geometry in
                    artwork.timerImage
                        .resizable()
                        .accessibilityHidden(true)
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipShape(shape)
                }
            }
            .overlay {
                if isSelected {
                    shape.strokeBorder(Color.accentColor, lineWidth: 4)
                }
            }
            .overlay(alignment: .bottomTrailing) {
                if isSelected || isLocked {
                    Image(systemName: isLocked ? "lock.fill" : "checkmark")
                        .font(.subheadline.bold())
                        .padding(8)
                        .foregroundStyle(.white)
                        .background(Color.accentColor, in: Circle())
                        .accessibilityHidden(true)
                }
            }
    }
}
