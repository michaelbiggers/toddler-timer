import XCTest

final class CelebrationTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testFreeCelebrationsCanBePreviewedAndTheSelectionSurvivesShuffleAndRelaunch() {
        let app = makeApp()
        app.launch()
        app.buttons["1 min"].tap()
        openCelebrations(in: app)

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
        XCTAssertTrue(app.images["Puppy"].exists)
        XCTAssertTrue(app.images["Orchard"].exists)
        app.buttons["Shuffle"].tap()
        XCTAssertEqual(app.pickerWheels.element(boundBy: 1).value as? String, "1")
        app.terminate()
        app.launch()

        XCTAssertEqual(app.pickerWheels.element(boundBy: 1).value as? String, "1")
        openCelebrations(in: app)
        XCTAssertTrue(heart.isSelected)
        XCTAssertFalse(star.isSelected)
    }

    @MainActor
    func testFreeUserFinishesWithHeartAndCanClearItImmediately() {
        let app = makeApp()
        app.launch()
        chooseHeart(in: app)
        app.buttons["10 sec"].tap()

        let effect = app.images["Heart celebration"]
        let finished = app.staticTexts["Time’s up!"]
        app.buttons["Start"].tap()
        app.buttons["Stop"].tap()
        XCTAssertFalse(effect.exists)
        XCTAssertFalse(finished.exists)

        app.buttons["Start"].tap()
        advance("10", in: app)
        XCTAssertTrue(finished.exists)
        XCTAssertTrue(effect.exists)
        advance("1.2", in: app)
        XCTAssertTrue(effect.exists)
        XCTAssertTrue(app.images["Puppy"].exists)
        XCTAssertTrue(app.buttons["Again"].isHittable)
        XCTAssertTrue(app.buttons["Done"].isHittable)
        attachScreen(named: "Falling hearts")
        app.buttons["Again"].tap()
        XCTAssertFalse(effect.exists)

        advance("10", in: app)
        advance("4", in: app)
        XCTAssertFalse(effect.exists)
        XCTAssertTrue(finished.exists)
        app.buttons["Again"].tap()
        advance("10", in: app)
        XCTAssertTrue(effect.exists)
        app.buttons["Done"].tap()
        XCTAssertFalse(effect.exists)
        XCTAssertTrue(app.staticTexts["Ready"].exists)
    }

    @MainActor
    func testReducedMotionSurvivesShuffleAndRelaunchAndKeepsAStillCelebration() {
        let app = makeApp()
        app.launch()
        app.buttons["Settings"].tap()
        let motion = app.switches["Reduce celebration motion"]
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
        app.buttons["Settings"].tap()
        XCTAssertEqual(motion.value as? String, "1")
        app.buttons["Close"].tap()

        app.buttons["10 sec"].tap()
        app.buttons["Start"].tap()
        advance("10", in: app)
        let effect = app.images["Heart celebration"]
        XCTAssertTrue(effect.exists)
        advance("5", in: app)
        XCTAssertTrue(effect.exists)
        XCTAssertTrue(app.staticTexts["Time’s up!"].exists)
        attachScreen(named: "Still hearts with reduced motion")
        app.buttons["Done"].tap()
        XCTAssertFalse(effect.exists)
    }

    @MainActor
    private func chooseHeart(in app: XCUIApplication) {
        openCelebrations(in: app)
        app.buttons["Heart"].tap()
        app.buttons["Close"].tap()
    }

    @MainActor
    private func advance(_ seconds: String, in app: XCUIApplication) {
        app.buttons["Test clock"].tap()
        let alert = app.alerts["Test clock"]
        let field = alert.textFields["Seconds to advance"]
        field.tap()
        field.typeText(seconds)
        alert.buttons["Advance"].tap()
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
        app.launchArguments = ["-UITestPreferencesSuite", "CelebrationTests.\(UUID())", "-UITestClock"]
        return app
    }

    @MainActor
    private func openCelebrations(in app: XCUIApplication) {
        app.buttons["Customize"].tap()
        app.buttons["Celebration"].tap()
    }
}
