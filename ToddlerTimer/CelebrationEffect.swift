import SwiftUI

struct CelebrationEffect: View {
    static let duration: TimeInterval = 4

    let celebration: Celebration
    let elapsed: TimeInterval
    let reduceMotion: Bool
    let accessibilityName: Text

    var body: some View {
        Canvas { context, size in
            let fontSize = min(39, size.width / 9, size.height / 5)
            let symbol = context.resolve(Text(celebration.rawValue).font(.system(size: fontSize)))
            let drawableWidth = max(0, size.width - fontSize)

            if reduceMotion {
                for point in Self.stillPositions {
                    context.draw(symbol, at: CGPoint(
                        x: fontSize / 2 + point.x * drawableWidth,
                        y: fontSize / 2 + point.y * (size.height - fontSize)
                    ))
                }
            } else {
                for index in 0..<22 {
                    let delay = Double(index) * 0.078
                    let travelTime = 1.8 + Double(index % 5) * 0.12
                    let progress = (elapsed - delay) / travelTime
                    guard (0...1).contains(progress) else { continue }

                    // Assign neighboring drops to widely spaced lanes.
                    let lane = CGFloat((index * 7 + 3) % 22) / 21
                    let center = CGPoint(
                        x: fontSize / 2 + lane * drawableWidth,
                        y: -fontSize / 2 + progress * (size.height + fontSize)
                    )
                    var drop = context
                    drop.translateBy(x: center.x, y: center.y)
                    drop.rotate(by: .degrees(-10 + 22 * progress))
                    drop.draw(symbol, at: .zero)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityRepresentation {
            Image(systemName: "sparkles")
                .accessibilityLabel(accessibilityName)
        }
    }

    private static let stillPositions: [CGPoint] = [
        CGPoint(x: 0.07, y: 0.16), CGPoint(x: 0.22, y: 0.085),
        CGPoint(x: 0.45, y: 0.135), CGPoint(x: 0.69, y: 0.075),
        CGPoint(x: 0.89, y: 0.17), CGPoint(x: 0.09, y: 0.34),
        CGPoint(x: 0.92, y: 0.38)
    ]
}
