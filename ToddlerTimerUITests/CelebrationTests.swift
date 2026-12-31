import XCTest

final class CelebrationTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testBehindPlacementSurvivesRelaunchAndKeepsFinishControlsUsable() {
        let app = makeApp()
        app.configureTestClock(steps: ["10", "1.2"])
        app.launch()
        app.openSettings()
        app.buttons["Finale Placement, In Front"].tap()
        app.buttons["Behind"].tap()
        app.buttons["Close"].tap()
        app.terminate()
        app.launch()
        app.openSettings()
        XCTAssertTrue(app.buttons["Finale Placement, Behind"].exists)
        app.buttons["Close"].tap()

        app.buttons["10 sec"].tap()
        app.buttons["Start"].tap()
        app.advanceTestClock("10")
        app.advanceTestClock("1.2")
        let effect = app.images["Bow finale"]
        XCTAssertTrue(effect.exists)
        attachScreen(named: "Falling bows behind the timer")
        app.buttons["Again"].tap()
        XCTAssertFalse(effect.exists)
        app.advanceTestClock("10")
        XCTAssertTrue(effect.exists)
        app.buttons["Done"].tap()
        XCTAssertFalse(effect.exists)
        XCTAssertTrue(app.setupHeading.exists)
    }

    @MainActor
    func testFreeFinalesCanBePreviewedAndTheSelectionSurvivesShuffleAndRelaunch() {
        let app = makeApp()
        app.launch()
        app.buttons["1 min"].tap()
        openFinale(in: app)

        let bow = app.buttons["Bow"]
        let star = app.buttons["Star"]
        let heart = app.buttons["Heart"]
        XCTAssertTrue(bow.isSelected)
        star.tap()
        XCTAssertTrue(app.images["Star preview"].exists)
        XCTAssertTrue(star.isSelected)
        heart.tap()
        XCTAssertTrue(app.images["Heart preview"].exists)
        XCTAssertTrue(heart.isSelected)

        app.buttons["Close"].tap()
        XCTAssertTrue(app.buttons["Change finale"].value as? String == "Heart")
        XCTAssertTrue(app.showsCharacter("Puppy"))
        XCTAssertTrue(app.images["Orchard"].exists)
        app.buttons["Shuffle"].tap()
        XCTAssertEqual(app.pickerWheels.element(boundBy: 0).value as? String, "1")
        app.terminate()
        app.launch()

        XCTAssertEqual(app.pickerWheels.element(boundBy: 0).value as? String, "1")
        XCTAssertTrue(app.buttons["Change finale"].value as? String == "Heart")
        openFinale(in: app)
        XCTAssertTrue(heart.isSelected)
        XCTAssertFalse(star.isSelected)
    }

    @MainActor
    func testFinaleNearEndOfGridCanBePreviewedAndUsedAfterRelaunch() {
        let app = makeApp()
        app.configureTestClock(steps: ["10"])
        app.launch()
        openFinale(in: app)
        XCTAssertTrue(app.buttons["Balloon"].isHittable)

        let grid = app.scrollViews.firstMatch
        let redEnvelope = app.buttons["Red Envelope"]
        for _ in 0..<8 where !redEnvelope.isHittable {
            grid.swipeUp()
        }
        XCTAssertTrue(redEnvelope.isHittable)
        redEnvelope.tap()
        XCTAssertTrue(redEnvelope.isSelected)

        let preview = app.images["Red Envelope preview"]
        XCTAssertTrue(preview.exists)
        XCTAssertTrue(app.windows.firstMatch.frame.contains(preview.frame))
        XCTAssertTrue(app.buttons["Close"].isHittable)
        app.buttons["Close"].tap()
        XCTAssertTrue(app.buttons["Change finale"].value as? String == "Red Envelope")

        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["Change finale"].value as? String == "Red Envelope")
        app.buttons["10 sec"].tap()
        app.buttons["Start"].tap()
        app.advanceTestClock("10")
        XCTAssertTrue(app.images["Red Envelope finale"].exists)
    }

    @MainActor
    func testFreeUserFinishesWithHeartAndCanClearItImmediately() {
        let app = makeApp()
        app.configureTestClock(steps: ["10", "1.2", "4"])
        app.launch()
        chooseHeart(in: app)
        app.buttons["10 sec"].tap()

        let effect = app.images["Heart finale"]
        let finished = app.staticTexts["Time’s up!"]
        app.buttons["Start"].tap()
        app.buttons["Stop"].tap()
        XCTAssertFalse(effect.exists)
        XCTAssertFalse(finished.exists)

        app.buttons["Start"].tap()
        app.advanceTestClock("10")
        XCTAssertTrue(finished.exists)
        XCTAssertTrue(effect.exists)
        app.advanceTestClock("1.2")
        XCTAssertTrue(effect.exists)
        XCTAssertTrue(app.showsCharacter("Puppy"))
        XCTAssertTrue(app.buttons["Again"].isHittable)
        XCTAssertTrue(app.buttons["Done"].isHittable)
        attachScreen(named: "Falling hearts")
        app.buttons["Again"].tap()
        XCTAssertFalse(effect.exists)

        app.advanceTestClock("10")
        app.advanceTestClock("4")
        XCTAssertFalse(effect.exists)
        XCTAssertTrue(finished.exists)
        app.buttons["Again"].tap()
        app.advanceTestClock("10")
        XCTAssertTrue(effect.exists)
        app.buttons["Done"].tap()
        XCTAssertFalse(effect.exists)
        XCTAssertTrue(app.setupHeading.exists)
    }

    @MainActor
    func testReducedMotionSurvivesShuffleAndRelaunchAndKeepsAStillFinale() {
        verifyStillFinale(placement: .inFront)
    }

    @MainActor
    func testReducedMotionKeepsAStillFinaleBehindTheTimer() {
        verifyStillFinale(placement: .behind)
    }

    private enum Placement {
        case inFront, behind
    }

    @MainActor
    private func verifyStillFinale(placement: Placement) {
        let app = makeApp()
        app.configureTestClock(steps: ["10", "5"])
        app.launch()
        app.openSettings()
        if placement == .behind {
            app.buttons["Finale Placement, In Front"].tap()
            app.buttons["Behind"].tap()
        }
        let motion = app.switches["Reduce Finale Motion"]
        XCTAssertEqual(motion.value as? String, "0")
        // The accessibility element spans the row, while the switch is at its trailing edge.
        motion.coordinate(withNormalizedOffset: CGVector(dx: 1, dy: 0.5))
            .withOffset(CGVector(dx: -26, dy: 0))
            .tap()
        XCTAssertEqual(motion.value as? String, "1")
        app.buttons["Close"].tap()

        chooseHeart(in: app)
        app.buttons["Shuffle"].tap()
        app.terminate()
        app.launch()
        app.openSettings()
        XCTAssertEqual(motion.value as? String, "1")
        app.buttons["Close"].tap()

        app.buttons["10 sec"].tap()
        app.buttons["Start"].tap()
        app.advanceTestClock("10")
        let effect = app.images["Heart finale"]
        XCTAssertTrue(effect.exists)
        app.advanceTestClock("5")
        XCTAssertTrue(effect.exists)
        XCTAssertTrue(app.staticTexts["Time’s up!"].exists)
        XCTAssertTrue(app.buttons["Again"].isHittable)
        XCTAssertTrue(app.buttons["Done"].isHittable)
        attachScreen(named: placement == .behind ? "Still hearts behind" : "Still hearts in front")
        app.buttons["Done"].tap()
        XCTAssertFalse(effect.exists)
    }

    @MainActor
    private func chooseHeart(in app: XCUIApplication) {
        openFinale(in: app)
        app.buttons["Heart"].tap()
        app.buttons["Close"].tap()
    }

    @MainActor
    private func attachScreen(named name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    @MainActor
    private func makeApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchEnvironment["UITestMathQuestions"] = "1"
        app.launchArguments = ["-UITestPreferencesSuite", "CelebrationTests.\(UUID())"]
        return app
    }

    @MainActor
    private func openFinale(in app: XCUIApplication) {
        app.buttons["Customize"].tap()
        app.buttons["Finale"].tap()
    }
}
