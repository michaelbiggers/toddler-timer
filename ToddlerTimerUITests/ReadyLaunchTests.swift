import XCTest

final class ReadyLaunchTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testFirstLaunchShowsDefaultReadySetup() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["Ready"].exists)
        XCTAssertTrue(app.staticTexts["2:00"].exists)
        XCTAssertTrue(app.images["Puppy"].exists)
        XCTAssertTrue(app.images["Orchard"].exists)
        XCTAssertTrue(app.staticTexts["Bow"].exists)
    }
}
