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
        app.buttons["Choose Photo"].tap()
        expectName("Sunny Field", in: app)
        app.buttons["Save"].tap()
        XCTAssertTrue(app.buttons["Sunny Field"].waitForExistence(timeout: 3))
    }

    func testSuggestionUsesGeneratedImageInsteadOfIdea() {
        let app = customize("success", generation: true)
        let idea = app.textFields["Optional idea"]
        idea.tap()
        idea.typeText("Blue whale")
        app.buttons["Generate Image"].tap()
        expectName("Little Fox", in: app)
        app.buttons["Save"].tap()
        XCTAssertTrue(app.buttons["Little Fox"].waitForExistence(timeout: 3))
    }

    func testManualEditWinsOverLateSuggestion() {
        let app = customize("late")
        app.buttons["Choose Photo"].tap()
        let field = app.textFields["Name"]
        field.tap()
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
            app.buttons["Choose Photo"].tap()
            app.buttons["Choose Different Photo"].tap()
            if mode == "late" { waitForLateResponse() }
            XCTAssertEqual(app.textFields["Name"].value as? String, "Custom portrait 1")
            app.terminate()
        }
    }

    func testImmediateSaveReplacementUsesNumberedFallbackEvenAfterLateResponse() {
        let app = customize("late", generation: true)
        app.buttons["Generate Image"].tap()
        expectName("Little Fox", in: app)
        app.buttons["Save"].tap()
        app.buttons["Little Fox"].press(forDuration: 1)
        app.buttons["Edit"].tap()
        app.buttons["72"].tap()
        app.buttons["Choose Photo"].tap()
        XCTAssertEqual(app.textFields["Name"].value as? String, "Custom portrait 1")
        app.buttons["Save Replacement"].tap()
        waitForLateResponse()
        XCTAssertTrue(app.buttons["Custom portrait 1"].exists)
        XCTAssertFalse(app.buttons["Sunny Field"].exists)
    }

    func testImmediateSaveKeepsFallbackWhenSuggestionFailsOrFinishesLate() {
        for mode in ["failure", "late"] {
            let app = customize(mode)
            app.buttons["Choose Photo"].tap()
            app.buttons["Save"].tap()
            if mode == "late" { waitForLateResponse() }
            XCTAssertTrue(app.buttons["Custom portrait 1"].waitForExistence(timeout: 3))
            XCTAssertFalse(app.buttons["Sunny Field"].exists)
            app.terminate()
        }
    }

    func testCancelledPhotoCannotRenameNextPreview() {
        let app = customize("late", generation: true)
        app.buttons["Choose Photo"].tap()
        app.buttons["Cancel"].tap()
        app.buttons["Add"].tap()
        app.buttons["72"].tap()
        app.buttons["Generate Image"].tap()
        waitForLateResponse()
        expectName("Little Fox", in: app)
    }
}
