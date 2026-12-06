import XCTest

extension XCUIApplication {
    @MainActor
    func configureTestClock(steps: [String]) {
        launchEnvironment["UITestClockSteps"] = steps.joined(separator: ",")
    }

    @MainActor
    func advanceTestClock(_ seconds: String) {
        buttons["Test clock"].tap()
        buttons["Advance \(seconds) seconds"].tap()
    }
}
