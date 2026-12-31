import SwiftUI

@main
struct ToddlerTimerApp: App {
    @State private var subscription = ArtworkSubscription()

    var body: some Scene {
        WindowGroup {
            TimerScreen()
                .defaultAppStorage(TimerPreferences.defaults)
                .environment(subscription)
        }
    }
}
