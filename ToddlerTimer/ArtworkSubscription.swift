import Foundation
import Observation
import RevenueCat

enum ArtworkAccess: Equatable {
    case unknown
    case free
    case subscribed

    func permits(_ artwork: Artwork) -> Bool {
        !artwork.requiresSubscription || self == .subscribed
    }
}

@MainActor
@Observable
final class ArtworkSubscription {
    private static let entitlementID = "subscriber_artwork"

    private let purchases: Purchases?
    #if DEBUG
    private let controlledStore: ControlledArtworkStore?
    #endif
    private var lastUpdate: Date?
    private(set) var access: ArtworkAccess
    private(set) var managementURL: URL?

    init(bundle: Bundle = .main) {
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        controlledStore = arguments.contains("-UITestArtworkSubscription")
            ? ControlledArtworkStore(hasRestorableSubscription: arguments.contains("-UITestRestorableArtworkSubscription"))
            : nil
        if controlledStore != nil {
            purchases = nil
            access = .free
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
    var usesControlledStore: Bool { controlledStore != nil }

    func purchaseFromControlledStore() -> Bool {
        guard let controlledStore else { return false }
        return record(controlledStore.purchase(), at: Date(), managementURL: nil)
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

    @discardableResult
    func restorePurchases() async throws -> Bool {
        #if DEBUG
        if let controlledStore {
            return record(controlledStore.restore(), at: Date(), managementURL: nil)
        }
        #endif
        guard let purchases else { return false }
        let customer = try await purchases.restorePurchases()
        return receive(customer)
    }

    func currentOffering() async throws -> Offering? {
        guard let purchases else { return nil }
        let offering = try await purchases.offerings().current
        guard let offering, offering.hasPaywall, offering.annual != nil, offering.monthly != nil else {
            return nil
        }
        return offering
    }

    @discardableResult
    func receive(_ customer: CustomerInfo) -> Bool {
        let receivedAccess: ArtworkAccess = customer.entitlements[Self.entitlementID]?.isActive == true
            ? .subscribed : .free
        return record(receivedAccess, at: customer.requestDate, managementURL: customer.managementURL)
    }

    private func record(_ receivedAccess: ArtworkAccess, at date: Date, managementURL: URL?) -> Bool {
        if lastUpdate.map({ date >= $0 }) ?? true {
            lastUpdate = date
            access = receivedAccess
            self.managementURL = managementURL
        }
        return receivedAccess == .subscribed && access == .subscribed
    }
}

#if DEBUG
private struct ControlledArtworkStore {
    let hasRestorableSubscription: Bool

    func purchase() -> ArtworkAccess {
        .subscribed
    }

    func restore() -> ArtworkAccess {
        hasRestorableSubscription ? .subscribed : .free
    }
}
#endif
