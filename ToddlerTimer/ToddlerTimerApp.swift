import SwiftUI

@main
struct ToddlerTimerApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @State private var subscription = ArtworkSubscription()

    var body: some Scene {
        WindowGroup {
            TimerScreen()
                .defaultAppStorage(TimerPreferences.defaults)
                .environment(subscription)
                .task {
                    await subscription.watchStoreUpdates()
                }
                .task(id: scenePhase) {
                    if scenePhase == .active {
                        await subscription.refresh()
                    }
                }
                .task(id: scenePhase == .active ? subscription.expirationDate : nil) {
                    if scenePhase == .active { await subscription.watchExpiration() }
                }
        }
    }
}
