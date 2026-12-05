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
            Group {
                if let offering {
                    PaywallView(offering: offering)
                        .onPurchaseCompleted { customer in finish(with: customer) }
                        .onRestoreCompleted { customer in finish(with: customer) }
                } else if loading {
                    ProgressView("Loading subscription")
                } else {
                    ContentUnavailableView(
                        "Subscription unavailable",
                        systemImage: "lock",
                        description: Text("Try again later. The free artwork and timer are still available.")
                    )
                }
            }
            .navigationTitle("Subscriber artwork")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Close") { dismiss() }
                        .accessibilityLabel("Close offer")
                }
            }
        }
        .task {
            offering = try? await subscription.currentOffering()
            loading = false
        }
        .alert("No active artwork subscription", isPresented: $inactiveSubscription) {
            Button("OK", role: .cancel) {}
        }
    }

    private func finish(with customer: CustomerInfo) {
        guard subscription.receive(customer) else {
            inactiveSubscription = true
            return
        }
        unlocked()
        dismiss()
    }
}
