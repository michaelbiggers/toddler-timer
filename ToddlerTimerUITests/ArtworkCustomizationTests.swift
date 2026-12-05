import XCTest

final class ArtworkCustomizationTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testArtworkChoicesApplyIndependentlyAndSurviveRelaunch() {
        let app = isolatedApp()
        app.launch()
        app.buttons["5 min"].tap()

        app.buttons["Customize"].tap()
        let fox = app.buttons["Fox"]
        XCTAssertTrue(fox.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Puppy"].isSelected)
        fox.tap()
        XCTAssertTrue(fox.isSelected)

        app.buttons["Background"].tap()
        XCTAssertTrue(app.buttons["Orchard"].isSelected)
        let meadow = app.buttons["Meadow"]
        meadow.tap()
        XCTAssertTrue(meadow.isSelected)

        app.buttons["Image"].tap()
        XCTAssertTrue(fox.isSelected)
        app.buttons["Close"].tap()
        XCTAssertTrue(app.images["Fox"].exists)
        XCTAssertTrue(app.images["Meadow"].exists)
        XCTAssertEqual(app.pickerWheels.element(boundBy: 1).value as? String, "5")

        app.terminate()
        app.launch()
        XCTAssertTrue(app.images["Fox"].exists)
        XCTAssertTrue(app.images["Meadow"].exists)
        XCTAssertEqual(app.pickerWheels.element(boundBy: 1).value as? String, "5")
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
        XCTAssertEqual(app.pickerWheels.element(boundBy: 1).value as? String, "5")

        app.terminate()
        app.launch()
        XCTAssertTrue(app.images[image].exists)
        XCTAssertTrue(app.images[background].exists)
        XCTAssertEqual(app.pickerWheels.element(boundBy: 1).value as? String, "5")
    }

    @MainActor
    func testUnavailableArtworkFallsBackWithoutReplacingTheOtherChoice() {
        let app = isolatedApp()
        app.launchArguments += ["-selectedImage", "UnavailableImage", "-selectedBackground", "Meadow"]
        app.launch()

        XCTAssertTrue(app.images["Puppy"].exists)
        XCTAssertTrue(app.images["Meadow"].exists)
    }

    @MainActor
    func testLargestTextKeepsCustomizationTabsAndCloseReachable() {
        let app = isolatedApp()
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()

        app.buttons["Customize"].tap()
        XCTAssertFalse(app.segmentedControls.firstMatch.exists)
        XCTAssertTrue(app.buttons["Image"].isSelected)
        app.buttons["Background"].tap()
        app.scrollViews.firstMatch.swipeUp()

        XCTAssertTrue(app.navigationBars["Customize"].exists)
        XCTAssertTrue(app.buttons["Close"].isHittable)
        XCTAssertTrue(app.buttons["Image"].isHittable)
        XCTAssertTrue(app.buttons["Background"].isSelected)
        app.buttons["Meadow"].tap()
        XCTAssertTrue(app.buttons["Meadow"].isSelected)
        app.buttons["Close"].tap()
        XCTAssertTrue(app.images["Meadow"].exists)
    }

    @MainActor
    private func isolatedApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestPreferencesSuite", "ArtworkCustomizationTests.\(UUID())"]
        return app
    }
}
