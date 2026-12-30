import SwiftUI

enum TimerPalette {
    static let panel = Color(red: 1, green: 0.976, blue: 0.922)
    static let ink = Color(red: 0.125, green: 0.243, blue: 0.231)
}

struct TimerBackdrop: View {
    let asset: String
    let label: String

    var body: some View {
        GeometryReader { geometry in
            Image(asset, label: Text(label))
                .resizable()
                .scaledToFill()
                .frame(width: geometry.size.width, height: geometry.size.height)
                .clipped()
        }
        .ignoresSafeArea()
    }
}

struct TimerLayout<Portrait: View, Panel: View>: View {
    private let countingDown: Bool
    private let portrait: Portrait
    private let panel: Panel

    @State private var panelHeight: CGFloat = 0

    init(countingDown: Bool, @ViewBuilder portrait: () -> Portrait, @ViewBuilder panel: () -> Panel) {
        self.countingDown = countingDown
        self.portrait = portrait()
        self.panel = panel()
    }

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let overlap: CGFloat = 24
            let topSpace = max(24, size.height * 0.13)
            let bottomSpace: CGFloat = 24
            let panelWidth = min(420, max(0, size.width - 32))
            let heightForPortrait = size.height - topSpace - bottomSpace - panelHeight + overlap
            let widthLimit = panelWidth * (countingDown ? 0.85 : 0.79)
            let heightLimit = size.height * (countingDown ? 0.46 : 0.43)
            let portraitSize = min(360, widthLimit, heightLimit, max(88, heightForPortrait))

            ScrollView {
                VStack(spacing: -overlap) {
                    portrait
                        .frame(width: portraitSize, height: portraitSize)
                        .clipShape(Circle())
                        .overlay {
                            Circle().strokeBorder(TimerPalette.panel, lineWidth: 6)
                                .allowsHitTesting(false)
                        }
                        .shadow(color: TimerPalette.ink.opacity(0.25), radius: 6, y: 3)
                        .zIndex(1)

                    panel
                        .multilineTextAlignment(.center)
                        .foregroundStyle(TimerPalette.ink)
                        .environment(\.colorScheme, .light)
                        .padding(.horizontal, 20)
                        .padding(.top, overlap + 16)
                        .padding(.bottom, 24)
                        .frame(width: panelWidth)
                        .background(TimerPalette.panel, in: RoundedRectangle(cornerRadius: 36))
                        .shadow(color: TimerPalette.ink.opacity(0.18), radius: 8, y: 4)
                        .onGeometryChange(for: CGFloat.self) { proxy in
                            proxy.size.height
                        } action: { height in
                            panelHeight = height
                        }
                }
                .padding(.top, topSpace)
                .padding(.bottom, bottomSpace)
                .frame(minHeight: size.height)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}
