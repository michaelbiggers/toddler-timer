import Foundation
import Observation
import UIKit

enum ArtworkCollection: String, CaseIterable {
    case starter
    case classic
    #if DEBUG
    case winter
    #endif

    var name: String {
        switch self {
        case .starter: String(localized: "Starter Collection")
        case .classic: String(localized: "Classic Collection")
        #if DEBUG
        case .winter: "Winter Collection"
        #endif
        }
    }

    var storeIdentifier: String? {
        switch self {
        case .starter: nil
        case .classic: "classic_collection"
        #if DEBUG
        case .winter: nil
        #endif
        }
    }
}

struct Artwork: Identifiable, Equatable {
    enum Kind: String, Codable, CaseIterable, Identifiable {
        case image = "Image"
        case background = "Background"

        var id: Self { self }

        var starter: Artwork {
            switch self {
            case .image: Artwork(asset: "Puppy", name: "Puppy", kind: self, collection: .starter)
            case .background: Artwork(asset: "Orchard", name: "Orchard", kind: self, collection: .starter)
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

    enum Origin: Equatable {
        case bundled(ArtworkCollection)
        case custom(UIImage)
    }

    let origin: Origin

    init(asset: String, name: String, kind: Kind, origin: Origin) {
        self.asset = asset
        self.name = name
        self.kind = kind
        self.origin = origin
    }

    init(asset: String, name: String, kind: Kind, collection: ArtworkCollection) {
        self.init(asset: asset, name: name, kind: kind, origin: .bundled(collection))
    }

    var customImage: UIImage? {
        guard case .custom(let image) = origin else { return nil }
        return image
    }

    var id: String { asset }
}

@MainActor
enum ArtworkCatalog {
    private static var winterArtwork: ArtworkCollection {
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-UITestArtworkStore"), arguments.contains("-UITestSecondCollection") {
            return .winter
        }
        #endif
        return .classic
    }

    private static let artwork = [
        Artwork.Kind.image.starter,
        Artwork(asset: "Fox", name: "Fox", kind: .image, collection: .starter),
        Artwork(asset: "Bear", name: "Bear", kind: .image, collection: .classic),
        Artwork(asset: "Bunny", name: "Bunny", kind: .image, collection: winterArtwork),
        Artwork(asset: "Kitten", name: "Kitten", kind: .image, collection: .classic),
        Artwork(asset: "Airplane", name: "Airplane", kind: .image, collection: .classic),
        Artwork(asset: "Apple", name: "Apple", kind: .image, collection: .classic),
        Artwork(asset: "Cow", name: "Cow", kind: .image, collection: .classic),
        Artwork(asset: "Excavator", name: "Excavator", kind: .image, collection: .classic),
        Artwork(asset: "Flashlight", name: "Flashlight", kind: .image, collection: .classic),
        Artwork(asset: "Goldfish", name: "Goldfish", kind: .image, collection: .classic),
        Artwork(asset: "Octopus", name: "Octopus", kind: .image, collection: .classic),
        Artwork(asset: "RedLight", name: "Red Light", kind: .image, collection: .classic),
        Artwork(asset: "RocketShip", name: "Rocket Ship", kind: .image, collection: .classic),
        Artwork(asset: "Strawberry", name: "Strawberry", kind: .image, collection: .classic),
        Artwork(asset: "TrashTruck", name: "Trash Truck", kind: .image, collection: .classic),
        Artwork.Kind.background.starter,
        Artwork(asset: "Meadow", name: "Meadow", kind: .background, collection: .starter),
        Artwork(asset: "Sunset", name: "Sunset", kind: .background, collection: .classic),
        Artwork(asset: "Beach", name: "Beach", kind: .background, collection: .classic),
        Artwork(asset: "SnowyWoods", name: "Snowy Woods", kind: .background, collection: winterArtwork)
    ].filter { UIImage(named: $0.asset) != nil }

    static func choices(for kind: Artwork.Kind) -> [Artwork] {
        artwork.filter { $0.kind == kind }
    }
}

@MainActor
@Observable
final class ArtworkSelection {
    private let preferences: UserDefaults
    private(set) var library: CustomArtworkLibrary
    private(set) var image: Artwork
    private(set) var background: Artwork

    init(preferences: UserDefaults) {
        self.preferences = preferences
        let library = CustomArtworkLibrary()
        self.library = library
        image = Self.restore(.image, from: preferences, library: library)
        background = Self.restore(.background, from: preferences, library: library)
    }

    func selected(for kind: Artwork.Kind, access: ArtworkAccess) -> Artwork {
        let saved = kind == .image ? image : background
        return access.permits(saved) ? saved : kind.starter
    }

    func select(_ artwork: Artwork, access: ArtworkAccess) {
        guard access.permits(artwork),
              ArtworkCatalog.choices(for: artwork.kind).contains(artwork)
                || library.items(for: artwork.kind).contains(where: { $0.artwork == artwork }) else { return }

        switch artwork.kind {
        case .image: image = artwork
        case .background: background = artwork
        }

        preferences.set(artwork.id, forKey: artwork.kind.preferenceKey)
    }

    func save(_ image: UIImage, name: String, kind: Artwork.Kind, access: ArtworkAccess) -> Bool {
        library.save(image, name: name, kind: kind, access: access)
    }

    func rename(_ piece: CustomPiece, to name: String, access: ArtworkAccess) throws {
        let renamed = try library.rename(piece, to: name)
        if selected(for: renamed.kind, access: access).id == renamed.id {
            select(renamed, access: access)
        }
    }

    func delete(_ piece: CustomPiece, access: ArtworkAccess) throws {
        try library.delete(piece)
        let kind = piece.record.kind
        if selected(for: kind, access: access).id == piece.id.uuidString {
            select(kind.starter, access: access)
        }
    }

    @discardableResult
    func replaceUnavailable(access: ArtworkAccess) -> Bool {
        let unavailable = [image, background].filter { !access.permits($0) }
        for artwork in unavailable {
            select(artwork.kind.starter, access: access)
        }
        return !unavailable.isEmpty
    }

    func shuffle(access: ArtworkAccess) {
        var images = ArtworkCatalog.choices(for: .image).filter(access.permits)
        var backgrounds = ArtworkCatalog.choices(for: .background).filter(access.permits)
        if preferences.bool(forKey: "includeCustomImagesInShuffle") {
            images += library.items(for: .image).map(\.artwork)
            backgrounds += library.items(for: .background).map(\.artwork)
        }

        let image = selected(for: .image, access: access)
        let background = selected(for: .background, access: access)
        let pairs = images.flatMap { image in
            backgrounds.map { (image: image, background: $0) }
        }
        let alternatives = pairs.filter { $0.image != image || $0.background != background }

        #if DEBUG
        let useLastPair = ProcessInfo.processInfo.arguments.contains("-UITestArtworkStore")
        let chosenPair = useLastPair ? alternatives.last : alternatives.randomElement()
        #else
        let chosenPair = alternatives.randomElement()
        #endif

        guard let pair = chosenPair else { return }
        select(pair.image, access: access)
        select(pair.background, access: access)
    }

    private static func restore(_ kind: Artwork.Kind, from preferences: UserDefaults, library: CustomArtworkLibrary) -> Artwork {
        let savedID = preferences.string(forKey: kind.preferenceKey)
        return ArtworkCatalog.choices(for: kind).first { $0.id == savedID }
            ?? library.items(for: kind).first { $0.id.uuidString == savedID }?.artwork
            ?? kind.starter
    }
}
