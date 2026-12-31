import Foundation
import Observation
import RevenueCat

struct ArtworkAccess: Equatable {
    static let unknown = ArtworkAccess(owned: [], isKnown: false)
    static let free = ArtworkAccess(owned: [])

    let owned: Set<ArtworkCollection>
    private let isKnown: Bool

    init(owned: Set<ArtworkCollection>, isKnown: Bool = true) {
        self.owned = owned.subtracting([.starter])
        self.isKnown = isKnown
    }

    var collectionNames: [String] {
        ArtworkCollection.allCases.filter(owned.contains).map(\.name)
    }

    func permits(_ artwork: Artwork) -> Bool {
        artwork.collection == .starter || owned.contains(artwork.collection)
    }
}

enum RestoreResult {
    case completed(ArtworkAccess)
    case failed

    var message: String {
        switch self {
        case .completed(let access):
            let names = access.collectionNames
            guard !names.isEmpty else { return String(localized: "No purchases found.") }
            return String(localized: "Restored \(names.formatted(.list(type: .and))).")
        case .failed:
            return String(localized: "Couldn’t restore purchases. Try again later.")
        }
    }
}

@MainActor
@Observable
final class ArtworkStore {
    private let purchases: Purchases?
    #if DEBUG
    private let controlledStore: ControlledArtworkStore?
    #endif
    private var lastUpdate: Date?
    private(set) var access: ArtworkAccess
    private static let ownershipKey = "verifiedArtworkCollections"

    init(bundle: Bundle = .main) {
        let saved = TimerPreferences.defaults.dictionary(forKey: Self.ownershipKey)
        let collections = saved?["collections"] as? [String] ?? []
        lastUpdate = saved?["requestDate"] as? Date
        access = ArtworkAccess(owned: Set(collections.compactMap(ArtworkCollection.init(rawValue:))))
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        controlledStore = arguments.contains("-UITestArtworkStore") && !arguments.contains("unconfigured")
            ? ControlledArtworkStore()
            : nil
        if arguments.contains("-UITestArtworkStore") {
            purchases = nil
            if controlledStore != nil { Task { await refresh() } }
            return
        }
        #endif
        let key = (bundle.object(forInfoDictionaryKey: "RevenueCatAPIKey") as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if key.isEmpty || key.hasPrefix("$(") {
            purchases = nil
        } else {
            purchases = Purchases.isConfigured ? Purchases.shared : Purchases.configure(withAPIKey: key)
            Task { await refresh() }
        }
    }

    #if DEBUG
    private(set) var pendingRefresh: CheckedContinuation<Void, Never>?

    func finishControlledRefresh() {
        pendingRefresh?.resume()
        pendingRefresh = nil
    }

    var hasControlledOffer: Bool {
        controlledStore != nil && !ProcessInfo.processInfo.arguments.contains("-UITestUnavailableArtworkOffer")
    }

    var canSimulateExpiry: Bool {
        controlledStore != nil && access.owned.contains(.classic)
            && ProcessInfo.processInfo.arguments.contains("-UITestArtworkExpiry")
    }

    func simulateExpiry() {
        guard canSimulateExpiry else { return }
        record(.free, at: Date())
    }

    func purchaseFromControlledStore(_ collection: ArtworkCollection) -> Bool {
        guard let controlledStore, let purchased = controlledStore.purchase(collection, access: access) else {
            return false
        }
        record(purchased, at: Date())
        return true
    }
    #endif

    private func refresh() async {
        // A purchase or restore made while this request is in flight takes precedence,
        // even if the launch response gets a later server timestamp.
        let previousUpdate = lastUpdate
        #if DEBUG
        if let controlledStore {
            if ProcessInfo.processInfo.arguments.contains("delayed") {
                await withCheckedContinuation { pendingRefresh = $0 }
            }
            guard let result = try? controlledStore.refresh(), previousUpdate == lastUpdate else { return }
            record(result.access, at: result.date)
            return
        }
        #endif
        guard let purchases,
              let customer = try? await purchases.customerInfo(fetchPolicy: .fetchCurrent),
              previousUpdate == lastUpdate else { return }
        receive(customer)
    }

    func restorePurchases() async -> RestoreResult {
        #if DEBUG
        if let controlledStore {
            guard let restored = try? controlledStore.restore(),
                  record(restored, at: Date()) else { return .failed }
            return .completed(access)
        }
        #endif
        guard let customer = try? await purchases?.restorePurchases() else { return .failed }
        return receive(customer) ? .completed(access) : .failed
    }

    func offering(for collection: ArtworkCollection) async throws -> Offering? {
        guard let purchases, let identifier = collection.storeIdentifier,
              let offering = try await purchases.offerings()[identifier],
              offering.hasPaywall, offering.availablePackages.count == 1,
              let product = offering.lifetime?.storeProduct,
              product.productIdentifier == identifier, product.productType == .nonConsumable else {
            return nil
        }
        return offering
    }

    @discardableResult
    func receive(_ customer: CustomerInfo) -> Bool {
        // Offline StoreKit results may omit entitlements known to RevenueCat.
        guard customer.entitlements.verification != .verifiedOnDevice,
              customer.entitlements.verification != .failed else { return false }
        let owned = ArtworkCollection.allCases.filter { collection in
            guard let id = collection.storeIdentifier else { return false }
            return customer.entitlements[id]?.isActive == true
        }
        return record(ArtworkAccess(owned: Set(owned)), at: customer.requestDate)
    }

    @discardableResult
    private func record(_ receivedAccess: ArtworkAccess, at date: Date) -> Bool {
        if lastUpdate.map({ date > $0 }) ?? true {
            lastUpdate = date
            access = receivedAccess
            TimerPreferences.defaults.set([
                "collections": receivedAccess.owned.map(\.rawValue),
                "requestDate": date
            ], forKey: Self.ownershipKey)
        }
        return lastUpdate == date && receivedAccess == access
    }
}

#if DEBUG
private struct ControlledArtworkStore {
    func refresh() throws -> (access: ArtworkAccess, date: Date) {
        let arguments = ProcessInfo.processInfo.arguments
        if let flag = arguments.firstIndex(of: "-UITestArtworkRefresh") {
            switch arguments[flag + 1] {
            case "failure": throw URLError(.notConnectedToInternet)
            case "stale": return (.free, .distantPast)
            case "weeksAgo": return (initialAccess, Date(timeIntervalSinceNow: -60 * 86_400))
            default: break
            }
        }
        return (initialAccess, Date())
    }

    var initialAccess: ArtworkAccess { collections(for: "-UITestOwnedCollections") }

    private func collections(for argument: String) -> ArtworkAccess {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: argument),
              let ids = arguments.dropFirst(index + 1).first else { return .free }
        return ArtworkAccess(owned: Set(ids.split(separator: ",").compactMap {
            ArtworkCollection(rawValue: String($0))
        }))
    }

    func purchase(_ collection: ArtworkCollection, access: ArtworkAccess) -> ArtworkAccess? {
        if ProcessInfo.processInfo.arguments.contains("-UITestCancelArtworkPurchase") { return nil }
        return ArtworkAccess(owned: access.owned.union([collection]))
    }

    func restore() throws -> ArtworkAccess {
        if ProcessInfo.processInfo.arguments.contains("-UITestRestoreFailure") {
            throw URLError(.notConnectedToInternet)
        }
        return collections(for: "-UITestRestorableCollections")
    }
}
#endif
