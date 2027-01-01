import XCTest

final class ReadyLaunchTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testPrivacyPolicyOpensFromSettings() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestPreferencesSuite", UUID().uuidString]
        app.launchEnvironment["UITestMathQuestions"] = "1"
        app.launch()
        app.openSettings()

        let policy = app.descendants(matching: .any).matching(identifier: "Privacy Policy").firstMatch
        if !policy.exists || !policy.isHittable {
            app.swipeUp()
        }
        XCTAssertTrue(policy.waitForExistence(timeout: 5))
        XCTAssertTrue(policy.isHittable)
        policy.tap()
        XCTAssertTrue(XCUIApplication(bundleIdentifier: "com.apple.mobilesafari")
            .wait(for: .runningForeground, timeout: 10))
    }

    @MainActor
    func testFirstLaunchShowsDefaultReadySetup() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestPreferencesSuite", "ReadyLaunch-\(UUID().uuidString)"]
        app.launch()

        let ready = app.setupHeading
        let settings = app.buttons["Settings"]
        let customize = app.buttons["Customize"]
        let shuffle = app.buttons["Shuffle"]

        XCTAssertTrue(ready.exists)
        XCTAssertTrue(settings.isHittable)
        XCTAssertLessThan(settings.frame.maxY, ready.frame.minY)
        XCTAssertGreaterThan(settings.frame.midX, ready.frame.midX)
        XCTAssertEqual(customize.frame.midY, shuffle.frame.midY, accuracy: 1)
        XCTAssertGreaterThan(app.buttons["Change finale"].frame.minY, app.buttons["Start"].frame.maxY)
        XCTAssertGreaterThan(app.staticTexts["Minutes"].frame.minY - app.buttons["10 sec"].frame.maxY, 10)
        XCTAssertFalse(app.staticTexts["Hours"].exists)
        XCTAssertTrue(app.staticTexts["Minutes"].exists)
        XCTAssertTrue(app.staticTexts["Seconds"].exists)
        XCTAssertEqual(app.pickerWheels.element(boundBy: 0).value as? String, "2")
        XCTAssertEqual(app.pickerWheels.element(boundBy: 1).value as? String, "0")
        XCTAssertTrue(app.showsCharacter("Puppy"))
        XCTAssertTrue(app.images["Orchard"].exists)
        app.buttons["Customize"].tap()
        app.buttons["Finale"].tap()
        XCTAssertTrue(app.buttons["Bow"].isSelected)
    }
}
