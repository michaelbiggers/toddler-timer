import XCTest

final class TimerControlsTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLegacyDurationStartsWithOnlyVisibleUnits() {
        let app = makeApp()
        let launchArguments = app.launchArguments
        app.launchArguments += ["-showHours", "YES"]
        app.launch()
        app.pickerWheels.element(boundBy: 0).adjust(toPickerWheelValue: "1")
        app.terminate()
        app.launchArguments = launchArguments
        app.configureTestClock(steps: ["1"])
        app.launch()
        XCTAssertFalse(app.staticTexts["Hours"].exists)
        app.buttons["Start"].tap()
        XCTAssertEqual(app.staticTexts["Remaining time"].value as? String, "2 minutes")
    }

    @MainActor
    func testDisablingHoursPreservesMinutesAndSecondsAcrossLaunch() {
        let app = makeApp()
        app.configureTestClock(steps: ["1"])
        app.launch()
        let hours = app.pickerWheels.element(boundBy: 0)
        let minutes = app.pickerWheels.element(boundBy: 1)
        let seconds = app.pickerWheels.element(boundBy: 2)

        func toggleHours() {
            app.openSettings()
            app.switches["Show Hours"].coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5)).tap()
            app.buttons["Close"].tap()
        }

        toggleHours()
        hours.adjust(toPickerWheelValue: "1")
        minutes.adjust(toPickerWheelValue: "15")
        seconds.adjust(toPickerWheelValue: "30")
        toggleHours()
        app.terminate()
        app.launch()
        XCTAssertFalse(app.staticTexts["Hours"].exists)
        let visibleMinutes = app.pickerWheels.element(boundBy: 0)
        let visibleSeconds = app.pickerWheels.element(boundBy: 1)
        XCTAssertEqual(visibleMinutes.value as? String, "15")
        XCTAssertEqual(visibleSeconds.value as? String, "30")
        app.buttons["Start"].tap()
        XCTAssertEqual(app.staticTexts["Remaining time"].value as? String, "15 minutes, 30 seconds")
        app.buttons["Stop"].tap()

        toggleHours()
        XCTAssertEqual(hours.value as? String, "0")
        app.buttons["1 min"].tap()
        minutes.adjust(toPickerWheelValue: "0")
        hours.adjust(toPickerWheelValue: "1")
        toggleHours()
        XCTAssertEqual(visibleMinutes.value as? String, "0")
        XCTAssertEqual(visibleSeconds.value as? String, "0")
        XCTAssertFalse(app.buttons["Start"].isEnabled)
        toggleHours()
        XCTAssertEqual(hours.value as? String, "0")
    }

    @MainActor
    func testEditingPresetPreservesConfiguredDurationAndAllowsFineTuning() {
        let app = makeApp()
        app.launch()
        app.buttons["5 min"].tap()
        app.openSettings()
        app.buttons["Edit Presets"].tap()
        let fourth = app.buttons["Preset 4"]
        XCTAssertEqual(fourth.value as? String, "5 minutes")
        fourth.tap()
        let minutes = app.pickerWheels.element(boundBy: 0)
        let seconds = app.pickerWheels.element(boundBy: 1)
        XCTAssertEqual(minutes.value as? String, "5")
        XCTAssertEqual(seconds.value as? String, "0")
        minutes.adjust(toPickerWheelValue: "0")
        XCTAssertTrue(app.buttons["Save"].wait(for: \.isEnabled, toEqual: false, timeout: 3))
        app.buttons["Cancel"].tap()
        fourth.tap()
        XCTAssertEqual(minutes.value as? String, "5")
        minutes.adjust(toPickerWheelValue: "1")
        seconds.adjust(toPickerWheelValue: "30")
        app.buttons["Save"].tap()
        XCTAssertEqual(fourth.value as? String, "1 minute, 30 seconds")
        app.navigationBars.buttons.firstMatch.tap()
        app.buttons["Close"].tap()
        XCTAssertEqual(minutes.value as? String, "5")
        XCTAssertEqual(seconds.value as? String, "0")

        let preset = app.buttons["1:30"]
        XCTAssertEqual(preset.label, "1 minute, 30 seconds")
        preset.tap()
        XCTAssertEqual(minutes.value as? String, "1")
        XCTAssertEqual(seconds.value as? String, "30")
        seconds.adjust(toPickerWheelValue: "31")
        app.terminate()
        app.launch()
        XCTAssertTrue(preset.exists)
        XCTAssertEqual(minutes.value as? String, "1")
        XCTAssertEqual(seconds.value as? String, "31")
    }

    @MainActor
    func testCustomPresetsKeepOrderAcrossHoursAndHiding() {
        let app = makeApp()
        app.launch()
        app.openSettings()
        let toggle = CGVector(dx: 0.95, dy: 0.5)
        let edit = app.buttons["Edit Presets"]
        let visibility = app.switches["Show Presets"]
        app.switches["Show Hours"].coordinate(withNormalizedOffset: toggle).tap()
        edit.tap()

        func replace(_ position: Int, minutes: String, seconds: String) {
            app.buttons["Preset \(position)"].tap()
            XCTAssertEqual(app.pickerWheels.count, 2)
            app.pickerWheels.element(boundBy: 0).adjust(toPickerWheelValue: minutes)
            app.pickerWheels.element(boundBy: 1).adjust(toPickerWheelValue: seconds)
            app.buttons["Save"].tap()
        }

        replace(1, minutes: "59", seconds: "59")
        replace(2, minutes: "0", seconds: "1")
        replace(3, minutes: "0", seconds: "1")
        replace(4, minutes: "1", seconds: "5")
        app.navigationBars.buttons.firstMatch.tap()
        app.switches["Show Hours"].coordinate(withNormalizedOffset: toggle).tap()
        visibility.coordinate(withNormalizedOffset: toggle).tap()
        XCTAssertFalse(edit.exists)
        app.terminate()
        app.launch()
        XCTAssertFalse(app.buttons["59:59"].exists)
        app.openSettings()
        XCTAssertFalse(edit.exists)
        visibility.coordinate(withNormalizedOffset: toggle).tap()
        edit.tap()
        XCTAssertEqual(app.buttons["Preset 1"].value as? String, "59 minutes, 59 seconds")
        XCTAssertEqual(app.buttons["Preset 2"].value as? String, "1 second")
        XCTAssertEqual(app.buttons["Preset 3"].value as? String, "1 second")
        XCTAssertEqual(app.buttons["Preset 4"].value as? String, "1 minute, 5 seconds")
        app.navigationBars.buttons.firstMatch.tap()
        app.buttons["Close"].tap()
        XCTAssertEqual(app.buttons["59:59"].label, "59 minutes, 59 seconds")
        XCTAssertEqual(app.buttons.matching(identifier: "1 sec").count, 2)
        XCTAssertEqual(app.buttons["1:05"].label, "1 minute, 5 seconds")
    }

    @MainActor
    private func defaultPresetButtons(in app: XCUIApplication) -> [XCUIElement] {
        ["10 sec", "1 min", "2 min", "5 min"].map { app.buttons[$0] }
    }

    @MainActor
    private func assertDefaultPresetOrder(in app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line) {
        let positions = defaultPresetButtons(in: app).map { $0.frame.minX }
        for (left, right) in zip(positions, positions.dropFirst()) {
            XCTAssertLessThan(left, right, file: file, line: line)
        }
    }

    @MainActor
    func testResetRestoresOnlyPresetTimesAfterConfirmation() {
        let app = makeApp()
        app.launch()
        app.pickerWheels.element(boundBy: 0).adjust(toPickerWheelValue: "7")
        app.openSettings()
        app.buttons["Edit Presets"].tap()
        let reset = app.buttons["Reset to Defaults"]
        let rows = (1...4).map { app.buttons["Preset \($0)"] }
        let defaults = ["10 seconds", "1 minute", "2 minutes", "5 minutes"]
        XCTAssertTrue(reset.exists)
        XCTAssertFalse(reset.isEnabled)

        // Swap two defaults so only their positions differ.
        rows[1].tap()
        app.pickerWheels.element(boundBy: 0).adjust(toPickerWheelValue: "2")
        app.buttons["Save"].tap()
        XCTAssertTrue(reset.isEnabled)
        rows[2].tap()
        app.pickerWheels.element(boundBy: 0).adjust(toPickerWheelValue: "1")
        app.buttons["Save"].tap()
        XCTAssertTrue(reset.isEnabled)
        reset.tap()
        app.alerts.buttons["Cancel"].tap()
        XCTAssertEqual(rows.map { $0.value as? String }, ["10 seconds", "2 minutes", "1 minute", "5 minutes"])

        reset.tap()
        app.alerts.buttons["Reset"].tap()
        XCTAssertEqual(rows.map { $0.value as? String }, defaults)
        XCTAssertFalse(reset.isEnabled)
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertEqual(app.switches["Show Presets"].value as? String, "1")
        app.buttons["Close"].tap()

        func assertSetup() {
            assertDefaultPresetOrder(in: app)
            XCTAssertEqual(app.pickerWheels.element(boundBy: 0).value as? String, "7")
            XCTAssertEqual(app.pickerWheels.element(boundBy: 1).value as? String, "0")
        }

        assertSetup()
        app.terminate()
        app.launch()
        assertSetup()
        app.openSettings()
        app.buttons["Edit Presets"].tap()
        XCTAssertEqual(rows.map { $0.value as? String }, defaults)
        XCTAssertFalse(reset.isEnabled)
    }

    @MainActor
    func testAccessibilityTextUsesTwoRowsOfPresetButtons() {
        let app = makeApp()
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()
        let first = app.buttons["10 sec"].frame
        let second = app.buttons["1 min"].frame
        let third = app.buttons["2 min"].frame
        let fourth = app.buttons["5 min"].frame
        XCTAssertEqual(first.midY, second.midY, accuracy: 1)
        XCTAssertEqual(third.midY, fourth.midY, accuracy: 1)
        XCTAssertLessThan(first.maxY, third.minY)
        XCTAssertEqual(first.minX, third.minX, accuracy: 1)
        XCTAssertEqual(second.minX, fourth.minX, accuracy: 1)
    }

    @MainActor
    func testLargeTextFallsBackToTwoColumnsOnNarrowPhones() throws {
        let app = makeApp()
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryXXXL"]
        app.launch()
        try XCTSkipIf(app.frame.width > 390, "Wider screens can fit four columns.")
        XCTAssertLessThan(app.buttons["10 sec"].frame.maxY, app.buttons["2 min"].frame.minY)
    }

    @MainActor
    func testPresetVisibilityAcrossLaunchPreservesHoursAndDuration() {
        let app = makeApp()
        app.launch()
        let presets = defaultPresetButtons(in: app)
        let showPresets = app.switches["Show Presets"]
        let switchPosition = CGVector(dx: 0.95, dy: 0.5)

        func assertConfiguredTimer() {
            XCTAssertTrue(app.staticTexts["Hours"].exists)
            XCTAssertEqual(app.pickerWheels.element(boundBy: 1).value as? String, "5")
            XCTAssertEqual(app.pickerWheels.element(boundBy: 2).value as? String, "0")
        }

        assertDefaultPresetOrder(in: app)
        app.buttons["5 min"].tap()
        app.openSettings()
        XCTAssertEqual(showPresets.value as? String, "1")
        XCTAssertTrue(app.staticTexts["Show quick-set times above the timer."].exists)
        app.switches["Show Hours"].coordinate(withNormalizedOffset: switchPosition).tap()
        app.buttons["Close"].tap()

        // Existing timer preferences with no saved preset choice.
        app.terminate()
        app.launch()
        assertConfiguredTimer()
        assertDefaultPresetOrder(in: app)
        app.openSettings()
        XCTAssertEqual(showPresets.value as? String, "1")
        showPresets.coordinate(withNormalizedOffset: switchPosition).tap()
        app.buttons["Close"].tap()
        assertConfiguredTimer()
        XCTAssertTrue(presets.allSatisfy { !$0.exists })

        app.terminate()
        app.launch()
        assertConfiguredTimer()
        XCTAssertTrue(presets.allSatisfy { !$0.exists })
        app.openSettings()
        XCTAssertEqual(showPresets.value as? String, "0")
        showPresets.coordinate(withNormalizedOffset: switchPosition).tap()
        app.buttons["Close"].tap()
        assertDefaultPresetOrder(in: app)
        assertConfiguredTimer()
    }

    @MainActor
    func testPresetsCanBeFineTunedAndSavedAcrossLaunch() {
        let app = makeApp()
        app.launch()
        app.openSettings()
        let showHours = app.switches["Show Hours"]
        XCTAssertEqual(showHours.value as? String, "0")
        XCTAssertTrue(app.staticTexts["Set timers for 1 hour or more."].exists)
        showHours.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5)).tap()
        app.buttons["Close"].tap()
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
        app.configureTestClock(steps: ["50.5", "60", "4.5", "144.5", "0.5", "1", "145"])
        app.launch()
        let ready = app.setupHeading
        let running = app.buttons["Pause"]
        let paused = app.buttons["Resume"]
        let finished = app.staticTexts["Time’s up!"]
        let remaining = app.staticTexts["Remaining time"]
        app.pickerWheels.element(boundBy: 1).adjust(toPickerWheelValue: "25")

        app.buttons["Start"].tap()
        XCTAssertFalse(app.staticTexts["Running"].exists)
        XCTAssertTrue(running.exists)
        XCTAssertGreaterThanOrEqual(running.frame.width, 44)
        XCTAssertGreaterThanOrEqual(running.frame.height, 44)
        XCTAssertEqual(remaining.value as? String, "2 minutes, 25 seconds")
        XCTAssertEqual(remaining.descendants(matching: .staticText).count, 0)
        XCTAssertFalse(app.buttons["2 min"].exists)

        app.advanceTestClock("50.5")
        XCTAssertEqual(remaining.value as? String, "1 minute, 35 seconds")
        let clockFrame = remaining.frame
        let portraitFrame = app.images["Puppy"].frame
        running.tap()
        XCTAssertFalse(app.staticTexts["Paused"].exists)
        XCTAssertTrue(paused.exists)
        for button in [paused, app.buttons["Stop"]] {
            XCTAssertGreaterThanOrEqual(button.frame.width, 44)
            XCTAssertGreaterThanOrEqual(button.frame.height, 44)
        }
        assertSkipsFlankClock(app)
        XCTAssertEqual(remaining.frame, clockFrame)
        XCTAssertEqual(app.images["Puppy"].frame, portraitFrame)
        app.advanceTestClock("60")
        XCTAssertEqual(remaining.value as? String, "1 minute, 35 seconds")

        app.buttons["Resume"].tap()
        XCTAssertFalse(app.staticTexts["Running"].exists)
        XCTAssertTrue(running.exists)
        XCTAssertEqual(remaining.value as? String, "1 minute, 35 seconds")
        app.advanceTestClock("4.5")
        XCTAssertEqual(remaining.value as? String, "1 minute, 30 seconds")

        app.buttons["Stop"].tap()
        XCTAssertTrue(ready.exists)
        XCTAssertFalse(finished.exists)
        app.buttons["Start"].tap()
        app.buttons["Pause"].tap()
        app.buttons["Stop"].tap()
        XCTAssertTrue(ready.exists)
        XCTAssertFalse(finished.exists)
        XCTAssertEqual(app.pickerWheels.element(boundBy: 1).value as? String, "25")

        app.buttons["Start"].tap()
        app.advanceTestClock("144.5")
        XCTAssertEqual(remaining.value as? String, "1 second")
        app.advanceTestClock("0.5")
        XCTAssertTrue(finished.exists)
        for button in [app.buttons["Again"], app.buttons["Done"]] {
            XCTAssertGreaterThanOrEqual(button.frame.width, 44)
            XCTAssertGreaterThanOrEqual(button.frame.height, 44)
        }
        XCTAssertEqual(remaining.value as? String, "0 seconds")
        app.advanceTestClock("1")
        XCTAssertTrue(finished.exists)

        app.buttons["Again"].tap()
        XCTAssertFalse(app.staticTexts["Running"].exists)
        XCTAssertTrue(running.exists)
        XCTAssertEqual(remaining.value as? String, "2 minutes, 25 seconds")
        app.advanceTestClock("145")
        app.buttons["Done"].tap()
        XCTAssertTrue(ready.exists)
    }

    @MainActor
    func testRunningSkipsAdjustTheCountdownAndRestoreAtMostTheConfiguredDuration() {
        let app = makeApp()
        app.configureTestClock(steps: ["5", "1"])
        app.launch()
        let skipBack = app.buttons["Skip back 10 seconds"]
        let skipAhead = app.buttons["Skip ahead 10 seconds"]
        let remaining = app.staticTexts["Remaining time"]
        XCTAssertFalse(skipBack.exists)
        XCTAssertFalse(skipAhead.exists)

        app.buttons["Start"].tap()
        XCTAssertTrue(skipBack.exists)
        XCTAssertFalse(skipBack.isEnabled)
        XCTAssertTrue(skipAhead.isHittable)
        for button in [skipBack, skipAhead] {
            XCTAssertGreaterThanOrEqual(button.frame.width, 44)
            XCTAssertGreaterThanOrEqual(button.frame.height, 44)
        }
        XCTAssertLessThan(skipBack.frame.midX, skipAhead.frame.midX)
        assertSkipsFlankClock(app)

        app.advanceTestClock("5")
        XCTAssertTrue(skipBack.isEnabled)
        assertSkipsFlankClock(app)
        skipBack.tap()
        XCTAssertEqual(remaining.value as? String, "2 minutes")
        XCTAssertFalse(skipBack.isEnabled)

        app.advanceTestClock("1")
        XCTAssertEqual(remaining.value as? String, "1 minute, 59 seconds")
        XCTAssertTrue(skipBack.isEnabled)
        skipAhead.tap()
        XCTAssertEqual(remaining.value as? String, "1 minute, 49 seconds")
        XCTAssertTrue(app.buttons["Pause"].exists)
        app.advanceTestClock("1")
        XCTAssertEqual(remaining.value as? String, "1 minute, 48 seconds")
        skipBack.tap()
        XCTAssertEqual(remaining.value as? String, "1 minute, 58 seconds")

        app.buttons["Stop"].tap()
        XCTAssertTrue(app.setupHeading.exists)
        XCTAssertFalse(app.staticTexts["Time’s up!"].exists)
        XCTAssertFalse(app.images["Bow finale"].exists)
        XCTAssertFalse(skipBack.exists)
        XCTAssertFalse(skipAhead.exists)
        app.buttons["Start"].tap()
        XCTAssertEqual(remaining.value as? String, "2 minutes")
    }

    @MainActor
    func testRunningSkipAheadCompletesAndAgainUsesTheConfiguredDuration() {
        assertSkipAheadCompletesAndAgainUsesTheConfiguredDuration(pauseBeforeSkipping: false)
    }

    @MainActor
    func testPausedSkipsHoldTheAdjustedTimeUntilResume() {
        let app = makeApp()
        app.configureTestClock(steps: ["5", "20", "1"])
        app.launch()
        let skipBack = app.buttons["Skip back 10 seconds"]
        let skipAhead = app.buttons["Skip ahead 10 seconds"]
        let remaining = app.staticTexts["Remaining time"]
        let resume = app.buttons["Resume"]
        let stop = app.buttons["Stop"]

        app.buttons["Start"].tap()
        app.advanceTestClock("5")
        app.buttons["Pause"].tap()
        XCTAssertEqual(remaining.value as? String, "1 minute, 55 seconds")
        for button in [skipBack, skipAhead] {
            XCTAssertTrue(button.isHittable)
            XCTAssertGreaterThanOrEqual(button.frame.width, 44)
            XCTAssertGreaterThanOrEqual(button.frame.height, 44)
            XCTAssertLessThan(button.frame.maxY, resume.frame.minY)
        }
        XCTAssertLessThan(skipBack.frame.midX, skipAhead.frame.midX)

        skipBack.tap()
        XCTAssertEqual(remaining.value as? String, "2 minutes")
        XCTAssertFalse(skipBack.isEnabled)
        skipAhead.tap()
        XCTAssertEqual(remaining.value as? String, "1 minute, 50 seconds")
        XCTAssertTrue(skipBack.isEnabled)

        app.advanceTestClock("20")
        XCTAssertTrue(app.buttons["Resume"].exists)
        XCTAssertEqual(remaining.value as? String, "1 minute, 50 seconds")
        resume.tap()
        app.advanceTestClock("1")
        XCTAssertTrue(app.buttons["Pause"].exists)
        XCTAssertEqual(remaining.value as? String, "1 minute, 49 seconds")

        app.buttons["Pause"].tap()
        skipBack.tap()
        XCTAssertEqual(remaining.value as? String, "1 minute, 59 seconds")
        stop.tap()
        XCTAssertTrue(app.setupHeading.exists)
        XCTAssertFalse(app.staticTexts["Time’s up!"].exists)
        XCTAssertFalse(app.images["Bow finale"].exists)
        XCTAssertFalse(skipBack.exists)
        XCTAssertFalse(skipAhead.exists)
        app.buttons["Start"].tap()
        XCTAssertEqual(remaining.value as? String, "2 minutes")
    }

    @MainActor
    func testPausedSkipAheadCompletesAndAgainUsesTheConfiguredDuration() {
        assertSkipAheadCompletesAndAgainUsesTheConfiguredDuration(pauseBeforeSkipping: true)
    }

    @MainActor
    private func assertSkipAheadCompletesAndAgainUsesTheConfiguredDuration(pauseBeforeSkipping: Bool) {
        let app = makeApp()
        app.configureTestClock(steps: ["113", "4"])
        app.launch()
        let skipBack = app.buttons["Skip back 10 seconds"]
        let skipAhead = app.buttons["Skip ahead 10 seconds"]
        let finished = app.staticTexts["Time’s up!"]
        let remaining = app.staticTexts["Remaining time"]
        let finale = app.images["Bow finale"]

        app.buttons["Start"].tap()
        app.advanceTestClock("113")
        if pauseBeforeSkipping {
            app.buttons["Pause"].tap()
        }
        XCTAssertEqual(remaining.value as? String, "7 seconds")
        skipAhead.tap()
        XCTAssertTrue(finished.exists)
        XCTAssertEqual(remaining.value as? String, "0 seconds")
        XCTAssertTrue(finale.exists)
        XCTAssertFalse(skipBack.exists)
        XCTAssertFalse(skipAhead.exists)

        app.advanceTestClock("4")
        XCTAssertTrue(finished.exists)
        XCTAssertFalse(finale.exists)
        app.buttons["Again"].tap()
        XCTAssertTrue(app.buttons["Pause"].exists)
        XCTAssertEqual(remaining.value as? String, "2 minutes")
        XCTAssertFalse(finale.exists)
    }

    @MainActor
    func testLongDurationAtLargeTextPlacesSkipsBelowClock() {
        let app = makeApp()
        app.launchArguments += ["-showHours", "YES"]
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"]
        app.configureTestClock(steps: ["1"])
        app.launch()
        for (index, value) in ["23", "59", "59"].enumerated() {
            app.pickerWheels.element(boundBy: index).adjust(toPickerWheelValue: value)
        }
        app.buttons["Start"].tap()
        let clock = app.staticTexts["Remaining time"]
        XCTAssertEqual(clock.value as? String, "23 hours, 59 minutes, 59 seconds")
        XCTAssertEqual(clock.descendants(matching: .staticText).count, 0)
        app.buttons["Pause"].tap()
        for name in ["Skip back 10 seconds", "Skip ahead 10 seconds"] {
            let button = app.buttons[name]
            XCTAssertGreaterThanOrEqual(button.frame.minY, clock.frame.maxY)
            XCTAssertGreaterThanOrEqual(button.frame.width, 44)
            XCTAssertGreaterThanOrEqual(button.frame.height, 44)
        }
        XCTAssertTrue(app.buttons["Resume"].isHittable)
        XCTAssertTrue(app.buttons["Stop"].isHittable)
    }

    @MainActor
    private func assertSkipsFlankClock(_ app: XCUIApplication) {
        let back = app.buttons["Skip back 10 seconds"].frame
        let ahead = app.buttons["Skip ahead 10 seconds"].frame
        let clock = app.staticTexts["Remaining time"].frame
        XCTAssertLessThanOrEqual(back.maxX, clock.minX)
        XCTAssertGreaterThanOrEqual(ahead.minX, clock.maxX)
        XCTAssertEqual(back.midY, clock.midY, accuracy: 1)
        XCTAssertEqual(ahead.midY, clock.midY, accuracy: 1)
        XCTAssertEqual(clock.midX, app.frame.midX, accuracy: 1)
    }

    @MainActor
    private func makeApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchEnvironment["UITestMathQuestions"] = "1"
        app.launchArguments = [
            "-UITestPreferencesSuite", "TimerControls-\(UUID().uuidString)"
        ]
        return app
    }
}
