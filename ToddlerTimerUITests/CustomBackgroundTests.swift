import XCTest

@MainActor
final class CustomBackgroundTests: XCTestCase {
    func testShuffleIncludesNewBackgroundThenBothCustomImagesUntilDisabled() {
        let app = launchCustomArtwork(["-UITestImagePlayground"])
        app.buttons["Close"].tap()
        app.toggleCustomShuffle()
        app.buttons["5 min"].tap()
        app.buttons["Customize"].tap()
        app.buttons["Background"].tap()
        app.buttons["Add"].tap()
        app.buttons["42"].tap()
        app.buttons["Choose Photo"].tapWhenReady()
        app.buttons["Save"].tap()
        app.buttons["Finale"].tap()
        app.buttons["Heart"].tap()
        app.buttons["Close"].tap()

        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Fox"))
        XCTAssertTrue(app.images["Custom background 1"].exists)

        app.buttons["Customize"].tap()
        app.buttons["Add"].tap()
        app.buttons["72"].tap()
        app.buttons["Generate Image"].tapWhenReady()
        app.buttons["Save"].tap()
        app.buttons["Close"].tap()
        app.buttons["Shuffle"].tap()

        func assertCustomPair() {
            XCTAssertTrue(app.showsCharacter("Custom portrait 1"))
            XCTAssertTrue(app.images["Custom background 1"].exists)
            XCTAssertEqual(app.pickerWheels.element(boundBy: 0).value as? String, "5")
            XCTAssertEqual(app.buttons["Change finale"].value as? String, "Heart")
        }
        assertCustomPair()
        app.terminate()
        app.launch()
        assertCustomPair()
        app.toggleCustomShuffle()
        assertCustomPair()
        app.terminate()
        app.launch()
        assertCustomPair()
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Fox"))
        XCTAssertTrue(app.images["Meadow"].exists)
    }

    func testFreePhotoAfterClassicLossWithOverLimitPortraits() {
        let app = launchCustomArtwork(["-UITestOwnedCollections", "classic"])
        for answer in ["42", "72"] {
            app.buttons["Add"].tap()
            app.buttons[answer].tap()
            app.buttons["Choose Photo"].tapWhenReady()
            app.buttons["Save"].tap()
        }
        app.buttons["Custom portrait 2"].tap()
        app.terminate()
        let flag = app.launchArguments.firstIndex(of: "-UITestOwnedCollections")!
        app.launchArguments[flag + 1] = "none"
        app.launch()
        app.buttons["Customize"].tap()
        XCTAssertTrue(app.buttons["Upgrade"].waitForExistence(timeout: 5))
        app.buttons["Background"].tap()
        XCTAssertFalse(app.buttons["Upgrade"].exists)
        XCTAssertFalse(app.images["Empty slot"].exists)
        app.buttons["Add"].tap()
        app.buttons["42"].tap()
        XCTAssertFalse(app.buttons["Generate Image"].exists)
        app.buttons["Choose Photo"].tapWhenReady()
        XCTAssertTrue(app.images["Background preview"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.images["Custom portrait 2"].exists)
        app.buttons["Choose Different Photo"].tapWhenReady()
        XCTAssertEqual(app.textFields["Name"].value as? String, "Custom background 1")
        app.buttons["Save"].tap()
        let saved = app.buttons["Custom background 1"]
        XCTAssertTrue(saved.waitForExistence(timeout: 5))
        XCTAssertLessThan(saved.frame.midX, app.buttons["Upgrade"].frame.midX)
        XCTAssertFalse(app.buttons["Add"].exists)
        XCTAssertTrue(app.buttons["Orchard"].isSelected)
        saved.tap()
        app.buttons["Close"].tap()
        XCTAssertTrue(app.showsCharacter("Custom portrait 2"))
        XCTAssertTrue(app.images["Custom background 1"].exists)
        app.terminate()
        app.launch()
        XCTAssertTrue(app.showsCharacter("Custom portrait 2"))
        XCTAssertTrue(app.images["Custom background 1"].exists)
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.images["Meadow"].exists)
    }

    func testMixedSourcesFillClassicSlotsAndRenameInPlace() {
        let app = launchCustomArtwork(["-UITestOwnedCollections", "classic", "-UITestImagePlayground"])
        app.buttons["Add"].tap()
        app.buttons["42"].tap()
        app.buttons["Cancel"].tap()
        app.buttons["Background"].tap()
        for number in 1...8 {
            let add = app.buttons["Add"]
            XCTAssertTrue(add.waitForExistence(timeout: 5))
            XCTAssertEqual(app.images.matching(identifier: "Empty slot").count, 8 - number)
            let position = add.frame.midX
            add.tap()
            XCTAssertFalse(app.buttons["Choose Photo"].exists)
            app.buttons[number.isMultiple(of: 2) ? "42" : "72"].tap()
            app.buttons[number == 1 ? "Generate Image" : "Choose Photo"].tapWhenReady()
            XCTAssertTrue(app.images["Background preview"].waitForExistence(timeout: 5))
            XCTAssertTrue(app.images["Puppy"].exists)
            app.buttons["Save"].tap()
            let item = app.buttons["Custom background \(number)"]
            XCTAssertTrue(item.waitForExistence(timeout: 5))
            XCTAssertEqual(item.frame.midX, position, accuracy: 1)
            XCTAssertGreaterThan(item.frame.height, item.frame.width)
            if number == 1 { item.tap() }
            XCTAssertTrue(app.buttons["Custom background 1"].isSelected)
        }
        XCTAssertFalse(app.buttons["Add"].exists)
        for (number, answer, cancel) in [(1, "72", true), (2, "42", false), (1, "72", false)] {
            let name = "Custom background \(number)"
            let item = app.buttons[name]
            let position = item.frame.midX
            item.press(forDuration: 1)
            app.buttons["Rename"].tap()
            app.buttons[answer].tap()
            XCTAssertTrue(app.textFields["Name"].waitForExistence(timeout: 5))
            XCTAssertEqual(app.textFields["Name"].value as? String, name)
            if cancel {
                app.buttons["Cancel"].tap()
                XCTAssertTrue(item.isSelected)
            } else {
                app.textFields["Name"].tapWhenReady()
                app.textFields["Name"].typeText(" New")
                app.buttons["Save"].tap()
                let changed = app.buttons[name + " New"]
                XCTAssertTrue(changed.waitForExistence(timeout: 5))
                XCTAssertEqual(changed.frame.midX, position, accuracy: 1)
                XCTAssertEqual(changed.isSelected, number == 1)
                XCTAssertFalse(item.exists)
            }
        }
        app.buttons["Close"].tap()
        XCTAssertTrue(app.images["Custom background 1 New"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.showsCharacter("Puppy"))
    }

    func testLapsedBackgroundsKeepOrderAndSelectionThroughRestore() {
        let app = launchCustomArtwork(["-UITestOwnedCollections", "classic", "-UITestRestorableCollections", "classic"])
        app.buttons["Background"].tap()
        for answer in ["42", "72"] {
            app.buttons["Add"].tap()
            app.buttons[answer].tap()
            app.buttons["Choose Photo"].tapWhenReady()
            app.buttons["Save"].tap()
        }
        let first = app.buttons["Custom background 1"]
        let second = app.buttons["Custom background 2"]
        second.tap()
        app.terminate()
        let flag = app.launchArguments.firstIndex(of: "-UITestOwnedCollections")!
        app.launchArguments[flag + 1] = "none"
        app.launch()
        XCTAssertTrue(app.images["Custom background 2"].waitForExistence(timeout: 5))
        app.buttons["Customize"].tap()
        app.buttons["Background"].tap()
        let upgrade = app.buttons["Upgrade"]
        XCTAssertTrue(upgrade.waitForExistence(timeout: 5))
        XCTAssertLessThan(upgrade.frame.maxY, first.frame.minY)
        XCTAssertFalse(app.buttons["Add"].exists)
        XCTAssertTrue(second.isSelected)
        first.tap()
        XCTAssertTrue(first.isSelected)
        first.press(forDuration: 1)
        XCTAssertTrue(app.buttons["Delete"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Rename"].exists)
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.9)).tap()
        upgrade.tap()
        XCTAssertFalse(app.buttons["Restore purchases"].exists)
        app.buttons["42"].tap()
        app.buttons["Restore purchases"].tapWhenReady()
        XCTAssertTrue(app.alerts.staticTexts["Restored Classic Collection."].waitForExistence(timeout: 5))
        app.alerts.buttons["OK"].tap()
        XCTAssertTrue(app.buttons["Choose Photo"].waitForExistence(timeout: 5))
        app.buttons["Cancel"].tap()
        XCTAssertTrue(app.buttons["Add"].waitForExistence(timeout: 5))
        XCTAssertLessThan(first.frame.midX, second.frame.midX)
        XCTAssertLessThan(second.frame.midX, app.buttons["Add"].frame.midX)
        XCTAssertTrue(first.isSelected)
    }
}
