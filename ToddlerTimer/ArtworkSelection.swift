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
    let requiresSubscription: Bool

    init(asset: String, name: String, kind: Kind, requiresSubscription: Bool = false) {
        self.asset = asset
        self.name = name
        self.kind = kind
        self.requiresSubscription = requiresSubscription
    }
}

@MainActor
enum ArtworkCatalog {
    private static let artwork = [
        Artwork.Kind.image.starter,
        Artwork(asset: "Fox", name: "Fox", kind: .image),
        Artwork(asset: "Bear", name: "Bear", kind: .image, requiresSubscription: true),
        Artwork(asset: "Bunny", name: "Bunny", kind: .image, requiresSubscription: true),
        Artwork(asset: "Kitten", name: "Kitten", kind: .image, requiresSubscription: true),
        Artwork(asset: "Airplane", name: "Airplane", kind: .image, requiresSubscription: true),
        Artwork(asset: "Apple", name: "Apple", kind: .image, requiresSubscription: true),
        Artwork(asset: "Cow", name: "Cow", kind: .image, requiresSubscription: true),
        Artwork(asset: "Excavator", name: "Excavator", kind: .image, requiresSubscription: true),
        Artwork(asset: "Flashlight", name: "Flashlight", kind: .image, requiresSubscription: true),
        Artwork(asset: "Goldfish", name: "Goldfish", kind: .image, requiresSubscription: true),
        Artwork(asset: "Octopus", name: "Octopus", kind: .image, requiresSubscription: true),
        Artwork(asset: "RedLight", name: "Red Light", kind: .image, requiresSubscription: true),
        Artwork(asset: "RocketShip", name: "Rocket Ship", kind: .image, requiresSubscription: true),
        Artwork(asset: "Strawberry", name: "Strawberry", kind: .image, requiresSubscription: true),
        Artwork(asset: "TrashTruck", name: "Trash Truck", kind: .image, requiresSubscription: true),
        Artwork.Kind.background.starter,
        Artwork(asset: "Meadow", name: "Meadow", kind: .background),
        Artwork(asset: "Sunset", name: "Sunset", kind: .background, requiresSubscription: true),
        Artwork(asset: "Beach", name: "Beach", kind: .background, requiresSubscription: true),
        Artwork(asset: "SnowyWoods", name: "Snowy Woods", kind: .background, requiresSubscription: true)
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

    func selected(for kind: Artwork.Kind, access: ArtworkAccess) -> Artwork {
        let saved = kind == .image ? image : background
        return access.permits(saved) ? saved : kind.starter
    }

    func select(_ artwork: Artwork, access: ArtworkAccess) {
        guard access.permits(artwork),
              ArtworkCatalog.choices(for: artwork.kind).contains(artwork) else { return }

        switch artwork.kind {
        case .image: image = artwork
        case .background: background = artwork
        }

        preferences.set(artwork.id, forKey: artwork.kind.preferenceKey)
    }

    @discardableResult
    func replaceUnavailable(access: ArtworkAccess) -> Bool {
        guard access == .free else { return false }
        let unavailable = [image, background].filter { !access.permits($0) }
        for artwork in unavailable {
            select(artwork.kind.starter, access: access)
        }
        return !unavailable.isEmpty
    }

    func shuffle(access: ArtworkAccess) {
        let images = ArtworkCatalog.choices(for: .image).filter(access.permits)
        let backgrounds = ArtworkCatalog.choices(for: .background).filter(access.permits)
        let image = selected(for: .image, access: access)
        let background = selected(for: .background, access: access)
        let pairs = images.flatMap { image in
            backgrounds.map { (image: image, background: $0) }
        }
        let alternatives = pairs.filter { $0.image != image || $0.background != background }

        #if DEBUG
        let useLastPair = ProcessInfo.processInfo.arguments.contains("-UITestArtworkSubscription")
        let chosenPair = useLastPair ? alternatives.last : alternatives.randomElement()
        #else
        let chosenPair = alternatives.randomElement()
        #endif

        guard let pair = chosenPair else { return }
        select(pair.image, access: access)
        select(pair.background, access: access)
    }

    private static func restore(_ kind: Artwork.Kind, from preferences: UserDefaults) -> Artwork {
        let savedID = preferences.string(forKey: kind.preferenceKey)
        return ArtworkCatalog.choices(for: kind).first { $0.id == savedID } ?? kind.starter
    }
}
