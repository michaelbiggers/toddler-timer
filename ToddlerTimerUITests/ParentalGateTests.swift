import XCTest

@MainActor
final class ParentalGateTests: XCTestCase {
    private func launch(_ arguments: [String] = []) -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-UITestPreferencesSuite", UUID().uuidString] + arguments
        app.launchEnvironment["UITestMathQuestions"] = "1"
        app.launch()
        app.buttons["Settings"].tap()
        return app
    }

    func testPINPromptContrast() throws {
        let device = XCUIDevice.shared
        let original = device.appearance
        defer { device.appearance = original }
        device.appearance = .dark
        let app = launch(["-gateMethod", "pin"])
        XCTAssertTrue(app.secureTextFields["PIN"].waitForExistence(timeout: 5))
        try app.performAccessibilityAudit(for: .contrast)
    }

    func testWrongAnswerAsksAgainAndCancelReturnsToReady() {
        let app = launch(["-showHours", "YES"])
        app.buttons["36"].tap()
        XCTAssertTrue(app.staticTexts["What is 8 times 9?"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["Close"].exists)
        app.buttons["Cancel"].tap()
        XCTAssertTrue(app.staticTexts["Hours"].waitForExistence(timeout: 5))
        app.buttons["Settings"].tap()
        app.buttons["48"].tap()
        XCTAssertTrue(app.buttons["72"].wait(for: \.isEnabled, toEqual: true, timeout: 5))
        app.buttons["72"].tap()
        XCTAssertTrue(app.buttons["Close"].waitForExistence(timeout: 5))
    }

    func testQuestionAndControlsAreAccessibleAtLargeText() throws {
        let app = launch(["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"])
        XCTAssertTrue(app.staticTexts["What is 6 times 7?"].waitForExistence(timeout: 3))
        for label in ["36", "42", "48", "Cancel"] {
            XCTAssertTrue(app.buttons[label].isHittable)
        }
        try app.performAccessibilityAudit(for: [.sufficientElementDescription, .hitRegion])
    }

    func testDefaultQuestionOpensSettingsForOneVisit() {
        let app = launch()
        XCTAssertTrue(app.staticTexts["What is 6 times 7?"].waitForExistence(timeout: 3))
        for answer in ["36", "42", "48"] {
            XCTAssertTrue(app.buttons[answer].isHittable)
        }
        app.buttons["42"].tap()
        XCTAssertTrue(app.buttons["Restore purchases"].waitForExistence(timeout: 5))
        app.buttons["Close"].tap()
        app.buttons["Settings"].tap()
        XCTAssertTrue(app.staticTexts["What is 8 times 9?"].waitForExistence(timeout: 3))
    }
}

extension XCUIApplication {
    @MainActor
    func openSettings() {
        buttons["Settings"].tap()
        XCTAssertTrue(buttons["Cancel"].waitForExistence(timeout: 5))
        buttons[buttons["42"].exists ? "42" : "72"].tap()
        XCTAssertTrue(buttons["Close"].waitForExistence(timeout: 5))
    }
}
