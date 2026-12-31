import RevenueCat
import RevenueCatUI
import SwiftUI

struct ArtworkPaywall: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(ArtworkSubscription.self) private var subscription
    @State private var offering: Offering?
    @State private var loading = true
    @State private var unavailable = false

    let collection: ArtworkCollection
    let unlocked: () -> Void

    var body: some View {
        NavigationStack {
            if let offering {
                PaywallView(offering: offering)
                    .onPurchaseCompleted { customer in receive(customer) }
                    .onPurchaseCancelled { dismiss() }
                    .onRestoreCompleted { customer in receive(customer) }
            } else {
                fallbackContent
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
            if subscription.hasControlledOffer { return }
            #endif
            offering = try? await subscription.offering(for: collection)
            loading = false
        }
        .alert("Couldn’t verify collection access", isPresented: $unavailable) {
            Button("OK", role: .cancel) {}
        }
    }

    @ViewBuilder
    private var fallbackContent: some View {
        #if DEBUG
        if subscription.hasControlledOffer {
            VStack(spacing: 12) {
                Button(collection == .winter ? "Buy Winter Collection" : "Buy Classic Collection") {
                    if subscription.purchaseFromControlledStore(collection) {
                        finish()
                    } else {
                        dismiss()
                    }
                }
                .buttonStyle(.borderedProminent)
                Button("Restore purchases") {
                    Task {
                        _ = try? await subscription.restorePurchases()
                        finish()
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
            ProgressView("Loading collection")
        } else {
            ContentUnavailableView(
                "Collection unavailable",
                systemImage: "lock",
                description: Text("Try again later. The free artwork and timer are still available.")
            )
        }
    }

    private func receive(_ customer: CustomerInfo) {
        subscription.receive(customer)
        finish()
    }

    private func finish() {
        guard subscription.access.owned.contains(collection) else {
            unavailable = true
            return
        }
        unlocked()
        dismiss()
    }
}
