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
        button("Customize", symbol: "slider.horizontal.3", action: customize)
    }

    private var shuffleButton: some View {
        button("Shuffle", symbol: "shuffle", action: shuffle)
    }

    private func button(_ title: LocalizedStringKey, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label {
                Text(title).font(.fredokaSecondary())
            } icon: {
                Image(systemName: symbol)
            }
            .fixedSize(horizontal: true, vertical: false)
            .frame(minHeight: 44)
        }
    }
}
