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
    func testPurchasingAppliesTheRequestedBackgroundAndUnlocksShuffle() {
        let app = isolatedApp()
        app.launch()

        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.images["Fox"].exists)
        XCTAssertTrue(app.images["Meadow"].exists)

        app.buttons["Customize"].tap()
        app.buttons["Background"].tap()
        app.buttons["Sunset, Locked"].tap()
        app.buttons["Subscribe"].tap()
        let sunset = app.buttons["Sunset"]
        XCTAssertTrue(sunset.waitForExistence(timeout: 5))
        XCTAssertTrue(sunset.isSelected)
        app.buttons["Close"].tap()
        XCTAssertTrue(app.images["Sunset"].exists)
        XCTAssertTrue(app.images["Fox"].exists)

        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.images["Kitten"].exists)
        XCTAssertTrue(app.images["Snowy Woods"].exists)
    }

    @MainActor
    func testRestoringOnAFreshSetupSelectsBearAndUnlocksBothCategories() {
        let app = isolatedApp()
        app.launchArguments += ["-UITestRestorableArtworkSubscription"]
        app.launch()
        XCTAssertTrue(app.images["Puppy"].exists)

        app.buttons["Customize"].tap()
        let bear = app.buttons["Bear, Locked"]
        XCTAssertTrue(bear.waitForExistence(timeout: 5))
        bear.tap()
        let restore = app.buttons["Restore purchases"]
        XCTAssertTrue(restore.waitForExistence(timeout: 5))
        restore.tap()

        let unlockedBear = app.buttons["Bear"]
        XCTAssertTrue(unlockedBear.waitForExistence(timeout: 5))
        XCTAssertTrue(unlockedBear.isSelected)
        XCTAssertTrue(app.buttons["Bunny"].exists)
        app.scrollViews.firstMatch.swipeUp()
        XCTAssertTrue(app.buttons["Kitten"].exists)

        app.buttons["Background"].tap()
        XCTAssertTrue(app.buttons["Sunset"].exists)
        XCTAssertTrue(app.buttons["Beach"].exists)
        app.scrollViews.firstMatch.swipeUp()
        XCTAssertTrue(app.buttons["Snowy Woods"].exists)
        XCTAssertTrue(app.buttons["Orchard"].isSelected)

        app.buttons["Close"].tap()
        XCTAssertTrue(app.images["Bear"].exists)
        XCTAssertTrue(app.images["Orchard"].exists)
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
