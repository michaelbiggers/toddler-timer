import Foundation
import Observation
import RevenueCat

struct ArtworkAccess: Equatable {
    static let free = ArtworkAccess(owned: [])

    let owned: Set<ArtworkCollection>

    init(owned: Set<ArtworkCollection>) {
        self.owned = owned.subtracting([.starter])
    }

    var collectionNames: [String] {
        ArtworkCollection.allCases.filter(owned.contains).map(\.name)
    }

    func permits(_ artwork: Artwork) -> Bool {
        switch artwork.origin {
        case .custom: true
        case .bundled(let collection): collection == .starter || owned.contains(collection)
        }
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
    private var lastTransaction: Date?
    private var lastStreamResponse: ArtworkAccess?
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
            let client = Purchases.isConfigured ? Purchases.shared : Purchases.configure(withAPIKey: key)
            purchases = client
            let updates = client.customerInfoStream
            Task { [weak self] in
                for await customer in updates {
                    guard let self else { return }
                    if let result = self.verifiedAccess(customer) {
                        self.grant(result.access, at: result.date)
                    }
                }
            }
            Task { await refresh() }
        }
    }

    #if DEBUG
    private(set) var pendingRefresh: CheckedContinuation<Void, Never>?

    func finishControlledRefresh() {
        pendingRefresh?.resume()
        pendingRefresh = nil
    }

    private(set) var pendingCollection: ArtworkCollection?

    func simulateApproval(stale: Bool = false, offline: Bool = false) {
        guard let pendingCollection else { return }
        let verification: VerificationResult = offline ? .verifiedOnDevice : .verified
        if accepts(verification) {
            grant(ArtworkAccess(owned: [pendingCollection]), at: stale ? .distantPast : Date())
        }
        if !stale && !offline { self.pendingCollection = nil }
    }

    var hasControlledOffer: Bool {
        controlledStore != nil && !ProcessInfo.processInfo.arguments.contains("-UITestUnavailableArtworkOffer")
    }

    func purchaseFromControlledStore(_ collection: ArtworkCollection) -> Bool {
        guard let controlledStore, let purchased = controlledStore.purchase(collection, access: access) else {
            return false
        }
        if ProcessInfo.processInfo.arguments.contains("-UITestPendingPurchase") {
            pendingCollection = collection
            return false
        }
        completeTransaction(purchased, at: Date())
        return true
    }
    #endif

    private func refresh() async {
        // A purchase or restore made while this request is in flight takes precedence,
        // even if the launch response gets a later server timestamp.
        let previousTransaction = lastTransaction
        guard let result = await launchResult(),
              canApply(result.access, at: result.date, after: previousTransaction) else { return }
        record(result.access, at: result.date)
    }

    private func launchResult() async -> (access: ArtworkAccess, date: Date)? {
        #if DEBUG
        if let controlledStore {
            if ProcessInfo.processInfo.arguments.contains("delayed") {
                await withCheckedContinuation { pendingRefresh = $0 }
            }
            return try? controlledStore.refresh()
        }
        #endif
        guard let customer = try? await purchases?.customerInfo(fetchPolicy: .fetchCurrent) else { return nil }
        return verifiedAccess(customer)
    }

    func restorePurchases() async -> RestoreResult {
        let previousTransaction = lastTransaction
        #if DEBUG
        if let controlledStore {
            if ProcessInfo.processInfo.arguments.contains("-UITestDelayRestore") {
                await withCheckedContinuation { pendingRefresh = $0 }
            }
            guard let restored = try? controlledStore.restore() else { return .failed }
            let date = Date()
            guard canApply(restored, at: date, after: previousTransaction) else { return .failed }
            return completeTransaction(restored, at: date)
        }
        #endif
        guard let customer = try? await purchases?.restorePurchases(),
              let result = verifiedAccess(customer),
              canApply(result.access, at: result.date, after: previousTransaction) else { return .failed }
        return completeTransaction(result.access, at: result.date)
    }

    private func canApply(_ received: ArtworkAccess, at date: Date, after previousTransaction: Date?) -> Bool {
        // RevenueCat can publish the request's own response before returning it.
        previousTransaction == lastTransaction || (date == lastUpdate && received == lastStreamResponse)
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
    func receive(_ customer: CustomerInfo) -> RestoreResult {
        guard let result = verifiedAccess(customer) else { return .failed }
        return completeTransaction(result.access, at: result.date)
    }

    @discardableResult
    private func completeTransaction(_ received: ArtworkAccess, at date: Date) -> RestoreResult {
        guard record(received, at: date) else { return .failed }
        lastTransaction = date
        return .completed(access)
    }

    private func accepts(_ verification: VerificationResult) -> Bool {
        verification != .verifiedOnDevice && verification != .failed
    }

    private func verifiedAccess(_ customer: CustomerInfo) -> (access: ArtworkAccess, date: Date)? {
        // Offline StoreKit results may omit entitlements known to RevenueCat.
        guard accepts(customer.entitlements.verification) else { return nil }
        let owned = ArtworkCollection.allCases.filter { collection in
            guard let id = collection.storeIdentifier else { return false }
            return customer.entitlements[id]?.isActive == true
        }
        return (ArtworkAccess(owned: Set(owned)), customer.requestDate)
    }

    // The stream can replay cached ownership or deliver a pending approval after dismissal.
    // It can add access, but only an explicit result can remove a collection.
    private func grant(_ received: ArtworkAccess, at date: Date) {
        guard !received.owned.isSubset(of: access.owned) else { return }
        let combined = ArtworkAccess(owned: access.owned.union(received.owned))
        if record(combined, at: date, grantOnly: true) {
            lastTransaction = date
            lastStreamResponse = received
        }
    }

    @discardableResult
    private func record(_ receivedAccess: ArtworkAccess, at date: Date, grantOnly: Bool = false) -> Bool {
        // The stream can emit the same response before a fetch or restore returns.
        let reconcilesGrant = !grantOnly && date == lastUpdate && receivedAccess == lastStreamResponse
        if reconcilesGrant || (lastUpdate.map({ date > $0 }) ?? true) {
            lastStreamResponse = nil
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
