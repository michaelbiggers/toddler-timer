import Foundation
import Observation
import UIKit

struct Artwork: Identifiable, Equatable {
    enum Kind: String, CaseIterable, Identifiable {
        case image = "Image"
        case background = "Background"

        var id: Self { self }

        var starter: Artwork {
            switch self {
            case .image: Artwork(asset: "Puppy", name: "Puppy", kind: self)
            case .background: Artwork(asset: "Orchard", name: "Orchard", kind: self)
            }
        }

        var preferenceKey: String {
            switch self {
            case .image: "selectedImage"
            case .background: "selectedBackground"
            }
        }
    }

    let asset: String
    let name: String
    let kind: Kind

    var id: String { asset }
}

@MainActor
enum ArtworkCatalog {
    private static let artwork = [
        Artwork.Kind.image.starter,
        Artwork(asset: "Fox", name: "Fox", kind: .image),
        Artwork.Kind.background.starter,
        Artwork(asset: "Meadow", name: "Meadow", kind: .background)
    ].filter { UIImage(named: $0.asset) != nil }

    static func choices(for kind: Artwork.Kind) -> [Artwork] {
        artwork.filter { $0.kind == kind }
    }
}

@MainActor
@Observable
final class ArtworkSelection {
    private let preferences: UserDefaults
    private(set) var image: Artwork
    private(set) var background: Artwork

    init(preferences: UserDefaults) {
        self.preferences = preferences
        image = Self.restore(.image, from: preferences)
        background = Self.restore(.background, from: preferences)
    }

    func selected(for kind: Artwork.Kind) -> Artwork {
        switch kind {
        case .image: image
        case .background: background
        }
    }

    func select(_ artwork: Artwork) {
        guard ArtworkCatalog.choices(for: artwork.kind).contains(artwork) else { return }

        switch artwork.kind {
        case .image: image = artwork
        case .background: background = artwork
        }

        preferences.set(artwork.id, forKey: artwork.kind.preferenceKey)
    }

    func shuffle() {
        let images = ArtworkCatalog.choices(for: .image)
        let backgrounds = ArtworkCatalog.choices(for: .background)
        let pairs = images.flatMap { image in
            backgrounds.map { (image: image, background: $0) }
        }
        let alternatives = pairs.filter { $0.image != image || $0.background != background }

        guard let pair = alternatives.randomElement() else { return }
        select(pair.image)
        select(pair.background)
    }

    private static func restore(_ kind: Artwork.Kind, from preferences: UserDefaults) -> Artwork {
        let savedID = preferences.string(forKey: kind.preferenceKey)
        return ArtworkCatalog.choices(for: kind).first { $0.id == savedID } ?? kind.starter
    }
}
