import SwiftUI

struct ArtworkSetupActions: View {
    let customize: () -> Void
    let shuffle: () -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                customizeButton
                shuffleButton
            }

            VStack(spacing: 8) {
                customizeButton
                shuffleButton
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

    private var shuffleButton: some View {
        Button(action: shuffle) {
            Label("Shuffle", systemImage: "shuffle")
                .fixedSize(horizontal: true, vertical: false)
                .frame(minHeight: 44)
        }
    }
}
