import SwiftUI

struct TimerPortrait: View {
    let image: Artwork
    let sample: TimerSession.Sample

    @Environment(\.accessibilityReduceMotion) private var accessibilityReduceMotion
    @AppStorage("reduceCelebrationMotion") private var reduceFinaleMotion = false

    var body: some View {
        GeometryReader { geometry in
            image.timerImage
                .resizable()
                .accessibilityLabel(Text(image.name))
                .scaledToFill()
                .frame(width: geometry.size.width, height: geometry.size.height)
                .overlay {
                    UnrevealedPortrait(revealFraction: sample.revealFraction)
                        .fill(TimerPalette.ink)
                        .accessibilityHidden(true)
                        .allowsHitTesting(false)
                }
                .overlay {
                    if let cueOpacity {
                        Text(sample.displayedSeconds, format: .number)
                            .font(.fredokaDisplay(size: geometry.size.width * 0.48))
                            .foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.9), radius: 3, y: 2)
                            .shadow(color: .black.opacity(0.85), radius: 5)
                            .opacity(cueOpacity)
                            .accessibilityHidden(true)
                            .allowsHitTesting(false)
                    }
                }
        }
    }

    private var cueOpacity: Double? {
        let number = sample.displayedSeconds
        guard sample.phase == .running, number == 10 || (1...5).contains(number) else { return nil }

        let elapsed = Double(number) - sample.remaining
        let fadeIn = 0.120
        let fadeOut = 0.180
        let cueDuration = fadeIn + 0.600 + fadeOut
        guard elapsed < cueDuration else { return nil }
        if accessibilityReduceMotion || reduceFinaleMotion { return 1 }
        return min(elapsed / fadeIn, 1, (cueDuration - elapsed) / fadeOut)
    }
}

private struct UnrevealedPortrait: Shape {
    let revealFraction: Double

    func path(in rect: CGRect) -> Path {
        if revealFraction == 0 {
            return Path(ellipseIn: rect)
        }

        var path = Path()
        guard revealFraction < 1 else { return path }

        let center = CGPoint(x: rect.midX, y: rect.midY)
        path.move(to: center)
        path.addRelativeArc(
            center: center,
            radius: min(rect.width, rect.height) / 2,
            startAngle: .degrees(-90 + 360 * revealFraction),
            delta: .degrees(360 * (1 - revealFraction))
        )
        path.closeSubpath()
        return path
    }
}

extension Artwork {
    var timerImage: Image {
        if let customImage { return Image(uiImage: customImage) }
        return Image(asset, label: Text(name))
    }
}
