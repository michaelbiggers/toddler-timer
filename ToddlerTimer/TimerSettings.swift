import SwiftUI

struct TimerSettings: View {
    @AppStorage("reduceCelebrationMotion") private var reduceCelebrationMotion = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Toggle("Reduce celebration motion", isOn: $reduceCelebrationMotion)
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
