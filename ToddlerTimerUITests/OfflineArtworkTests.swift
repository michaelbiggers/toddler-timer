import XCTest

final class OfflineArtworkTests: XCTestCase {
    @MainActor
    func testShuffleUsesVerifiedCollectionsAndCustomArtworkThroughOfflineLaunch() {
        let app = launchCustomArtwork(["-UITestSecondCollection", "-UITestOwnedCollections", "classic,winter"])
        app.buttons["Background"].tap()
        app.saveCustomArtwork(source: "Choose Photo", answer: "42")
        app.buttons["Close"].tap()
        app.toggleCustomShuffle()
        app.terminate()

        var base = app.launchArguments
        let flag = base.firstIndex(of: "-UITestOwnedCollections")!
        base.removeSubrange(flag...flag + 1)
        app.launchArguments = base + ["-UITestOwnedCollections", "winter", "-UITestArtworkRefresh", "delayed"]
        app.launch()
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Trash Truck"))
        XCTAssertTrue(app.images["Custom background 1"].exists)
        app.buttons["Finish store refresh"].tap()
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Bunny"))
        XCTAssertTrue(app.images["Custom background 1"].exists)
        app.terminate()

        app.launchArguments = base + ["-UITestArtworkRefresh", "failure"]
        app.launch()
        XCTAssertTrue(app.showsCharacter("Bunny"))
        XCTAssertTrue(app.images["Custom background 1"].exists)
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Bunny"))
        XCTAssertTrue(app.images["Snowy Woods"].exists)
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Bunny"))
        XCTAssertTrue(app.images["Custom background 1"].exists)
    }

    @MainActor
    func testSavedArtworkStartsImmediatelyWhileOfflineAndReconcilesOnLaterLaunch() {
        let app = XCUIApplication()
        let base = ["-UITestPreferencesSuite", "OfflineArtworkTests.\(UUID())", "-UITestArtworkStore"]
        app.launchArguments = base + ["-UITestOwnedCollections", "classic", "-UITestArtworkRefresh", "weeksAgo"]
        app.launch()
        app.buttons["Shuffle"].tap()
        XCTAssertTrue(app.showsCharacter("Trash Truck"))
        XCTAssertTrue(app.images["Snowy Woods"].exists)
        app.terminate()

        for response in ["delayed", "failure", "unconfigured", "stale"] {
            app.launchArguments = base + ["-UITestArtworkRefresh", response]
            app.launch()
            app.buttons["Start"].tap()
            XCTAssertTrue(app.showsCharacter("Trash Truck"), response)
            XCTAssertTrue(app.images["Snowy Woods"].exists, response)
            XCTAssertFalse(app.alerts.firstMatch.exists)
            app.terminate()
        }

        app.launchArguments = base + ["-UITestOwnedCollections", "none"]
        app.launch()
        let puppy = NSPredicate(format: "value == %@", "Puppy")
        XCTAssertTrue(app.buttons.matching(puppy)["Change character"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.images["Orchard"].exists)
    }

    @MainActor
    func testEarlierLaunchRequestCannotUndoPurchaseOrRestore() {
        for action in ["Buy Classic Collection", "Restore purchases"] {
            let app = XCUIApplication()
            let base = ["-UITestPreferencesSuite", "OfflineArtworkTests.\(UUID())", "-UITestArtworkStore"]
            app.launchArguments = base + ["-UITestRestorableCollections", "classic", "-UITestArtworkRefresh", "delayed"]
            app.launch()
            app.buttons["Customize"].tap()
            app.buttons["Bear, Locked"].tap()
            app.buttons[action].tap()
            if action == "Restore purchases" {
                app.alerts.buttons["OK"].tap()
            }
            XCTAssertTrue(app.buttons["Bear"].waitForExistence(timeout: 5))
            app.buttons["Close"].tap()
            app.buttons["Finish store refresh"].tap()
            XCTAssertTrue(app.showsCharacter("Bear"), action)
            app.terminate()

            app.launchArguments = base + ["-UITestArtworkRefresh", "failure"]
            app.launch()
            XCTAssertTrue(app.showsCharacter("Bear"), action)
            app.terminate()
        }
    }
}
