import SwiftUI

struct CustomArtworkSection: View {
    let kind: Artwork.Kind
    let columns: [GridItem]
    let selection: ArtworkSelection
    @Environment(ArtworkStore.self) private var store
    @State private var gate = ParentalGate()
    @State private var pendingDeletion: CustomPiece?
    @State private var deletionFailed = false
    @State private var editing = false
    @State private var replacement: CustomPiece?
    @State private var offer = false
    @State private var unlocked = false
    @State private var restoreResult: RestoreResult?
    @State private var showingRestoreResult = false
    private var pieces: [CustomPiece] { selection.library.items(for: kind) }
    private var selected: Artwork { selection.selected(for: kind, access: store.access) }

    private var classic: Bool { store.access.owned.contains(.classic) }
    private var limit: Int { store.access.customLimit }

    private var number: Int {
        (pieces.firstIndex { $0.id == replacement?.id } ?? pieces.count) + 1
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(kind == .image ? "Custom portraits" : "Custom backgrounds").font(.fredokaSecondary())
            if selection.library.incomplete {
                Text("Some saved artwork couldn’t load. Reopen the app before making changes.")
            } else if selection.library.cleanupPending {
                Text("Some unused image files couldn’t be removed. Cleanup will retry when you reopen the app.")
            }
            if !selection.library.incomplete && pieces.count > limit {
                LazyVGrid(columns: columns) { upgrade }
            }
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(pieces) { piece in
                    tile(piece).id(piece.revision)
                }
                if !selection.library.incomplete && pieces.count < limit {
                    action("Add", symbol: "plus") { start(nil) }
                    ForEach(0..<(limit - pieces.count - 1), id: \.self) { _ in
                        Circle().strokeBorder(.secondary, style: StrokeStyle(lineWidth: 1, dash: [5]))
                            .aspectRatio(1, contentMode: .fit)
                            .accessibilityElement()
                            .accessibilityLabel("Empty slot")
                            .accessibilityAddTraits(.isImage)
                    }
                } else if !selection.library.incomplete && !classic && pieces.count == 1 {
                    upgrade
                }
            }
        }
        .parentalGate(gate)
        .alert(item: $pendingDeletion) { piece in
            Alert(title: Text("Delete \(piece.name)?"),
                  primaryButton: .destructive(Text("Delete")) {
                      do {
                          try selection.delete(piece, access: store.access)
                      } catch {
                          deletionFailed = true
                      }
                  },
                  secondaryButton: .cancel())
        }
        .alert("Couldn’t delete artwork", isPresented: $deletionFailed) {
            Button("OK", role: .cancel) {}
        }
        .sheet(isPresented: $offer, onDismiss: {
            if restoreResult != nil {
                showingRestoreResult = true
            } else {
                continueAfterUpgrade()
            }
        }) {
            ArtworkPaywall(collection: .classic) { unlocked = true } restored: { restoreResult = $0 }
        }
        .alert("Collections", isPresented: $showingRestoreResult, presenting: restoreResult) { _ in
            Button("OK") {
                restoreResult = nil
                continueAfterUpgrade()
            }
        } message: { result in
            Text(result.message)
        }
        .sheet(isPresented: $editing, onDismiss: { replacement = nil }) {
            CustomArtworkEditor(
                kind: kind, replacement: replacement, number: number,
                portrait: selection.selected(for: .image, access: store.access), save: save
            )
        }
    }

    private func continueAfterUpgrade() {
        defer { unlocked = false }
        if unlocked && classic && pieces.count < limit { start(nil) }
    }

    private var upgrade: some View {
        action("Upgrade", symbol: "arrow.up.circle") { offer = true }
    }

    private func action(_ label: String, symbol: String, perform: @escaping () -> Void) -> some View {
        Button {
            gate.request(requiresCheck: true, action: perform)
        } label: {
            VStack {
                Circle().fill(Color.accentColor.opacity(0.12))
                    .aspectRatio(1, contentMode: .fit)
                    .overlay { Image(systemName: symbol).font(.title2) }
                Text(label).font(.fredokaSecondary(size: 12, relativeTo: .caption))
            }
        }
        .accessibilityLabel(label)
    }

    @ViewBuilder
    private func tile(_ piece: CustomPiece) -> some View {
        Button { selection.select(piece.artwork, access: store.access) } label: {
            VStack {
                ArtworkThumbnail(artwork: piece.artwork, isSelected: selected == piece.artwork, isLocked: false)
                Text(piece.name).font(.fredokaSecondary(size: 12, relativeTo: .caption))
                    .lineLimit(2)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(piece.name)
        .accessibilityAddTraits(selected == piece.artwork ? .isSelected : [])
        .contextMenu { managementActions(piece) }
        .accessibilityActions { managementActions(piece) }
    }

    @ViewBuilder
    private func managementActions(_ piece: CustomPiece) -> some View {
        if !selection.library.incomplete {
            availableManagementActions(piece)
        }
    }

    @ViewBuilder
    private func availableManagementActions(_ piece: CustomPiece) -> some View {
        if pieces.count <= limit {
            Button("Edit") {
                gate.request(requiresCheck: true) { start(piece) }
            }
        }
        Button("Delete", role: .destructive) {
            guard pendingDeletion == nil else { return }
            gate.request(requiresCheck: true) { pendingDeletion = piece }
        }
    }

    private func start(_ piece: CustomPiece?) {
        guard pieces.count < limit || (piece != nil && pieces.count == limit) else { return }
        replacement = piece
        editing = true
    }

    private func save(_ image: UIImage, _ name: String) -> Bool {
        selection.save(image, name: name, kind: kind, replacing: replacement, access: store.access)
    }
}
