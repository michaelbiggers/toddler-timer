import RevenueCat
import RevenueCatUI
import SwiftUI

struct ArtworkPaywall: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(ArtworkStore.self) private var artworkStore
    @State private var offering: Offering?
    @State private var loading = true
    @State private var unavailable = false

    let collection: ArtworkCollection
    let unlocked: () -> Void
    let restored: (RestoreResult) -> Void

    var body: some View {
        NavigationStack {
            if let offering {
                PaywallView(offering: offering)
                    .onPurchaseCompleted { customer in receive(customer) }
                    .onPurchaseCancelled { dismiss() }
                    .onRestoreCompleted { customer in
                        finishRestore(artworkStore.receive(customer))
                    }
                    .onRestoreFailure { _ in finishRestore(.failed) }
            } else {
                fallbackContent
                    .font(.fredokaRegular)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button { dismiss() } label: {
                                Image(systemName: "xmark")
                            }
                            .accessibilityLabel("Close offer")
                        }
                    }
            }
        }
        .task {
            #if DEBUG
            if artworkStore.hasControlledOffer { return }
            #endif
            offering = try? await artworkStore.offering(for: collection)
            loading = false
        }
        .alert("Couldn’t verify collection access", isPresented: $unavailable) {
            Button("OK", role: .cancel) {}
        }
    }

    @ViewBuilder
    private var fallbackContent: some View {
        #if DEBUG
        if artworkStore.hasControlledOffer {
            VStack(spacing: 12) {
                Button("Buy \(collection.name)") {
                    if artworkStore.purchaseFromControlledStore(collection) {
                        finish()
                    } else {
                        dismiss()
                    }
                }
                .buttonStyle(.borderedProminent)
                Button("Restore purchases") {
                    Task {
                        finishRestore(await artworkStore.restorePurchases())
                    }
                }
            }
        } else {
            offeringStatus
        }
        #else
        offeringStatus
        #endif
    }

    @ViewBuilder
    private var offeringStatus: some View {
        if loading {
            ProgressView {
                Text("Loading collection").font(.fredokaRegular)
            }
        } else {
            ContentUnavailableView {
                Label {
                    Text("Collection unavailable")
                        .font(.fredokaRegular(size: 22, relativeTo: .title2))
                } icon: {
                    Image(systemName: "lock")
                }
            } description: {
                Text("Try again later. The free artwork and timer are still available.")
                    .font(.fredokaRegular(size: 15, relativeTo: .subheadline))
            }
        }
    }

    private func receive(_ customer: CustomerInfo) {
        artworkStore.receive(customer)
        finish()
    }

    private func finishRestore(_ result: RestoreResult) {
        if case .completed(let access) = result, access.owned.contains(collection) {
            unlocked()
        }
        restored(result)
        dismiss()
    }

    private func finish() {
        guard artworkStore.access.owned.contains(collection) else {
            unavailable = true
            return
        }
        unlocked()
        dismiss()
    }
}
