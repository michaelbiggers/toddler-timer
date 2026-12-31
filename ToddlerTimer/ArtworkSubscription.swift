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

    func permits(_ artwork: Artwork) -> Bool {
        artwork.collection == .starter || owned.contains(artwork.collection)
    }
}

@MainActor
@Observable
final class ArtworkSubscription {
    private let purchases: Purchases?
    #if DEBUG
    private let controlledStore: ControlledArtworkStore?
    #endif
    private var lastUpdate: Date?
    private(set) var access: ArtworkAccess
    private(set) var expirationDate: Date?

    init(bundle: Bundle = .main) {
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        controlledStore = arguments.contains("-UITestArtworkSubscription")
            ? ControlledArtworkStore(hasRestorableSubscription: arguments.contains("-UITestRestorableArtworkSubscription"))
            : nil
        if let controlledStore {
            purchases = nil
            access = controlledStore.initialAccess
            return
        }
        #endif
        let key = (bundle.object(forInfoDictionaryKey: "RevenueCatAPIKey") as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if key.isEmpty || key.hasPrefix("$(") {
            purchases = nil
            access = .free
        } else {
            purchases = Purchases.isConfigured ? Purchases.shared : Purchases.configure(withAPIKey: key)
            access = .unknown
        }
    }

    var isConfigured: Bool {
        #if DEBUG
        if controlledStore != nil { return true }
        #endif
        return purchases != nil
    }

    #if DEBUG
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

    func watchStoreUpdates() async {
        guard let purchases else { return }
        for await customer in purchases.customerInfoStream {
            receive(customer)
        }
    }

    func refresh() async {
        guard let purchases,
              let customer = try? await purchases.customerInfo(fetchPolicy: .fetchCurrent),
              !Task.isCancelled else { return }
        receive(customer)
    }

    func watchExpiration() async {
        guard let expiration = expirationDate else { return }
        while !Task.isCancelled, expirationDate == expiration {
            let remaining = expiration.timeIntervalSinceNow
            if remaining <= 0 {
                // Let RevenueCat determine whether the subscription renewed or expired.
                await refresh()
            }
            try? await Task.sleep(for: .seconds(remaining > 0 ? remaining : 60))
        }
    }

    @discardableResult
    func restorePurchases() async throws -> Bool {
        #if DEBUG
        if let controlledStore {
            return record(controlledStore.restore(), at: Date())
        }
        #endif
        guard let purchases else { return false }
        let customer = try await purchases.restorePurchases()
        return receive(customer)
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
        let entitlement = ArtworkCollection.classic.storeIdentifier.flatMap { customer.entitlements[$0] }
        let receivedAccess: ArtworkAccess = entitlement?.isActive == true ? ArtworkAccess(owned: [.classic]) : .free
        return record(receivedAccess, at: customer.requestDate, expirationDate: entitlement?.expirationDate)
    }

    func manageSubscription() async throws {
        try await purchases?.showManageSubscriptions()
    }

    @discardableResult
    private func record(_ receivedAccess: ArtworkAccess, at date: Date, expirationDate: Date? = nil) -> Bool {
        if lastUpdate.map({ date >= $0 }) ?? true {
            lastUpdate = date
            access = receivedAccess
            self.expirationDate = receivedAccess.owned.contains(.classic) ? expirationDate : nil
        }
        return receivedAccess.owned.contains(.classic) && access.owned.contains(.classic)
    }
}

#if DEBUG
private struct ControlledArtworkStore {
    let hasRestorableSubscription: Bool

    var initialAccess: ArtworkAccess {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: "-UITestOwnedCollections"),
              let ids = arguments.dropFirst(index + 1).first else { return .free }
        return ArtworkAccess(owned: Set(ids.split(separator: ",").compactMap {
            ArtworkCollection(rawValue: String($0))
        }))
    }

    func purchase(_ collection: ArtworkCollection, access: ArtworkAccess) -> ArtworkAccess? {
        if ProcessInfo.processInfo.arguments.contains("-UITestCancelArtworkPurchase") { return nil }
        return ArtworkAccess(owned: access.owned.union([collection]))
    }

    func restore() -> ArtworkAccess {
        hasRestorableSubscription ? ArtworkAccess(owned: [.classic]) : .free
    }
}
#endif
