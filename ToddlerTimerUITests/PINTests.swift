import XCTest

@MainActor
final class PINTests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() async throws {
        continueAfterFailure = false
        app.launchArguments = ["-UITestPreferencesSuite", UUID().uuidString]
        app.launchEnvironment["UITestMathQuestions"] = "1"
        app.launchEnvironment["UITestDeviceUnlock"] = "failed"
        app.configureTestClock(steps: ["29", "1"])
        app.launch()
        app.openSettings()
        app.buttons["Method, Math Question"].tap()
        app.buttons["PIN"].tap()
    }

    private func input(_ digits: String, into field: XCUIElement) {
        field.tap()
        if digits.allSatisfy(\.isASCII) {
            field.typeText(digits)
        } else {
            // XCUIElement.typeText skips digits unavailable on the simulator keyboard.
            UIPasteboard.general.setItems([["public.utf8-plain-text": digits]], options: [.localOnly: true])
            field.press(forDuration: 1)
            app.menuItems["Paste"].tap()
            let allow = app.alerts.buttons["Allow Paste"]
            if allow.waitForExistence(timeout: 1) { allow.tap() }
        }
    }

    private func savePIN(_ digits: String = "0123", confirm: String = "0123") {
        let pin = app.secureTextFields["New PIN"]
        input(digits, into: pin)
        let repeatPIN = app.secureTextFields["Confirm PIN"]
        input(confirm, into: repeatPIN)
        XCTAssertTrue(app.buttons["Save"].isEnabled)
        app.buttons["Save"].tap()
    }

    func testLocalizedSetupAcceptsEquivalentConfirmationAndASCIIEntry() {
        savePIN("٠١٢٣", confirm: "۰۱۲۳")
        XCTAssertTrue(app.buttons["Method, PIN"].waitForExistence(timeout: 4))
        app.buttons["Close"].tap()
        app.buttons["Settings"].tap()
        enter("0123")
        XCTAssertTrue(app.buttons["Close"].waitForExistence(timeout: 4))
    }

    func testExistingPINAcceptsMixedDecimalScriptsWithLeadingZero() {
        openPINPrompt()
        enter("０1٢۳")
        XCTAssertTrue(app.buttons["Close"].waitForExistence(timeout: 4))
    }

    func testNumericSymbolsAreNotDecimalPINDigits() {
        openPINPrompt()
        let field = app.secureTextFields["PIN"]
        input("٠١²٣", into: field)
        XCTAssertNotEqual(field.value as? String, field.placeholderValue)
        XCTAssertFalse(app.buttons["Continue"].isEnabled)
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
        input(digits, into: pin)
        XCTAssertTrue(app.buttons["Continue"].isEnabled)
        app.buttons["Continue"].tap()
    }

    func testLeadingZeroPINOpensSettingsAndAllowsSwitchToMath() {
        openPINPrompt()
        enter("0123")
        XCTAssertTrue(app.secureTextFields["PIN"].waitForNonExistence(timeout: 5))
        let method = app.buttons["Method, PIN"]
        XCTAssertTrue(method.wait(for: \.isHittable, toEqual: true, timeout: 5))
        method.tap()
        app.buttons["Math Question"].tap()
        app.buttons["Close"].tap()
        app.buttons["Settings"].tap()
        XCTAssertTrue(app.buttons["72"].waitForExistence(timeout: 3))
    }

    private func failFiveTimes() {
        for _ in 1...4 {
            enter("1111")
            XCTAssertTrue(app.staticTexts["Incorrect PIN"].waitForExistence(timeout: 2))
        }
        app.buttons["Cancel"].tap()
        app.buttons["Settings"].tap()
        enter("1111")
        XCTAssertTrue(app.staticTexts["Too many attempts. Try again in 30 seconds."].waitForExistence(timeout: 2))
    }

    func testCooldownSurvivesClosingPromptAndExpiresAfterThirtySeconds() {
        openPINPrompt()
        failFiveTimes()
        app.buttons["Cancel"].tap()
        app.advanceTestClock("29")
        app.buttons["Settings"].tap()
        XCTAssertTrue(app.staticTexts["Too many attempts. Try again in 1 second."].waitForExistence(timeout: 2))
        XCTAssertFalse(app.secureTextFields["PIN"].exists)
        app.buttons["Cancel"].tap()
        app.advanceTestClock("1")
        app.buttons["Settings"].tap()
        enter("0123")
        XCTAssertTrue(app.buttons["Close"].waitForExistence(timeout: 4))
    }

    func testCancelResetThenRelaunchClearsCooldownAndPreservesPIN() {
        openPINPrompt()
        app.buttons["Reset to Math Question"].tap()
        XCTAssertTrue(app.buttons["72"].waitForExistence(timeout: 3))
        app.buttons["Cancel"].tap()
        app.buttons["Settings"].tap()
        failFiveTimes()
        app.terminate()
        app.launch()
        app.buttons["Settings"].tap()
        enter("0123")
        XCTAssertTrue(app.buttons["Method, PIN"].waitForExistence(timeout: 4))
    }

    func testFailedDeviceUnlockSetupKeepsWorkingPIN() {
        savePIN()
        app.buttons["Method, PIN"].tap()
        app.buttons["Device Unlock"].tap()
        app.alerts["Couldn’t enable Device Unlock"].buttons["OK"].tap()
        app.buttons["Close"].tap()
        app.buttons["Settings"].tap()
        enter("0123")
        XCTAssertTrue(app.buttons["Method, PIN"].waitForExistence(timeout: 4))
    }

    func testResetDuringCooldownOpensSettingsAndPersistsMath() {
        openPINPrompt()
        failFiveTimes()
        app.buttons["Reset to Math Question"].tap()
        XCTAssertTrue(app.staticTexts["Resetting changes the method to Math Question for every protected action on this device."].waitForExistence(timeout: 3))
        app.buttons["72"].tap()
        XCTAssertTrue(app.buttons["Method, Math Question"].waitForExistence(timeout: 4))
        app.buttons["Close"].tap()
        app.terminate()
        app.launch()
        app.openSettings()
    }
}
