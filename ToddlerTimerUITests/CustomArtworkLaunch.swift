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

@MainActor
extension XCUIElement {
    // The caregiver check dismisses before the editor or offer slides into place.
    func tapWhenReady(file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(waitForExistence(timeout: 5), file: file, line: line)
        XCTAssertTrue(wait(for: \.isHittable, toEqual: true, timeout: 5), file: file, line: line)
        tap()
    }
}

@MainActor
extension XCUIApplication {
    func toggleCustomShuffle() {
        buttons["Settings"].tap()
        let toggle = switches["Include custom images in Shuffle"]
        toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5)).tap()
        buttons["Close"].tap()
    }
}
