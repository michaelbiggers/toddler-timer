import XCTest

@MainActor
final class SettingsGateTests: XCTestCase {
    func testDisablingEntryCheckPersistsAndRequiresApprovalToReenable() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-UITestPreferencesSuite", UUID().uuidString]
        app.launchEnvironment["UITestMathQuestions"] = "1"
        app.launch()
        app.openSettings()

        let toggle = app.switches["Check when opening Settings"]
        func changeToggle() {
            toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5)).tap()
        }
        XCTAssertEqual(toggle.value as? String, "1")
        changeToggle()
        XCTAssertEqual(toggle.value as? String, "0")
        app.buttons["Close"].tap()
        app.terminate()
        app.launch()
        app.buttons["Settings"].tap()
        XCTAssertTrue(app.buttons["Restore purchases"].waitForExistence(timeout: 5))
        XCTAssertEqual(toggle.value as? String, "0")

        changeToggle()
        app.buttons["Cancel"].tap()
        XCTAssertEqual(toggle.value as? String, "0")
        changeToggle()
        app.buttons["72"].tap()
        XCTAssertTrue(app.buttons["72"].waitForNonExistence(timeout: 5))
        XCTAssertEqual(toggle.value as? String, "1")
        app.buttons["Close"].tap()
        app.buttons["Settings"].tap()
        XCTAssertTrue(app.buttons["42"].waitForExistence(timeout: 5))
    }
}
