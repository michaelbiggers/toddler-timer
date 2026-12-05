import XCTest

final class ReadyLaunchTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testFirstLaunchShowsDefaultReadySetup() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestPreferencesSuite", "ReadyLaunch-\(UUID().uuidString)"]
        app.launch()

        XCTAssertTrue(app.staticTexts["Ready"].exists)
        XCTAssertTrue(app.staticTexts["Hours"].exists)
        XCTAssertTrue(app.staticTexts["Minutes"].exists)
        XCTAssertTrue(app.staticTexts["Seconds"].exists)
        XCTAssertEqual(app.pickerWheels.element(boundBy: 0).value as? String, "0")
        XCTAssertEqual(app.pickerWheels.element(boundBy: 1).value as? String, "2")
        XCTAssertEqual(app.pickerWheels.element(boundBy: 2).value as? String, "0")
        XCTAssertTrue(app.images["Puppy"].exists)
        XCTAssertTrue(app.images["Orchard"].exists)
        app.buttons["Customize"].tap()
        app.buttons["Celebration"].tap()
        XCTAssertTrue(app.buttons["Bow"].isSelected)
    }
}
