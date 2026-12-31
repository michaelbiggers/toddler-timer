import XCTest

@MainActor
final class DeviceUnlockTests: XCTestCase {
    private let app = XCUIApplication()

    private func launch(_ outcome: String) {
        continueAfterFailure = false
        if app.launchArguments.isEmpty {
            app.launchArguments = ["-UITestPreferencesSuite", UUID().uuidString]
        }
        app.launchEnvironment["UITestMathQuestions"] = "1"
        app.launchEnvironment["UITestDeviceUnlock"] = outcome
        app.launch()
    }

    private func select(_ method: String) {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Method, ")).firstMatch.tap()
        app.buttons[method].tap()
    }

    func testDeviceUnlockPersistsAndCanBeReplacedWithMath() {
        launch("success")
        app.openSettings()
        select("Device Unlock")
        app.buttons["Close"].tap()
        launch("success")
        app.buttons["Settings"].tap()
        XCTAssertTrue(app.buttons["Close"].waitForExistence(timeout: 5))
        select("Math Question")
        app.buttons["Close"].tap()
        app.openSettings()
    }

    func testDirectVisitRequiresMathBeforeChangingMethod() {
        launch("success")
        app.openSettings()
        app.switches["Check when opening Settings"]
            .coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5)).tap()
        app.buttons["Close"].tap()
        app.buttons["Settings"].tap()
        select("Device Unlock")
        app.buttons["Cancel"].tap()
        XCTAssertTrue(app.buttons["Method, Math Question"].exists)
        select("Device Unlock")
        app.buttons["42"].tap()
        XCTAssertTrue(app.buttons["Method, Device Unlock"].waitForExistence(timeout: 5))
    }

    func testRecoveryApprovesOnlyThePendingEditOnDirectEntry() {
        launch("success")
        app.openSettings()
        let toggle = app.switches["Check when opening Settings"]
        let control = toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5))
        control.tap()
        select("Device Unlock")
        XCTAssertTrue(app.buttons["Method, Device Unlock"].waitForExistence(timeout: 5))

        launch("lostAvailability")
        app.buttons["Settings"].tap()
        control.tap()
        app.buttons["Reset to Math Question"].tap()
        app.buttons["42"].tap()
        XCTAssertTrue(app.buttons["Method, Math Question"].waitForExistence(timeout: 5))
        XCTAssertEqual(toggle.value as? String, "1")

        control.tap()
        XCTAssertTrue(app.buttons["Cancel"].waitForExistence(timeout: 3))
        app.buttons["Cancel"].tap()
        XCTAssertEqual(toggle.value as? String, "1")
    }

    func testFailedAndUnavailableSetupKeepMath() {
        for outcome in ["failed", "unavailable"] {
            launch(outcome)
            app.openSettings()
            select("Device Unlock")
            XCTAssertTrue(app.alerts["Couldn’t enable Device Unlock"].waitForExistence(timeout: 3))
            app.buttons["OK"].tap()
            XCTAssertTrue(app.buttons["Method, Math Question"].exists)
            app.buttons["Close"].tap()
            app.openSettings()
        }
    }

    func testOnlyUnavailableUnlockOffersRecoveryAndOnlyCorrectMathResumesSettings() {
        launch("success")
        app.openSettings()
        select("Device Unlock")
        XCTAssertTrue(app.buttons["Method, Device Unlock"].waitForExistence(timeout: 5))

        launch("failed")
        app.buttons["Settings"].tap()
        XCTAssertTrue(app.buttons["Start"].wait(for: \.isHittable, toEqual: true, timeout: 5))
        XCTAssertFalse(app.buttons["Close"].exists)

        launch("unavailable")
        app.buttons["Settings"].tap()
        app.buttons["Reset to Math Question"].tap()
        app.buttons["Cancel"].tap()
        XCTAssertFalse(app.buttons["Close"].exists)

        app.buttons["Settings"].tap()
        app.buttons["Reset to Math Question"].tap()
        app.buttons["72"].tap()
        XCTAssertTrue(app.buttons["Close"].waitForExistence(timeout: 5))
        launch("unavailable")
        app.openSettings()
    }
}
