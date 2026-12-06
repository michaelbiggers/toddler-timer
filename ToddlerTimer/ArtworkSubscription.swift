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
    private static let entitlementID = "two_more_minutes_unlimited"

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

    var canSimulateExpiry: Bool {
        controlledStore != nil && access == .subscribed
            && ProcessInfo.processInfo.arguments.contains("-UITestArtworkExpiry")
    }

    func simulateExpiry() {
        guard canSimulateExpiry else { return }
        record(.free, at: Date())
    }

    func purchaseFromControlledStore() -> Bool {
        guard let controlledStore else { return false }
        return record(controlledStore.purchase(), at: Date())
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
        let entitlement = customer.entitlements[Self.entitlementID]
        let receivedAccess: ArtworkAccess = entitlement?.isActive == true ? .subscribed : .free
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
            self.expirationDate = receivedAccess == .subscribed ? expirationDate : nil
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
