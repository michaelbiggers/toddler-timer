import XCTest

@MainActor
final class CustomPortraitTests: XCTestCase {
    func testOnlyAddWhenFreeAndPhotoPreviewRequiresFreshCheck() {
        let app = launchCustomArtwork()
        XCTAssertFalse(app.buttons["Upgrade"].exists)
        XCTAssertFalse(app.images["Empty slot"].exists)
        app.buttons["Add"].tap()
        app.buttons["36"].tap()
        XCTAssertTrue(app.buttons["72"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["Choose Photo"].exists)
        app.buttons["Cancel"].tap()
        app.buttons["Add"].tap()
        app.buttons["42"].tap()
        XCTAssertFalse(app.buttons["Generate Image"].exists)
        app.buttons["Choose Photo"].tapWhenReady()
        let preview = app.images["Portrait preview"]
        XCTAssertTrue(preview.waitForExistence(timeout: 5))
        XCTAssertEqual(preview.frame.width, preview.frame.height, accuracy: 1)
        app.buttons["Choose Different Photo"].tapWhenReady()
        XCTAssertTrue(preview.exists)
        app.buttons["Cancel"].tap()
        XCTAssertTrue(app.buttons["Puppy"].isSelected)
        app.buttons["Add"].tap()
        XCTAssertTrue(app.buttons["72"].waitForExistence(timeout: 5))
    }

    func testGenerateWithoutPromptShowsSamePreview() {
        let app = launchCustomArtwork(["-UITestImagePlayground"])
        app.buttons["Add"].tap()
        app.buttons["42"].tap()
        let generate = app.buttons["Generate Image"]
        XCTAssertTrue(generate.waitForExistence(timeout: 5))
        XCTAssertFalse(app.textFields["Optional idea"].exists)
        generate.tapWhenReady()
        XCTAssertTrue(app.images["Portrait preview"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Choose Different Photo"].exists)
    }

    func testRestoringAnotherCollectionAcknowledgesItAndKeepsFreeLimit() {
        let app = launchCustomArtwork(["-UITestSecondCollection", "-UITestRestorableCollections", "winter"])
        app.buttons["Add"].tap()
        app.buttons["42"].tap()
        app.buttons["Choose Photo"].tapWhenReady()
        app.buttons["Save"].tap()
        app.buttons["Upgrade"].tap()
        app.buttons["72"].tap()
        app.buttons["Restore purchases"].tapWhenReady()
        XCTAssertTrue(app.alerts.staticTexts["Restored Winter Collection."].waitForExistence(timeout: 5))
        app.alerts.buttons["OK"].tap()
        XCTAssertTrue(app.buttons["Upgrade"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Add"].exists)
        XCTAssertFalse(app.buttons["Choose Photo"].exists)
        XCTAssertTrue(app.buttons["Puppy"].isSelected)
    }

    func testPurchaseAndRestoreContinueWithoutASecondCheck() {
        for action in ["Buy Classic Collection", "Restore purchases"] {
            let app = launchCustomArtwork(["-UITestRestorableCollections", "classic"])
            app.buttons["Add"].tap()
            app.buttons["42"].tap()
            app.buttons["Choose Photo"].tapWhenReady()
            app.buttons["Save"].tap()
            XCTAssertFalse(app.buttons["Add"].exists)
            app.buttons["Upgrade"].tap()
            XCTAssertFalse(app.buttons[action].exists)
            app.buttons["72"].tap()
            app.buttons[action].tapWhenReady()
            if action == "Restore purchases" {
                XCTAssertTrue(app.alerts.staticTexts["Restored Classic Collection."].waitForExistence(timeout: 5))
                app.alerts.buttons["OK"].tap()
            }
            XCTAssertTrue(app.buttons["Choose Photo"].waitForExistence(timeout: 5))
            app.buttons["Cancel"].tap()
            XCTAssertTrue(app.buttons["Add"].waitForExistence(timeout: 5))
            XCTAssertEqual(app.images.matching(identifier: "Empty slot").count, 6)
            app.terminate()
        }
    }

    func testClassicPositionsFillInOrderAndAllowRenamingAtCapacity() {
        let app = launchCustomArtwork(["-UITestOwnedCollections", "classic"])
        for n in 1...8 {
            let add = app.buttons["Add"]
            XCTAssertTrue(add.waitForExistence(timeout: 5))
            let position = add.frame.midX
            add.tap()
            app.buttons[n.isMultiple(of: 2) ? "72" : "42"].tap()
            app.buttons["Choose Photo"].tapWhenReady()
            app.buttons["Save"].tap()
            let item = app.buttons["Custom portrait \(n)"]
            XCTAssertTrue(item.waitForExistence(timeout: 5))
            XCTAssertEqual(item.frame.midX, position, accuracy: 1)
        }
        XCTAssertFalse(app.buttons["Add"].exists)
        app.buttons["Background"].tap()
        app.buttons["Meadow"].tap()
        app.buttons["Character"].tap()
        app.buttons["Custom portrait 2"].tap()
        app.buttons["Custom portrait 1"].press(forDuration: 1)
        app.buttons["Rename"].tap()
        app.buttons["42"].tap()
        app.textFields["Name"].tapWhenReady()
        app.textFields["Name"].typeText(" No")
        app.buttons["Cancel"].tap()
        XCTAssertTrue(app.buttons["Custom portrait 2"].isSelected)
        XCTAssertTrue(app.buttons["Custom portrait 1"].exists)
        for (number, answer) in [(1, "72"), (2, "42")] {
            let name = "Custom portrait \(number)"
            let item = app.buttons[name]
            let position = item.frame.midX
            item.press(forDuration: 1)
            app.buttons["Rename"].tap()
            app.buttons[answer].tap()
            app.textFields["Name"].tapWhenReady()
            app.textFields["Name"].typeText(" New")
            app.buttons["Save"].tap()
            let changed = app.buttons[name + " New"]
            XCTAssertTrue(changed.waitForExistence(timeout: 5))
            XCTAssertEqual(changed.frame.midX, position, accuracy: 1)
            XCTAssertFalse(item.exists)
            XCTAssertTrue(app.buttons[number == 1 ? "Custom portrait 2" : "Custom portrait 2 New"].isSelected)
        }
        app.buttons["Close"].tap()
        XCTAssertTrue(app.showsCharacter("Custom portrait 2 New"))
        XCTAssertTrue(app.images["Meadow"].exists)
        app.terminate()
        app.launch()
        XCTAssertTrue(app.showsCharacter("Custom portrait 2 New"))
    }

    func testApprovedGenerationSurvivesRelaunchAndJoinsShuffleOnlyAfterOptIn() {
        let app = launchCustomArtwork(["-UITestImagePlayground"])
        app.buttons["Add"].tap()
        app.buttons["42"].tap()
        app.buttons["Generate Image"].tapWhenReady()
        let field = app.textFields["Name"]
        XCTAssertEqual(field.value as? String, "Custom portrait 1")
        XCTAssertTrue(app.buttons["Save"].isEnabled)
        field.tapWhenReady()
        field.typeText(" Star")
        app.buttons["Save"].tap()
        let name = "Custom portrait 1 Star"
        let saved = app.buttons[name]
        XCTAssertTrue(saved.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Puppy"].isSelected)
        XCTAssertFalse(app.buttons["Add"].exists)
        XCTAssertLessThan(saved.frame.midX, app.buttons["Upgrade"].frame.midX)
        saved.tap()
        app.buttons["Close"].tap()
        XCTAssertTrue(app.showsCharacter(name))
        app.terminate()
        app.launchArguments.removeAll { $0 == "-UITestImagePlayground" }
        app.launch()
        XCTAssertTrue(app.showsCharacter(name))
        app.buttons["Customize"].tap()
        XCTAssertTrue(saved.isSelected)
        app.buttons["Close"].tap()
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Fox"))
        XCTAssertTrue(app.images["Meadow"].exists)

        app.toggleCustomShuffle()
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter(name))
        XCTAssertTrue(app.images["Meadow"].exists)
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter(name))
        XCTAssertTrue(app.images["Orchard"].exists)
    }

    func testDeleteRequiresFreshCheckAndNamedConfirmationAfterEitherCancellation() {
        let app = launchCustomArtwork()
        app.buttons["Add"].tap()
        app.buttons["42"].tap()
        app.buttons["Choose Photo"].tapWhenReady()
        app.buttons["Save"].tap()
        let portrait = app.buttons["Custom portrait 1"]
        portrait.tap()
        portrait.press(forDuration: 1)
        app.buttons["Delete"].tap()
        XCTAssertTrue(app.buttons["72"].waitForExistence(timeout: 5))
        app.buttons["Cancel"].tap()
        XCTAssertTrue(portrait.isSelected)
        portrait.press(forDuration: 1)
        app.buttons["Delete"].tap()
        app.buttons["42"].tap()
        let alert = app.alerts["Delete Custom portrait 1?"]
        XCTAssertTrue(alert.waitForExistence(timeout: 5))
        alert.buttons["Cancel"].tap()
        XCTAssertTrue(portrait.isSelected)
        portrait.press(forDuration: 1)
        app.buttons["Delete"].tap()
        app.buttons["72"].tap()
        alert.buttons["Delete"].tapWhenReady()
        XCTAssertTrue(app.buttons["Add"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Puppy"].isSelected)
        XCTAssertFalse(portrait.exists)
    }

    private func delete(_ name: String, in app: XCUIApplication, answer: String) {
        let piece = app.buttons[name]
        piece.press(forDuration: 1)
        app.buttons["Delete"].tap()
        app.buttons[answer].tap()
        app.alerts["Delete \(name)?"].buttons["Delete"].tapWhenReady()
        XCTAssertTrue(piece.waitForNonExistence(timeout: 5))
    }

    func testShuffleDropsDeletedImagesImmediatelyAndAfterRelaunch() {
        let app = launchCustomArtwork(["-UITestImagePlayground"])
        app.buttons["Close"].tap()
        app.toggleCustomShuffle()
        app.buttons["Customize"].tap()
        app.buttons["Add"].tap()
        app.buttons["42"].tap()
        app.buttons["Choose Photo"].tapWhenReady()
        app.buttons["Save"].tap()
        app.buttons["Close"].tap()
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Custom portrait 1"))
        XCTAssertTrue(app.images["Meadow"].exists)

        app.buttons["Customize"].tap()
        app.buttons["Background"].tap()
        app.buttons["Add"].tap()
        app.buttons["72"].tap()
        app.buttons["Generate Image"].tapWhenReady()
        app.buttons["Save"].tap()
        app.buttons["Close"].tap()
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Custom portrait 1"))
        XCTAssertTrue(app.images["Custom background 1"].exists)

        app.buttons["Customize"].tap()
        app.buttons["Background"].tap()
        delete("Custom background 1", in: app, answer: "42")
        app.buttons["Close"].tap()
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Custom portrait 1"))
        XCTAssertTrue(app.images["Meadow"].exists)

        app.buttons["Customize"].tap()
        delete("Custom portrait 1", in: app, answer: "72")
        app.buttons["Close"].tap()
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Fox"))
        XCTAssertTrue(app.images["Meadow"].exists)
        app.terminate()
        app.launch()
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Fox"))
        XCTAssertTrue(app.images["Orchard"].exists)
    }

    func testDeleteThirdAtCapacityPreservesOrderAndMovesSelectedPortrait() {
        let app = launchCustomArtwork(["-UITestOwnedCollections", "classic"])
        for n in 1...8 {
            app.buttons["Add"].tap()
            app.buttons[n.isMultiple(of: 2) ? "72" : "42"].tap()
            app.buttons["Choose Photo"].tapWhenReady()
            app.buttons["Save"].tap()
        }
        app.buttons["Custom portrait 8"].tap()
        delete("Custom portrait 3", in: app, answer: "42")
        XCTAssertTrue(app.buttons["Custom portrait 8"].isSelected)
        app.terminate()
        app.launch()
        XCTAssertTrue(app.showsCharacter("Custom portrait 8"))
        app.buttons["Customize"].tap()
        XCTAssertFalse(app.buttons["Custom portrait 3"].exists)
        let slots = [1, 2, 4, 5, 6, 7, 8].map { app.buttons["Custom portrait \($0)"] } + [app.buttons["Add"]]
        for i in 0..<8 {
            XCTAssertTrue(slots[i].exists)
            XCTAssertEqual(slots[i].frame.minY, slots[i < 4 ? 0 : 4].frame.minY, accuracy: 1)
            if i % 4 != 0 { XCTAssertLessThan(slots[i - 1].frame.midX, slots[i].frame.midX) }
        }
        XCTAssertLessThan(slots[0].frame.minY, slots[4].frame.minY)
        XCTAssertTrue(slots[6].isSelected)
        XCTAssertFalse(app.images["Empty slot"].exists)
    }

    func testDeletingAfterLapseRestoresEachSectionIndependently() {
        let app = launchCustomArtwork(["-UITestOwnedCollections", "classic"])
        for answer in ["42", "72"] {
            app.buttons["Add"].tap()
            app.buttons[answer].tap()
            app.buttons["Choose Photo"].tapWhenReady()
            app.buttons["Save"].tap()
        }
        app.buttons["Custom portrait 2"].tap()
        app.buttons["Background"].tap()
        app.buttons["Add"].tap()
        app.buttons["42"].tap()
        app.buttons["Choose Photo"].tapWhenReady()
        app.buttons["Save"].tap()
        app.buttons["Custom background 1"].tap()
        app.terminate()
        let flag = app.launchArguments.firstIndex(of: "-UITestOwnedCollections")!
        app.launchArguments[flag + 1] = "none"
        app.launch()
        app.buttons["Customize"].tap()
        let upgrade = app.buttons["Upgrade"]
        XCTAssertTrue(upgrade.waitForExistence(timeout: 5))
        delete("Custom portrait 1", in: app, answer: "42")
        let remaining = app.buttons["Custom portrait 2"]
        XCTAssertTrue(remaining.isSelected)
        XCTAssertLessThan(remaining.frame.midX, upgrade.frame.midX)
        remaining.press(forDuration: 1)
        XCTAssertTrue(app.buttons["Rename"].waitForExistence(timeout: 5))
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.9)).tap()
        delete("Custom portrait 2", in: app, answer: "72")
        XCTAssertTrue(app.buttons["Add"].exists)
        XCTAssertFalse(upgrade.exists)
        XCTAssertTrue(app.buttons["Puppy"].isSelected)
        app.terminate()
        app.launch()
        XCTAssertTrue(app.showsCharacter("Puppy"))
        XCTAssertTrue(app.images["Custom background 1"].exists)
        app.buttons["Customize"].tap()
        app.buttons["Fox"].tap()
        app.buttons["Background"].tap()
        delete("Custom background 1", in: app, answer: "42")
        XCTAssertTrue(app.buttons["Orchard"].isSelected)
        app.terminate()
        app.launch()
        XCTAssertTrue(app.showsCharacter("Fox"))
        XCTAssertTrue(app.images["Orchard"].exists)
    }

    func testLossAndRestoreKeepSavedOrderAndSelection() {
        let app = launchCustomArtwork(["-UITestOwnedCollections", "classic", "-UITestRestorableCollections", "classic"])
        for answer in ["42", "72"] {
            app.buttons["Add"].tap()
            app.buttons[answer].tap()
            app.buttons["Choose Photo"].tapWhenReady()
            app.buttons["Save"].tap()
        }
        let first = app.buttons["Custom portrait 1"]
        let second = app.buttons["Custom portrait 2"]
        second.tap()
        app.terminate()
        let flag = app.launchArguments.firstIndex(of: "-UITestOwnedCollections")!
        app.launchArguments[flag + 1] = "none"
        app.launch()
        XCTAssertTrue(app.showsCharacter("Custom portrait 2"))
        app.buttons["Customize"].tap()
        let upgrade = app.buttons["Upgrade"]
        XCTAssertTrue(upgrade.waitForExistence(timeout: 5))
        XCTAssertLessThan(upgrade.frame.maxY, first.frame.minY)
        XCTAssertLessThan(first.frame.midX, second.frame.midX)
        XCTAssertFalse(app.buttons["Add"].exists)
        XCTAssertTrue(second.isSelected)
        first.tap()
        XCTAssertTrue(first.isSelected)
        first.press(forDuration: 1)
        XCTAssertTrue(app.buttons["Delete"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Rename"].exists)
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.9)).tap()
        upgrade.tap()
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
