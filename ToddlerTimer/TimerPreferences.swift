import Foundation

@MainActor
enum TimerPreferences {
    static let defaults: UserDefaults = {
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        if let flag = arguments.firstIndex(of: "-UITestPreferencesSuite"),
           arguments.indices.contains(flag + 1),
           let suite = UserDefaults(suiteName: arguments[flag + 1]) {
            return suite
        }
        #endif
        return .standard
    }()
}
