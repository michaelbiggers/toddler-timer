import XCTest

final class ArtworkCustomizationTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testFinaleShortcutAndReopeningCustomize() {
        let app = isolatedApp()
        app.launch()
        app.buttons["5 min"].tap()
        let finale = app.buttons["Change finale"]
        XCTAssertEqual(finale.value as? String, "Bow")
        finale.tap()
        XCTAssertTrue(app.buttons["Finale"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Finale"].isSelected)
        app.buttons["Heart"].tap()
        app.buttons["Close"].tap()
        XCTAssertEqual(finale.value as? String, "Heart")
        app.buttons["Change character"].tap()
        XCTAssertTrue(app.buttons["Character"].isSelected)
        app.buttons["Fox"].tap()
        app.buttons["Close"].tap()
        finale.tap()
        XCTAssertTrue(app.buttons["Heart"].isSelected)
        app.buttons["Close"].tap()
        app.buttons["Customize"].tap()
        XCTAssertTrue(app.buttons["Character"].isSelected)
        XCTAssertTrue(app.buttons["Fox"].isSelected)
        app.buttons["Close"].tap()
        XCTAssertEqual(app.pickerWheels.element(boundBy: 0).value as? String, "5")
        app.buttons["Start"].tap()
        XCTAssertFalse(finale.exists)
        XCTAssertFalse(app.buttons["Change character"].exists)
    }

    @MainActor
    func testPortraitOpensCharacter() {
        let app = isolatedApp()
        app.launch()
        let portrait = app.buttons["Change character"]
        XCTAssertTrue(portrait.waitForExistence(timeout: 5))
        XCTAssertEqual(portrait.value as? String, "Puppy")
        portrait.tap()
        XCTAssertTrue(app.buttons["Character"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Character"].isSelected)
        app.buttons["Fox"].tap()
        app.buttons["Close"].tap()
        XCTAssertEqual(portrait.value as? String, "Fox")
    }

    @MainActor
    func testArtworkChoicesApplyIndependentlyAndSurviveRelaunch() {
        let app = isolatedApp()
        app.launch()
        app.buttons["5 min"].tap()

        app.buttons["Customize"].tap()
        let fox = app.buttons["Fox"]
        XCTAssertTrue(fox.waitForExistence(timeout: 5))
        assertFourColumns(in: app, firstRow: ["Puppy", "Fox", "Bear, Locked", "Bunny, Locked"], next: "Kitten, Locked")
        XCTAssertTrue(app.buttons["Puppy"].isSelected)
        fox.tap()
        XCTAssertTrue(fox.isSelected)

        app.buttons["Background"].tap()
        assertFourColumns(in: app, firstRow: ["Orchard", "Meadow", "Sunset, Locked", "Beach, Locked"], next: "Snowy Woods, Locked")
        XCTAssertTrue(app.buttons["Orchard"].isSelected)
        let meadow = app.buttons["Meadow"]
        meadow.tap()
        XCTAssertTrue(meadow.isSelected)

        app.buttons["Character"].tap()
        XCTAssertTrue(fox.isSelected)
        app.buttons["Close"].tap()
        XCTAssertTrue(app.showsCharacter("Fox"))
        XCTAssertTrue(app.images["Meadow"].exists)
        XCTAssertEqual(app.pickerWheels.element(boundBy: 0).value as? String, "5")

        app.terminate()
        app.launch()
        XCTAssertTrue(app.showsCharacter("Fox"))
        XCTAssertTrue(app.images["Meadow"].exists)
        XCTAssertEqual(app.pickerWheels.element(boundBy: 0).value as? String, "5")
    }

    @MainActor
    func testShuffleChangesTheArtworkAndRestoresThePairOnRelaunch() throws {
        let app = isolatedApp()
        app.launch()
        app.buttons["5 min"].tap()

        app.buttons["Shuffle"].tap()

        let image = try XCTUnwrap(["Puppy", "Fox"].first { app.images[$0].exists })
        let background = try XCTUnwrap(["Orchard", "Meadow"].first { app.images[$0].exists })
        XCTAssertTrue(image == "Fox" || background == "Meadow")
        XCTAssertEqual(app.pickerWheels.element(boundBy: 0).value as? String, "5")

        app.terminate()
        app.launch()
        XCTAssertTrue(app.showsCharacter(image))
        XCTAssertTrue(app.images[background].exists)
        XCTAssertEqual(app.pickerWheels.element(boundBy: 0).value as? String, "5")
    }

    @MainActor
    func testUnavailableArtworkFallsBackWithoutReplacingTheOtherChoice() {
        let app = isolatedApp()
        app.launchArguments += ["-selectedImage", "UnavailableImage", "-selectedBackground", "Meadow"]
        app.launch()

        XCTAssertTrue(app.showsCharacter("Puppy"))
        XCTAssertTrue(app.images["Meadow"].exists)
    }

    @MainActor
    func testLargestTextKeepsCustomizationTabsAndCloseReachable() {
        let app = isolatedApp()
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()

        app.buttons["Customize"].tap()
        XCTAssertFalse(app.segmentedControls.firstMatch.exists)
        XCTAssertTrue(app.buttons["Character"].isSelected)
        app.buttons["Background"].tap()
        app.scrollViews.firstMatch.swipeUp()

        XCTAssertTrue(app.navigationBars["Customize"].exists)
        XCTAssertTrue(app.buttons["Close"].isHittable)
        XCTAssertTrue(app.buttons["Finale"].isHittable)
        XCTAssertTrue(app.buttons["Character"].isHittable)
        XCTAssertTrue(app.buttons["Background"].isSelected)
        app.buttons["Meadow"].tap()
        XCTAssertTrue(app.buttons["Meadow"].isSelected)
        app.buttons["Close"].tap()
        XCTAssertTrue(app.images["Meadow"].exists)
    }

    @MainActor
    private func assertFourColumns(in app: XCUIApplication, firstRow: [String], next: String) {
        let frames = firstRow.map { name in
            let tile = app.buttons[name]
            XCTAssertTrue(tile.exists)
            return tile.frame
        }
        for (left, right) in zip(frames, frames.dropFirst()) {
            XCTAssertEqual(left.minY, right.minY, accuracy: 1)
            XCTAssertLessThan(left.midX, right.midX)
        }
        let nextTile = app.buttons[next]
        XCTAssertTrue(nextTile.exists)
        XCTAssertEqual(frames[0].midX, nextTile.frame.midX, accuracy: 1)
        XCTAssertLessThan(frames[0].minY, nextTile.frame.minY)
    }

    @MainActor
    private func isolatedApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestPreferencesSuite", "ArtworkCustomizationTests.\(UUID())"]
        return app
    }
}

extension XCUIApplication {
    var setupHeading: XCUIElement {
        staticTexts["Set Timer"]
    }

    var portrait: XCUIElement {
        let shortcut = buttons["Change character"]
        return shortcut.exists ? shortcut : images["Puppy"]
    }

    func showsCharacter(_ name: String) -> Bool {
        let shortcut = buttons["Change character"]
        return shortcut.exists ? shortcut.value as? String == name : images[name].exists
    }
}
