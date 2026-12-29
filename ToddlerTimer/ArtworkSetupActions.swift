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
            Label {
                Text("Customize").font(.fredokaSecondary())
            } icon: {
                Image(systemName: "slider.horizontal.3")
            }
                .fixedSize(horizontal: true, vertical: false)
                .frame(minHeight: 44)
        }
    }

    private var shuffleButton: some View {
        Button(action: shuffle) {
            Label {
                Text("Shuffle").font(.fredokaSecondary())
            } icon: {
                Image(systemName: "shuffle")
            }
                .fixedSize(horizontal: true, vertical: false)
                .frame(minHeight: 44)
        }
    }
}
