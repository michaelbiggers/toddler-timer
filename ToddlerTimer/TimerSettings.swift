import SwiftUI

enum FinalePlacement: String {
    case inFront
    case behind
}

struct TimerSettings: View {
    @Binding var showHours: Bool
    @Binding var playFinaleOnStop: Bool
    @AppStorage("finalePlacement") private var finalePlacement = FinalePlacement.inFront
    @AppStorage("reduceCelebrationMotion") private var reduceCelebrationMotion = false
    @Environment(ArtworkSubscription.self) private var subscription
    @State private var subscriptionStatus: String?
    @State private var isWorking = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Timer Behavior") {
                    VStack(alignment: .leading, spacing: 4) {
                        Toggle("Show Hours", isOn: $showHours)
                        Text("Set timers for 1 hour or more.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Toggle("Play Finale on Stop", isOn: $playFinaleOnStop)
                        Text("Show the finale when you stop early.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    Picker("Finale Placement", selection: $finalePlacement) {
                        Text("In Front").tag(FinalePlacement.inFront)
                        Text("Behind").tag(FinalePlacement.behind)
                    }
                    .pickerStyle(.menu)
                    Toggle("Reduce Finale Motion", isOn: $reduceCelebrationMotion)
                }
                Section("Subscription") {
                    Button("Restore purchases") {
                        performSubscriptionAction {
                            subscriptionStatus = try await subscription.restorePurchases()
                                ? String(localized: "Subscriber artwork restored.")
                                : String(localized: "No active subscription found.")
                        }
                    }
                    Button("Manage subscription") {
                        performSubscriptionAction {
                            try await subscription.manageSubscription()
                        }
                    }
                    if !subscription.isConfigured {
                        Text("Subscriptions are currently unavailable.")
                    }
                }
                .disabled(isWorking || !subscription.isConfigured)

                Section("About") {
                    Link(destination: URL(string: "https://michaelbiggers.com/two-more-minutes/privacy")!) {
                        Label("Privacy Policy", systemImage: "arrow.up.right.square")
                    }
                }
            }
            .font(.fredokaRegular)
            .alert("Subscription", isPresented: Binding(
                get: { subscriptionStatus != nil },
                set: { if !$0 { subscriptionStatus = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(subscriptionStatus ?? "")
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Settings").font(.fredokaRegular)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Close") { dismiss() }
                        .font(.fredokaRegular)
                }
            }
        }
    }

    private func performSubscriptionAction(_ action: @escaping @MainActor () async throws -> Void) {
        isWorking = true
        Task {
            defer { isWorking = false }
            do {
                try await action()
            } catch {
                subscriptionStatus = String(localized: "Couldn’t complete the subscription request. Try again.")
            }
        }
    }
}
