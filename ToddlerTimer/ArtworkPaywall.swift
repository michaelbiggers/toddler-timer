import RevenueCat
import RevenueCatUI
import SwiftUI

struct ArtworkPaywall: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(ArtworkSubscription.self) private var subscription
    @State private var offering: Offering?
    @State private var loading = true
    @State private var inactiveSubscription = false

    let unlocked: () -> Void

    var body: some View {
        NavigationStack {
            if let offering {
                PaywallView(offering: offering)
                    .onPurchaseCompleted { customer in finish(active: subscription.receive(customer)) }
                    .onRestoreCompleted { customer in finish(active: subscription.receive(customer)) }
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
            if subscription.usesControlledStore { return }
            #endif
            offering = try? await subscription.currentOffering()
            loading = false
        }
        .alert("No active artwork subscription", isPresented: $inactiveSubscription) {
            Button("OK", role: .cancel) {}
        }
    }

    @ViewBuilder
    private var fallbackContent: some View {
        #if DEBUG
        if subscription.usesControlledStore {
            VStack(spacing: 12) {
                Button("Subscribe") { finish(active: subscription.purchaseFromControlledStore()) }
                    .buttonStyle(.borderedProminent)
                Button("Restore purchases") {
                    Task {
                        finish(active: (try? await subscription.restorePurchases()) == true)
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
                Text("Loading subscription").font(.fredokaRegular)
            }
        } else {
            ContentUnavailableView {
                Label {
                    Text("Subscription unavailable")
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

    private func finish(active: Bool) {
        guard active else {
            inactiveSubscription = true
            return
        }
        unlocked()
        dismiss()
    }
}
