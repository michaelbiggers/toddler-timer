import SwiftUI

struct TimerSettings: View {
    @AppStorage("reduceCelebrationMotion") private var reduceCelebrationMotion = false
    @Environment(ArtworkStore.self) private var artworkStore
    @State private var restoreResult: RestoreResult?
    @State private var isWorking = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Toggle("Reduce celebration motion", isOn: $reduceCelebrationMotion)
                Section("Collections") {
                    ForEach(artworkStore.access.collectionNames, id: \.self) { name in
                        Text(name)
                    }
                    Button("Restore purchases") {
                        isWorking = true
                        Task {
                            restoreResult = await artworkStore.restorePurchases()
                            isWorking = false
                        }
                    }
                    .disabled(isWorking)
                }

                Section("About") {
                    Link(destination: URL(string: "https://michaelbiggers.com/two-more-minutes/privacy")!) {
                        Label("Privacy Policy", systemImage: "arrow.up.right.square")
                    }
                }
            }
            .alert("Collections", isPresented: Binding(
                get: { restoreResult != nil },
                set: { if !$0 { restoreResult = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(restoreResult?.message ?? "")
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}
