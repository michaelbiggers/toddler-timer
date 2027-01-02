import XCTest

final class ArtworkStoreTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testShuffleKeepsPortraitsAndBackgroundsAboveTheFreeLimitAfterClassicLoss() {
        let app = launchCustomArtwork(["-UITestOwnedCollections", "classic", "-UITestImagePlayground"])
        app.buttons["Close"].tap()
        app.toggleCustomShuffle()
        app.buttons["Customize"].tap()
        for section in ["Character", "Background"] {
            app.buttons[section].tap()
            app.saveCustomArtwork(source: "Choose Photo", answer: "42")
            app.saveCustomArtwork(source: "Generate Image", answer: "72")
        }
        app.buttons["Close"].tap()
        app.terminate()

        let flag = app.launchArguments.firstIndex(of: "-UITestOwnedCollections")!
        app.launchArguments[flag + 1] = "none"
        app.launch()
        app.buttons["Customize"].tap()
        XCTAssertTrue(app.buttons["Upgrade"].waitForExistence(timeout: 5))
        app.buttons["Close"].tap()
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Custom portrait 2"))
        XCTAssertTrue(app.images["Custom background 2"].exists)
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Custom portrait 2"))
        XCTAssertTrue(app.images["Custom background 1"].exists)

        app.buttons["Customize"].tap()
        delete("Custom portrait 2", in: app, answer: "42")
        app.buttons["Close"].tap()
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Custom portrait 1"))
        XCTAssertTrue(app.images["Custom background 2"].exists)

        app.buttons["Customize"].tap()
        delete("Custom portrait 1", in: app, answer: "72")
        app.buttons["Close"].tap()
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Fox"))
        XCTAssertTrue(app.images["Custom background 2"].exists)

        app.toggleCustomShuffle()
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Fox"))
        XCTAssertTrue(app.images["Meadow"].exists)
    }

    @MainActor
    func testDelayedSettingsRestoreCannotUndoANewerPurchase() {
        let app = isolatedApp()
        app.launchArguments += ["-UITestDelayRestore"]
        app.launch()
        app.openSettings()
        app.buttons["Restore purchases"].tap()
        app.buttons["Close"].tap()
        app.buttons["Customize"].tap()
        app.buttons["Bear, Locked"].tap()
        app.buttons["Buy Classic Collection"].tap()
        XCTAssertTrue(app.buttons["Bear"].isSelected)
        app.buttons["Close"].tap()
        app.buttons["Finish store refresh"].tap()
        XCTAssertTrue(app.showsCharacter("Bear"))
        app.openSettings()
        XCTAssertTrue(app.staticTexts["Classic Collection"].exists)
    }

    @MainActor
    func testEarlierLaunchRefreshCannotUndoPendingApproval() {
        let app = isolatedApp()
        app.launchArguments += ["-UITestPendingPurchase", "-UITestArtworkRefresh", "delayed"]
        app.launch()
        app.buttons["Customize"].tap()
        app.buttons["Bear, Locked"].tap()
        app.buttons["Buy Classic Collection"].tap()
        app.buttons["Close"].tap()
        app.buttons["Approve purchase"].tap()
        app.buttons["Finish store refresh"].tap()
        app.buttons["Customize"].tap()
        XCTAssertTrue(app.buttons["Bear"].exists)
        XCTAssertTrue(app.buttons["Puppy"].isSelected)
    }

    @MainActor
    func testPendingApprovalUnlocksWithoutChangingSetupOrRemovingOtherCollections() {
        let app = isolatedApp()
        let base = app.launchArguments + ["-UITestSecondCollection"]
        app.launchArguments = base + ["-UITestOwnedCollections", "winter", "-UITestPendingPurchase"]
        app.launch()
        app.buttons["Customize"].tap()
        app.buttons["Bunny"].tap()
        app.buttons["Bear, Locked"].tap()
        app.buttons["Buy Classic Collection"].tap()
        XCTAssertTrue(app.buttons["Bear, Locked"].exists)
        app.buttons["Close"].tap()
        for event in ["Stale approval", "Offline approval", "Approve purchase"] {
            app.buttons[event].tap()
            app.buttons["Customize"].tap()
            XCTAssertTrue(app.buttons["Bunny"].isSelected)
            XCTAssertTrue(app.buttons[event == "Approve purchase" ? "Bear" : "Bear, Locked"].exists)
            app.buttons["Close"].tap()
        }
        app.terminate()
        app.launchArguments = base + ["-UITestArtworkRefresh", "failure"]
        app.launch()
        app.openSettings()
        XCTAssertTrue(app.staticTexts["Classic Collection"].exists)
        XCTAssertTrue(app.staticTexts["Winter Collection"].exists)
    }

    @MainActor
    func testSettingsListsOnlyRecognizedPaidCollections() {
        let app = isolatedApp()
        let base = app.launchArguments + ["-UITestSecondCollection"]
        for owned in ["none", "winter", "classic,winter"] {
            app.launchArguments = base + ["-UITestOwnedCollections", owned]
            app.launch()
            app.openSettings()
            XCTAssertTrue(app.staticTexts["Collections"].exists)
            XCTAssertTrue(app.buttons["Restore purchases"].isEnabled)
            XCTAssertFalse(app.buttons["Manage subscription"].exists)
            XCTAssertFalse(app.staticTexts["Starter Collection"].exists)
            XCTAssertEqual(app.staticTexts["Classic Collection"].exists, owned.contains("classic"))
            XCTAssertEqual(app.staticTexts["Winter Collection"].exists, owned.contains("winter"))
            app.terminate()
        }
    }

    @MainActor
    func testSettingsRestoresAllCollectionsAndReportsEmptyPurchases() {
        let app = isolatedApp()
        let base = app.launchArguments + ["-UITestSecondCollection", "-UITestRestorableCollections"]
        for (owned, message) in [
            ("none", "No purchases found."),
            ("classic,winter", "Restored Classic Collection and Winter Collection.")
        ] {
            app.launchArguments = base + [owned]
            app.launch()
            app.openSettings()
            app.buttons["Restore purchases"].tap()
            XCTAssertTrue(app.alerts.staticTexts[message].waitForExistence(timeout: 3))
            app.alerts.buttons["OK"].tap()
            XCTAssertEqual(app.staticTexts["Classic Collection"].exists, owned != "none")
            XCTAssertEqual(app.staticTexts["Winter Collection"].exists, owned != "none")
            app.terminate()
        }
    }

    @MainActor
    func testRestoringDifferentCollectionPreservesSelection() {
        let app = isolatedApp()
        app.launchArguments += ["-UITestSecondCollection", "-UITestRestorableCollections", "winter"]
        app.launch()
        app.buttons["Customize"].tap()
        app.buttons["Fox"].tap()
        app.buttons["Bear, Locked"].tap()
        app.buttons["Restore purchases"].tap()
        XCTAssertTrue(app.alerts.staticTexts["Restored Winter Collection."].waitForExistence(timeout: 5))
        app.alerts.buttons["OK"].tap()
        XCTAssertTrue(app.buttons["Fox"].isSelected)
        XCTAssertTrue(app.buttons["Bear, Locked"].exists)
        XCTAssertTrue(app.buttons["Bunny"].exists)
    }

    @MainActor
    func testFailedRestorePreservesKnownAccessFromEitherEntryPoint() {
        let app = isolatedApp()
        app.launchArguments += ["-UITestSecondCollection", "-UITestOwnedCollections", "winter", "-UITestRestoreFailure"]
        app.launch()
        app.openSettings()
        XCTAssertTrue(app.staticTexts["Winter Collection"].exists)
        let error = app.alerts.staticTexts["Couldn’t restore purchases. Try again later."]
        app.buttons["Restore purchases"].tap()
        XCTAssertTrue(error.waitForExistence(timeout: 5))
        app.alerts.buttons["OK"].tap()
        XCTAssertTrue(app.staticTexts["Winter Collection"].exists)
        app.buttons["Close"].tap()
        app.buttons["Customize"].tap()
        app.buttons["Bunny"].tap()
        app.buttons["Bear, Locked"].tap()
        app.buttons["Restore purchases"].tap()
        XCTAssertTrue(error.waitForExistence(timeout: 5))
        app.alerts.buttons["OK"].tap()
        XCTAssertTrue(app.buttons["Bunny"].isSelected)
        XCTAssertTrue(app.buttons["Bear, Locked"].exists)
    }

    @MainActor
    func testIndependentCollections() {
        let app = isolatedApp()
        app.launchArguments += ["-UITestSecondCollection", "-UITestOwnedCollections", "winter"]
        app.launch()
        app.buttons["Customize"].tap()
        XCTAssertTrue(app.buttons["Bear, Locked"].exists)
        XCTAssertTrue(app.buttons["Bunny"].exists)
        app.buttons["Close"].tap()
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Bunny"))
        XCTAssertTrue(app.images["Snowy Woods"].exists)
    }

    @MainActor
    func testIndependentCollectionsShuffleAndSaveMixedArtwork() {
        let app = isolatedApp()
        app.launchArguments += ["-UITestSecondCollection"]
        let base = app.launchArguments
        for (owned, image, background) in [
            ("none", "Fox", "Meadow"),
            ("classic", "Trash Truck", "Beach"),
            ("classic,winter", "Trash Truck", "Snowy Woods")
        ] {
            app.launchArguments = base + ["-UITestOwnedCollections", owned]
            app.launch()
            app.buttons["Shuffle"].tap()
            XCTAssertTrue(app.showsCharacter(image), owned)
            XCTAssertTrue(app.images[background].exists, owned)
            app.terminate()
        }
        app.launch()
        XCTAssertTrue(app.showsCharacter("Trash Truck"))
        XCTAssertTrue(app.images["Snowy Woods"].exists)
        app.buttons["5 min"].tap()
        app.buttons["Customize"].tap()
        app.buttons["Bunny"].tap()
        app.buttons["Background"].tap()
        app.buttons["Sunset"].tap()
        app.buttons["Finale"].tap()
        app.buttons["Heart"].tap()
        app.buttons["Close"].tap()
        XCTAssertTrue(app.showsCharacter("Bunny"))
        XCTAssertTrue(app.images["Sunset"].exists)
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Trash Truck"))
        XCTAssertTrue(app.images["Snowy Woods"].exists)
        XCTAssertEqual(app.pickerWheels.element(boundBy: 0).value as? String, "5")
        XCTAssertEqual(app.buttons["Change finale"].value as? String, "Heart")
    }

    @MainActor
    func testBuyingWinterFirstLeavesClassicLockedUntilPurchased() {
        let app = isolatedApp()
        app.launchArguments += ["-UITestSecondCollection"]
        app.launch()
        app.buttons["Customize"].tap()
        app.buttons["Bunny, Locked"].tap()
        app.buttons["Buy Winter Collection"].tap()
        XCTAssertTrue(app.buttons["Bunny"].isSelected)
        XCTAssertTrue(app.buttons["Bear, Locked"].exists)
        app.buttons["Background"].tap()
        XCTAssertTrue(app.buttons["Orchard"].isSelected)
        app.buttons["Sunset, Locked"].tap()
        app.buttons["Buy Classic Collection"].tap()
        XCTAssertTrue(app.buttons["Sunset"].isSelected)
        app.buttons["Close"].tap()
        XCTAssertTrue(app.showsCharacter("Bunny"))
        XCTAssertTrue(app.images["Sunset"].exists)
    }

    @MainActor
    func testCancelledPurchasePreservesSetup() {
        let app = isolatedApp()
        app.launchArguments += ["-UITestCancelArtworkPurchase"]
        app.launch()
        app.buttons["Customize"].tap()
        app.buttons["Fox"].tap()
        app.buttons["Bear, Locked"].tap()
        app.buttons["Buy Classic Collection"].tap()
        XCTAssertTrue(app.buttons["Fox"].isSelected)
        XCTAssertTrue(app.buttons["Bear, Locked"].exists)
        app.buttons["Close"].tap()
        XCTAssertTrue(app.showsCharacter("Fox"))
        XCTAssertTrue(app.images["Orchard"].exists)
    }

    @MainActor
    func testUnavailableOfferOnlyAppearsOnLockedTapAndKeepsFreeTimerUsable() {
        let app = isolatedApp()
        app.launchArguments += ["-UITestUnavailableArtworkOffer"]
        app.launch()
        app.buttons["Customize"].tap()
        app.buttons["Fox"].tap()
        XCTAssertFalse(app.staticTexts["Collection unavailable"].exists)
        app.buttons["Bear, Locked"].tap()
        XCTAssertTrue(app.staticTexts["Collection unavailable"].waitForExistence(timeout: 3))
        app.buttons["Close offer"].tap()
        XCTAssertTrue(app.buttons["Fox"].isSelected)
        app.buttons["Close"].tap()
        app.buttons["Start"].tap()
        XCTAssertTrue(app.buttons["Pause"].exists)
        XCTAssertTrue(app.showsCharacter("Fox"))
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
        app.buttons["Buy Classic Collection"].tap()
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
    func testNewCharactersAreLockedAndPurchaseAppliesTheRequestedCharacter() {
        let app = isolatedApp()
        app.launch()
        app.buttons["Customize"].tap()

        let grid = app.scrollViews.firstMatch
        let newCharacters = [
            "Airplane", "Apple", "Cow", "Excavator", "Flashlight", "Goldfish",
            "Octopus", "Red Light", "Rocket Ship", "Strawberry", "Trash Truck"
        ]
        for name in newCharacters {
            let tile = app.buttons["\(name), Locked"]
            for _ in 0..<4 where !tile.isHittable {
                grid.swipeUp()
            }
            XCTAssertTrue(tile.isHittable, "\(name) should appear as a locked Character choice")
        }

        app.buttons["Trash Truck, Locked"].tap()
        app.buttons["Buy Classic Collection"].tap()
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
        app.launchArguments += ["-UITestRestorableCollections", "classic"]
        app.launch()
        XCTAssertTrue(app.showsCharacter("Puppy"))

        app.buttons["Customize"].tap()
        let bear = app.buttons["Bear, Locked"]
        XCTAssertTrue(bear.waitForExistence(timeout: 5))
        bear.tap()
        let restore = app.buttons["Restore purchases"]
        XCTAssertTrue(restore.waitForExistence(timeout: 5))
        restore.tap()
        XCTAssertTrue(app.alerts.staticTexts["Restored Classic Collection."].waitForExistence(timeout: 5))
        app.alerts.buttons["OK"].tap()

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
    func testLossDuringCountdownKeepsMixedArtworkUntilLeavingFinished() {
        let app = isolatedApp()
        let base = app.launchArguments + ["-UITestSecondCollection"]
        app.configureTestClock(steps: ["10"])
        for (remaining, finishAction, image, background) in [
            ("winter", "Again", "Puppy", "Snowy Woods"),
            ("classic", "Done", "Trash Truck", "Orchard")
        ] {
            app.launchArguments = base + ["-UITestOwnedCollections", "classic,winter"]
            app.launch()
            app.buttons["10 sec"].tap()
            app.buttons["Shuffle"].tap()
            XCTAssertTrue(app.showsCharacter("Trash Truck"))
            XCTAssertTrue(app.images["Snowy Woods"].exists)
            app.terminate()

            app.launchArguments = base + ["-UITestOwnedCollections", remaining, "-UITestArtworkRefresh", "delayed"]
            app.launch()
            app.buttons["Start"].tap()
            app.buttons["Finish store refresh"].tap()
            XCTAssertTrue(app.showsCharacter("Trash Truck"))
            XCTAssertTrue(app.images["Snowy Woods"].exists)
            app.advanceTestClock("10")
            XCTAssertTrue(app.buttons[finishAction].waitForExistence(timeout: 5))
            XCTAssertTrue(app.showsCharacter("Trash Truck"))
            XCTAssertTrue(app.images["Snowy Woods"].exists)

            app.buttons[finishAction].tap()
            XCTAssertTrue(app.setupHeading.exists)
            XCTAssertTrue(app.showsCharacter(image))
            XCTAssertTrue(app.images[background].exists)
            XCTAssertEqual(app.pickerWheels.element(boundBy: 1).value as? String, "10")
            app.buttons["Start"].tap()
            XCTAssertTrue(app.buttons["Pause"].exists)
            XCTAssertTrue(app.showsCharacter(image))
            XCTAssertTrue(app.images[background].exists)
            app.terminate()

            app.launchArguments = base + ["-UITestArtworkRefresh", "failure"]
            app.launch()
            XCTAssertTrue(app.showsCharacter(image))
            XCTAssertTrue(app.images[background].exists)
            app.openSettings()
            XCTAssertEqual(app.staticTexts["Classic Collection"].exists, remaining == "classic")
            XCTAssertEqual(app.staticTexts["Winter Collection"].exists, remaining == "winter")
            app.buttons["Close"].tap()
            app.buttons["Customize"].tap()
            XCTAssertEqual(app.buttons["Bear, Locked"].exists, remaining == "winter")
            XCTAssertEqual(app.buttons["Bunny, Locked"].exists, remaining == "classic")
            app.buttons["Close"].tap()
            app.buttons["Shuffle"].tap()
            XCTAssertTrue(app.showsCharacter(remaining == "classic" ? "Trash Truck" : "Bunny"))
            XCTAssertTrue(app.images[remaining == "classic" ? "Beach" : "Snowy Woods"].exists)
            app.terminate()
        }
    }

    @MainActor
    func testRestoredArtworkSurvivesLossWhilePausedThroughStopFinale() {
        let app = isolatedApp()
        app.launchArguments += ["-UITestRestorableCollections", "classic"]
        app.launch()
        app.openSettings()
        app.buttons["Restore purchases"].tap()
        XCTAssertTrue(app.alerts.staticTexts["Restored Classic Collection."].waitForExistence(timeout: 5))
        app.alerts.buttons["OK"].tap()
        for label in ["Play Finale on Stop", "Reduce Finale Motion"] {
            let toggle = app.switches[label]
            XCTAssertEqual(toggle.value as? String, "0", label)
            toggle.coordinate(withNormalizedOffset: CGVector(dx: 1, dy: 0.5))
                .withOffset(CGVector(dx: -26, dy: 0))
                .tap()
            XCTAssertEqual(toggle.value as? String, "1", label)
        }
        app.buttons["Close"].tap()
        app.buttons["10 sec"].tap()
        app.buttons["Change character"].tap()
        app.buttons["Bear"].tap()
        app.buttons["Background"].tap()
        app.buttons["Sunset"].tap()
        app.buttons["Finale"].tap()
        app.buttons["Heart"].tap()
        app.buttons["Close"].tap()
        app.terminate()

        app.configureTestClock(steps: ["10"])
        app.launchArguments += ["-UITestOwnedCollections", "none", "-UITestArtworkRefresh", "delayed"]
        app.launch()
        app.buttons["Start"].tap()
        app.buttons["Pause"].tap()
        app.buttons["Finish store refresh"].tap()
        XCTAssertTrue(app.showsCharacter("Bear"))
        XCTAssertTrue(app.images["Sunset"].exists)
        app.buttons["Stop"].tap()
        XCTAssertTrue(app.images["Heart finale"].exists)
        XCTAssertTrue(app.showsCharacter("Bear"))
        XCTAssertTrue(app.images["Sunset"].exists)
        app.buttons["Again"].tap()
        XCTAssertTrue(app.setupHeading.exists)
        XCTAssertTrue(app.showsCharacter("Puppy"))
        XCTAssertTrue(app.images["Orchard"].exists)
        XCTAssertEqual(app.buttons["Change finale"].value as? String, "Heart")
        XCTAssertEqual(app.pickerWheels.element(boundBy: 1).value as? String, "10")
    }

    @MainActor
    private func isolatedApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchEnvironment["UITestMathQuestions"] = "1"
        app.launchArguments = [
            "-UITestPreferencesSuite", "ArtworkStoreTests.\(UUID())",
            "-UITestArtworkStore"
        ]
        return app
    }
}
