import SwiftUI

@main
struct ToddlerTimerApp: App {
    @State private var artworkStore = ArtworkStore()

    var body: some Scene {
        WindowGroup {
            TimerScreen()
                .defaultAppStorage(TimerPreferences.defaults)
                .environment(artworkStore)
        }
    }
}
