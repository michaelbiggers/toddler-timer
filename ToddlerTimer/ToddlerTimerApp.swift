import SwiftUI

@main
struct ToddlerTimerApp: App {
    var body: some Scene {
        WindowGroup {
            TimerScreen()
                .defaultAppStorage(TimerPreferences.defaults)
        }
    }
}
