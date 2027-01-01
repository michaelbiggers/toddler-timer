import XCTest

@MainActor
final class ArtworkNameTests: XCTestCase {
    private func customize(_ mode: String, generation: Bool = false) -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = [
            "-UITestPreferencesSuite", UUID().uuidString, "-UITestArtworkStore",
            "-checkWhenOpeningSettings", "NO", "-UITestPhotoPicker", "-UITestName", mode
        ]
        if generation { app.launchArguments.append("-UITestImagePlayground") }
        app.launchEnvironment["UITestMathQuestions"] = "1"
        app.launch()
        app.buttons["Customize"].tap()
        app.buttons["Add"].tap()
        app.buttons["42"].tap()
        return app
    }

    private func expectName(_ name: String, in app: XCUIApplication) {
        let matches = NSPredicate(format: "value == %@", name)
        expectation(for: matches, evaluatedWith: app.textFields["Name"])
        waitForExpectations(timeout: 3)
    }

    func testPhotoNameBecomesAccessibleLabelWithoutGeneration() {
        let app = customize("success")
        app.buttons["Choose Photo"].tapWhenReady()
        expectName("Sunny Field", in: app)
        app.buttons["Save"].tap()
        XCTAssertTrue(app.buttons["Sunny Field"].waitForExistence(timeout: 3))
    }

    func testSuggestionUsesGeneratedImage() {
        let app = customize("success", generation: true)
        app.buttons["Generate Image"].tapWhenReady()
        expectName("Little Fox", in: app)
        app.buttons["Save"].tap()
        XCTAssertTrue(app.buttons["Little Fox"].waitForExistence(timeout: 3))
    }

    func testManualEditWinsOverLateSuggestion() {
        let app = customize("late")
        app.buttons["Choose Photo"].tapWhenReady()
        let field = app.textFields["Name"]
        field.tapWhenReady()
        field.typeText(" Art")
        waitForLateResponse()
        XCTAssertTrue((field.value as? String)?.contains("Art") == true)
    }

    private func waitForLateResponse() {
        let elapsed = expectation(description: "Past the delayed on-device response")
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) { elapsed.fulfill() }
        wait(for: [elapsed], timeout: 5)
    }

    func testChangingPhotoDropsBothAppliedAndPendingSuggestions() {
        for mode in ["success", "late"] {
            let app = customize(mode)
            app.buttons["Choose Photo"].tapWhenReady()
            if mode == "success" { expectName("Sunny Field", in: app) }
            app.buttons["Choose Different Photo"].tapWhenReady()
            if mode == "late" { waitForLateResponse() }
            XCTAssertEqual(app.textFields["Name"].value as? String, "Custom portrait 1")
            app.terminate()
        }
    }

    func testCreationAndRenameEnforceNameLimit() {
        let app = customize("failure", generation: true)
        app.buttons["Choose Photo"].tapWhenReady()
        let field = app.textFields["Name"]
        field.tapWhenReady()
        field.typeText(" 123456789")
        let full = "Custom portrait 1 123456"
        expectName(full, in: app)
        XCTAssertTrue(app.staticTexts["24 of 24 characters"].exists)
        app.buttons["Save"].tap()
        app.buttons[full].press(forDuration: 1)
        XCTAssertFalse(app.buttons["Edit"].exists)
        app.buttons["Rename"].tap()
        app.buttons["72"].tap()
        expectName(full, in: app)
        XCTAssertFalse(app.buttons["Choose Photo"].exists)
        XCTAssertFalse(app.buttons["Generate Image"].exists)
        XCTAssertFalse(app.buttons["Save"].isEnabled)
        field.tapWhenReady()
        field.typeText("7")
        expectName(full, in: app)
        field.typeText(XCUIKeyboardKey.delete.rawValue)
        XCTAssertTrue(app.staticTexts["23 of 24 characters"].exists)
        field.typeText("89")
        let renamed = "Custom portrait 1 123458"
        expectName(renamed, in: app)
        app.buttons["Save"].tap()
        XCTAssertTrue(app.buttons[renamed].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons[full].exists)
    }

    func testImmediateSaveKeepsFallbackWhenSuggestionFailsOrFinishesLate() {
        for mode in ["failure", "late"] {
            let app = customize(mode)
            app.buttons["Choose Photo"].tapWhenReady()
            app.buttons["Save"].tap()
            if mode == "late" { waitForLateResponse() }
            XCTAssertTrue(app.buttons["Custom portrait 1"].waitForExistence(timeout: 3))
            XCTAssertFalse(app.buttons["Sunny Field"].exists)
            app.terminate()
        }
    }

    func testCancelledPhotoCannotRenameNextPreview() {
        let app = customize("late", generation: true)
        app.buttons["Choose Photo"].tapWhenReady()
        app.buttons["Cancel"].tap()
        app.buttons["Add"].tap()
        app.buttons["72"].tap()
        app.buttons["Generate Image"].tapWhenReady()
        waitForLateResponse()
        expectName("Little Fox", in: app)
    }
}
