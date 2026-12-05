import XCTest

final class TimerControlsTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testPresetsCanBeFineTunedAndSavedAcrossLaunch() {
        let app = makeApp()
        app.launch()
        let hours = app.pickerWheels.element(boundBy: 0)
        let minutes = app.pickerWheels.element(boundBy: 1)
        let seconds = app.pickerWheels.element(boundBy: 2)

        minutes.adjust(toPickerWheelValue: "0")
        XCTAssertFalse(app.buttons["Start"].isEnabled)

        app.buttons["10 sec"].tap()
        XCTAssertEqual(minutes.value as? String, "0")
        XCTAssertEqual(seconds.value as? String, "10")
        app.buttons["1 min"].tap()
        XCTAssertEqual(minutes.value as? String, "1")
        XCTAssertEqual(seconds.value as? String, "0")
        app.buttons["5 min"].tap()
        XCTAssertEqual(minutes.value as? String, "5")
        app.buttons["2 min"].tap()
        XCTAssertEqual(minutes.value as? String, "2")
        seconds.adjust(toPickerWheelValue: "25")
        hours.adjust(toPickerWheelValue: "1")
        XCTAssertTrue(app.buttons["Start"].isEnabled)

        app.terminate()
        app.launch()
        XCTAssertEqual(hours.value as? String, "1")
        XCTAssertEqual(minutes.value as? String, "2")
        XCTAssertEqual(seconds.value as? String, "25")
    }

    @MainActor
    func testTimerAtTwoMinutesTwentyFiveSecondsCanPauseResumeStopFinishAndReplay() {
        let app = makeApp()
        app.launch()
        let ready = app.staticTexts["Ready"]
        let running = app.staticTexts["Running"]
        let paused = app.staticTexts["Paused"]
        let finished = app.staticTexts["Time’s up!"]
        let remaining = app.staticTexts["Remaining time"]
        app.pickerWheels.element(boundBy: 2).adjust(toPickerWheelValue: "25")

        app.buttons["Start"].tap()
        XCTAssertTrue(running.exists)
        XCTAssertEqual(remaining.value as? String, "2 minutes, 25 seconds")
        XCTAssertFalse(app.buttons["2 min"].exists)

        advance("50.5", in: app)
        XCTAssertEqual(remaining.value as? String, "1 minute, 35 seconds")
        app.buttons["Pause"].tap()
        XCTAssertTrue(paused.exists)
        advance("60", in: app)
        XCTAssertEqual(remaining.value as? String, "1 minute, 35 seconds")

        app.buttons["Resume"].tap()
        XCTAssertTrue(running.exists)
        XCTAssertEqual(remaining.value as? String, "1 minute, 35 seconds")
        advance("4.5", in: app)
        XCTAssertEqual(remaining.value as? String, "1 minute, 30 seconds")

        app.buttons["Stop"].tap()
        XCTAssertTrue(ready.exists)
        XCTAssertFalse(finished.exists)
        app.buttons["Start"].tap()
        app.buttons["Pause"].tap()
        app.buttons["Stop"].tap()
        XCTAssertTrue(ready.exists)
        XCTAssertFalse(finished.exists)
        XCTAssertEqual(app.pickerWheels.element(boundBy: 2).value as? String, "25")

        app.buttons["Start"].tap()
        advance("144.5", in: app)
        XCTAssertEqual(remaining.value as? String, "1 second")
        advance("0.5", in: app)
        XCTAssertTrue(finished.exists)
        XCTAssertEqual(remaining.value as? String, "0 seconds")
        advance("1", in: app)
        XCTAssertTrue(finished.exists)

        app.buttons["Again"].tap()
        XCTAssertTrue(running.exists)
        XCTAssertEqual(remaining.value as? String, "2 minutes, 25 seconds")
        advance("145", in: app)
        app.buttons["Done"].tap()
        XCTAssertTrue(ready.exists)
    }

    @MainActor
    private func makeApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = [
            "-UITestPreferencesSuite", "TimerControls-\(UUID().uuidString)", "-UITestClock"
        ]
        return app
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
}
