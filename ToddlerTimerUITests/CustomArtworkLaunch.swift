import XCTest

@MainActor
extension XCTestCase {
    func launchCustomArtwork(_ arguments: [String] = []) -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = [
            "-UITestPreferencesSuite", UUID().uuidString, "-UITestArtworkStore",
            "-checkWhenOpeningSettings", "NO", "-UITestPhotoPicker"
        ] + arguments
        app.launchEnvironment["UITestMathQuestions"] = "1"
        app.launch()
        app.buttons["Customize"].tap()
        return app
    }
}
