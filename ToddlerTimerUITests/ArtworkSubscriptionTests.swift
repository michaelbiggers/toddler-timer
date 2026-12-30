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
        let closeOffer = app.buttons["Close offer"]
        XCTAssertTrue(closeOffer.waitForExistence(timeout: 5))
        XCTAssertFalse(app.navigationBars["Subscriber artwork"].exists)
        closeOffer.tap()
        XCTAssertTrue(app.buttons["Fox"].isSelected)
        XCTAssertFalse(bear.isSelected)
        app.buttons["Close"].tap()
        XCTAssertTrue(app.showsCharacter("Fox"))
    }

    @MainActor
    func testPurchasingAppliesTheRequestedBackgroundAndUnlocksShuffle() {
        let app = isolatedApp()
        app.launch()

        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Fox"))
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
        XCTAssertTrue(app.showsCharacter("Fox"))

        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Trash Truck"))
        XCTAssertTrue(app.images["Snowy Woods"].exists)
    }

    @MainActor
    func testNewPortraitsAreLockedAndPurchaseAppliesTheRequestedPortrait() {
        let app = isolatedApp()
        app.launch()
        app.buttons["Customize"].tap()

        let grid = app.scrollViews.firstMatch
        let newPortraits = [
            "Airplane", "Apple", "Cow", "Excavator", "Flashlight", "Goldfish",
            "Octopus", "Red Light", "Rocket Ship", "Strawberry", "Trash Truck"
        ]
        for name in newPortraits {
            let tile = app.buttons["\(name), Locked"]
            for _ in 0..<4 where !tile.isHittable {
                grid.swipeUp()
            }
            XCTAssertTrue(tile.isHittable, "\(name) should appear as a locked Image choice")
        }

        app.buttons["Trash Truck, Locked"].tap()
        app.buttons["Subscribe"].tap()
        let truck = app.buttons["Trash Truck"]
        XCTAssertTrue(truck.waitForExistence(timeout: 5))
        XCTAssertTrue(truck.isSelected)
        XCTAssertTrue(app.buttons["Strawberry"].exists)
        app.buttons["Close"].tap()
        XCTAssertTrue(app.showsCharacter("Trash Truck"))
        XCTAssertTrue(app.images["Orchard"].exists)
    }

    @MainActor
    func testRestoringOnAFreshSetupSelectsBearAndUnlocksBothCategories() {
        let app = isolatedApp()
        app.launchArguments += ["-UITestRestorableArtworkSubscription"]
        app.launch()
        XCTAssertTrue(app.showsCharacter("Puppy"))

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
        XCTAssertTrue(app.buttons["Kitten"].exists)

        app.buttons["Background"].tap()
        XCTAssertTrue(app.buttons["Sunset"].exists)
        XCTAssertTrue(app.buttons["Beach"].exists)
        app.scrollViews.firstMatch.swipeUp()
        XCTAssertTrue(app.buttons["Snowy Woods"].exists)
        XCTAssertTrue(app.buttons["Orchard"].isSelected)

        app.buttons["Close"].tap()
        XCTAssertTrue(app.showsCharacter("Bear"))
        XCTAssertTrue(app.images["Orchard"].exists)
    }

    @MainActor
    func testSettingsRestoreAndExpiryPreserveTheSessionUntilLeavingFinished() {
        let app = isolatedApp()
        app.launchArguments += [
            "-UITestRestorableArtworkSubscription", "-UITestArtworkExpiry"
        ]
        app.configureTestClock(steps: ["10"])
        app.launch()

        app.buttons["Settings"].tap()
        XCTAssertTrue(app.buttons["Manage subscription"].isEnabled)
        app.switches["Reduce celebration motion"].tap()
        app.buttons["Close"].tap()
        app.buttons["10 sec"].tap()
        app.buttons["Customize"].tap()
        app.buttons["Finale"].tap()
        app.buttons["Heart"].tap()
        app.buttons["Close"].tap()

        for finishAction in ["Again", "Done"] {
            restoreInSettings(in: app)

            app.buttons["Customize"].tap()
            app.buttons["Bear"].tap()
            app.buttons["Background"].tap()
            app.buttons["Sunset"].tap()
            app.buttons["Close"].tap()
            app.buttons["Start"].tap()
            app.buttons["Pause"].tap()
            app.buttons["Expire artwork access"].tap()
            XCTAssertTrue(app.showsCharacter("Bear"))
            XCTAssertTrue(app.images["Sunset"].exists)
            app.buttons["Resume"].tap()
            app.advanceTestClock("10")
            XCTAssertTrue(app.buttons[finishAction].waitForExistence(timeout: 5))
            XCTAssertTrue(app.showsCharacter("Bear"))
            XCTAssertTrue(app.images["Sunset"].exists)
            XCTAssertTrue(app.images["Heart finale"].exists)

            app.buttons[finishAction].tap()
            XCTAssertTrue(app.staticTexts["Set Timer"].exists)
            XCTAssertTrue(app.showsCharacter("Puppy"))
            XCTAssertTrue(app.images["Orchard"].exists)
            XCTAssertEqual(app.pickerWheels.element(boundBy: 2).value as? String, "10")
            if finishAction == "Done" {
                app.buttons["Start"].tap()
                XCTAssertTrue(app.showsCharacter("Puppy"))
                XCTAssertTrue(app.images["Orchard"].exists)
                XCTAssertEqual(app.staticTexts["Remaining time"].value as? String, "10 seconds")
                app.buttons["Stop"].tap()
            }
        }
        app.terminate()
        app.launch()
        restoreInSettings(in: app)
        XCTAssertTrue(app.showsCharacter("Puppy"))
        XCTAssertTrue(app.images["Orchard"].exists)
        app.buttons["Expire artwork access"].tap()
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Fox"))
        XCTAssertTrue(app.images["Meadow"].exists)
    }

    @MainActor
    private func restoreInSettings(in app: XCUIApplication) {
        app.buttons["Settings"].tap()
        app.buttons["Restore purchases"].tap()
        let restored = app.alerts["Subscription"]
        XCTAssertTrue(restored.staticTexts["Subscriber artwork restored."].waitForExistence(timeout: 5))
        restored.buttons["OK"].tap()
        app.buttons["Close"].tap()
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
