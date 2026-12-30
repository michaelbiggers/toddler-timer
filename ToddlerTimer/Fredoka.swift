import SwiftUI
import UIKit

extension Font {
    static func fredokaDisplay(size: CGFloat) -> Font {
        // Fredoka has named instances at 400, 500 and 600. The display weight
        // falls between named instances, so set the OpenType 'wght' axis directly.
        let weightAxis = 0x77676874
        let descriptor = UIFontDescriptor(name: "Fredoka-Light", size: size)
            .addingAttributes([
                .init(rawValue: kCTFontVariationAttribute as String): [weightAxis: 650]
            ])
        return Font(UIFont(descriptor: descriptor, size: size))
    }

    static func fredokaPrimary(size: CGFloat = 17) -> Font {
        .custom("Fredoka-SemiBold", size: size, relativeTo: .body)
    }

    static func fredokaSecondary(size: CGFloat = 17, relativeTo style: TextStyle = .body) -> Font {
        .custom("Fredoka-Medium", size: size, relativeTo: style)
    }

    static var fredokaRegular: Font {
        fredokaRegular(size: 17, relativeTo: .body)
    }

    static func fredokaRegular(size: CGFloat, relativeTo style: TextStyle) -> Font {
        .custom("Fredoka-Regular", size: size, relativeTo: style)
    }
}
