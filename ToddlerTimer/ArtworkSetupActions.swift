import SwiftUI

struct ArtworkSetupActions: View {
    let customize: () -> Void
    let shuffle: () -> Void
    let settings: () -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                customizeButton
                shuffleButton
                settingsButton.labelStyle(.iconOnly)
            }

            VStack(spacing: 8) {
                customizeButton
                shuffleButton
                settingsButton
            }
        }
        .buttonStyle(.bordered)
    }

    private var customizeButton: some View {
        Button(action: customize) {
            Label("Customize", systemImage: "slider.horizontal.3")
                .fixedSize(horizontal: true, vertical: false)
                .frame(minHeight: 44)
        }
    }

    private var settingsButton: some View {
        Button(action: settings) {
            Label("Settings", systemImage: "gearshape")
                .fixedSize(horizontal: true, vertical: false)
                .frame(minWidth: 44, minHeight: 44)
        }
    }

    private var shuffleButton: some View {
        Button(action: shuffle) {
            Label("Shuffle", systemImage: "shuffle")
                .fixedSize(horizontal: true, vertical: false)
                .frame(minHeight: 44)
        }
    }
}
