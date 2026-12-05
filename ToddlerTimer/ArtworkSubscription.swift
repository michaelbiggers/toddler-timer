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
    private var lastUpdate: Date?
    private(set) var access: ArtworkAccess
    private(set) var managementURL: URL?

    init(bundle: Bundle = .main) {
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

    var isConfigured: Bool { purchases != nil }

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
        let isActive = customer.entitlements[Self.entitlementID]?.isActive == true
        if lastUpdate.map({ customer.requestDate >= $0 }) ?? true {
            lastUpdate = customer.requestDate
            access = isActive ? .subscribed : .free
            managementURL = customer.managementURL
        }
        return isActive && access == .subscribed
    }
}
