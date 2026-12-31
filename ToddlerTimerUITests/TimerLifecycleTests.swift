import XCTest

final class TimerLifecycleTests: XCTestCase {
    @MainActor
    func testStopFinale() {
        continueAfterFailure = false
        let app = isolatedApp()
        app.configureTestClock(steps: ["5", "10"])
        app.launch()
        app.buttons["10 sec"].tap()
        for paused in [false, true] {
            app.buttons["Start"].tap()
            if paused { app.buttons["Pause"].tap() }
            app.buttons["Stop"].tap()
            XCTAssertTrue(app.setupHeading.exists)
            XCTAssertFalse(app.images["Bow finale"].exists)
        }
        app.openSettings()
        let toggle = app.switches["Play Finale on Stop"]
        XCTAssertTrue(toggle.waitForExistence(timeout: 3))
        XCTAssertEqual(toggle.value as? String, "0")
        XCTAssertTrue(app.staticTexts["Show the finale when you stop early."].exists)
        toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5)).tap()
        app.buttons["Close"].tap()
        app.terminate()
        app.launch()
        app.buttons["10 sec"].tap()
        app.buttons["Start"].tap()
        app.advanceTestClock("5")
        app.buttons["Stop"].tap()
        XCTAssertTrue(app.staticTexts["Time’s up!"].exists)
        XCTAssertEqual(app.staticTexts["Remaining time"].value as? String, "0 seconds")
        XCTAssertTrue(app.images["Bow finale"].exists)
        app.buttons["Again"].tap()
        XCTAssertEqual(app.staticTexts["Remaining time"].value as? String, "10 seconds")
        app.buttons["Pause"].tap()
        app.buttons["Stop"].tap()
        XCTAssertTrue(app.staticTexts["Time’s up!"].exists)
        app.buttons["Done"].tap()
        XCTAssertTrue(app.setupHeading.exists)
        XCTAssertFalse(app.images["Bow finale"].exists)

        app.buttons["Start"].tap()
        app.advanceTestClock("10")
        XCTAssertTrue(app.images["Bow finale"].exists)
        app.buttons["Again"].tap()
        app.buttons["Skip ahead 10 seconds"].tap()
        XCTAssertTrue(app.images["Bow finale"].exists)
    }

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

        for phase in ["Pause", "Resume", "Again"] {
            app.buttons["Start"].tap()
            if phase != "Pause" {
                app.advanceTestClock(phase == "Resume" ? "75" : "120")
            }
            if phase == "Resume" {
                app.buttons["Pause"].tap()
                XCTAssertEqual(app.staticTexts["Remaining time"].value as? String, "45 seconds")
            }
            XCTAssertTrue(app.buttons[phase].exists)
            app.terminate()
            app.launch()
            XCTAssertTrue(app.setupHeading.exists)
            XCTAssertTrue(app.showsCharacter("Fox"))
            XCTAssertEqual(app.pickerWheels.element(boundBy: 0).value as? String, "2")
        }
    }

    @MainActor
    private func isolatedApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchEnvironment["UITestMathQuestions"] = "1"
        app.launchArguments = ["-UITestPreferencesSuite", "TimerLifecycleTests.\(UUID())"]
        return app
    }
}
