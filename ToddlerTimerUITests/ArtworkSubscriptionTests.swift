import XCTest

final class ArtworkSubscriptionTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testDismissingTheOfferPreservesTheSelectedPicture() {
        let app = isolatedApp()
        app.launch()
        app.buttons["Customize"].tap()
        app.buttons["Fox"].tap()

        let bear = app.buttons["Bear, Locked"]
        XCTAssertTrue(bear.waitForExistence(timeout: 5))
        bear.tap()
        XCTAssertTrue(app.navigationBars["Subscriber artwork"].waitForExistence(timeout: 5))
        app.buttons["Close offer"].tap()
        XCTAssertTrue(app.buttons["Fox"].isSelected)
        XCTAssertFalse(bear.isSelected)
        app.buttons["Close"].tap()
        XCTAssertTrue(app.images["Fox"].exists)
    }

    @MainActor
    private func isolatedApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = [
            "-UITestPreferencesSuite", "ArtworkSubscriptionTests.\(UUID())",
            "-UITestArtworkSubscription"
        ]
        return app
    }
}
