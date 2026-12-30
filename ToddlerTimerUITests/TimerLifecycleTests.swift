import XCTest

final class TimerLifecycleTests: XCTestCase {
    @MainActor
    func testRunningDeadlineAndPausedTimeSurviveAppSwitching() {
        continueAfterFailure = false
        let app = isolatedApp()
        app.launch()
        app.buttons["1 min"].tap()
        app.buttons["Start"].tap()
        XCUIDevice.shared.press(.home)
        XCTAssertTrue(app.wait(for: .runningBackground, timeout: 5))
        Thread.sleep(forTimeInterval: 3)
        app.activate()
        let pause = app.buttons["Pause"]
        let resume = app.buttons["Resume"]
        XCTAssertTrue(pause.waitForExistence(timeout: 5))
        let runningTime = app.staticTexts["Remaining time"].value as? String
        XCTAssertTrue((1...57).contains { runningTime == "\($0) seconds" })
        pause.tap()
        XCTAssertTrue(resume.waitForExistence(timeout: 5))
        let pausedTime = app.staticTexts["Remaining time"].value as? String
        XCUIDevice.shared.press(.home)
        XCTAssertTrue(app.wait(for: .runningBackground, timeout: 5))
        app.activate()
        XCTAssertTrue(resume.waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["Remaining time"].value as? String, pausedTime)

        app.buttons["Stop"].tap()
        app.buttons["10 sec"].tap()
        app.buttons["Start"].tap()
        XCUIDevice.shared.press(.home)
        XCTAssertTrue(app.wait(for: .runningBackground, timeout: 5))
        Thread.sleep(forTimeInterval: 10)
        app.activate()
        XCTAssertTrue(app.buttons["Again"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Time’s up!"].exists)
    }

    @MainActor
    func testFreshLaunchRestoresSetupFromEverySessionPhase() {
        continueAfterFailure = false
        let app = isolatedApp()
        app.configureTestClock(steps: ["75", "120"])
        app.launch()
        app.buttons["Customize"].tap()
        app.buttons["Fox"].tap()
        app.buttons["Close"].tap()

        for phase in ["Running", "Paused", "Time’s up!"] {
            app.buttons["Start"].tap()
            if phase != "Running" {
                app.advanceTestClock(phase == "Paused" ? "75" : "120")
            }
            if phase == "Paused" {
                app.buttons["Pause"].tap()
                XCTAssertEqual(app.staticTexts["Remaining time"].value as? String, "45 seconds")
            }
            XCTAssertTrue(app.staticTexts[phase].exists)
            app.terminate()
            app.launch()
            XCTAssertTrue(app.staticTexts["Set Timer"].exists)
            XCTAssertTrue(app.showsCharacter("Fox"))
            XCTAssertEqual(app.pickerWheels.element(boundBy: 0).value as? String, "2")
        }
    }

    @MainActor
    private func isolatedApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestPreferencesSuite", "TimerLifecycleTests.\(UUID())"]
        return app
    }
}
