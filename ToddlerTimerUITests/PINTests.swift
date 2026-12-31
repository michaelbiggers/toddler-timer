import XCTest

@MainActor
final class PINTests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() async throws {
        continueAfterFailure = false
        app.launchArguments = ["-UITestPreferencesSuite", UUID().uuidString]
        app.launchEnvironment["UITestMathQuestions"] = "1"
        app.configureTestClock(steps: ["29", "1"])
        app.launch()
        app.openSettings()
        app.buttons["Method, Math Question"].tap()
        app.buttons["PIN"].tap()
    }

    private func savePIN(confirm: String = "0123") {
        let pin = app.secureTextFields["New PIN"]
        pin.tap()
        pin.typeText("0123")
        let repeatPIN = app.secureTextFields["Confirm PIN"]
        repeatPIN.tap()
        repeatPIN.typeText(confirm)
        app.buttons["Save"].tap()
    }

    func testMismatchAndCancellationKeepMathQuestion() {
        savePIN(confirm: "0124")
        XCTAssertTrue(app.staticTexts["PINs don’t match"].waitForExistence(timeout: 3))
        app.buttons["Cancel"].tap()
        app.buttons["Close"].tap()
        app.buttons["Settings"].tap()
        XCTAssertTrue(app.buttons["72"].waitForExistence(timeout: 3))
    }

    private func openPINPrompt() {
        savePIN()
        XCTAssertTrue(app.buttons["Method, PIN"].waitForExistence(timeout: 4))
        app.buttons["Close"].tap()
        app.buttons["Settings"].tap()
    }

    private func enter(_ digits: String) {
        let pin = app.secureTextFields["PIN"]
        pin.tap()
        pin.typeText(digits)
        app.buttons["Continue"].tap()
    }

    func testLeadingZeroPINOpensSettingsAndAllowsSwitchToMath() {
        openPINPrompt()
        enter("0123")
        app.buttons["Method, PIN"].tap()
        app.buttons["Math Question"].tap()
        app.buttons["Close"].tap()
        app.buttons["Settings"].tap()
        XCTAssertTrue(app.buttons["72"].waitForExistence(timeout: 3))
    }
}
