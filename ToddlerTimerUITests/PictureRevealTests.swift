import UIKit
import XCTest

final class PictureRevealTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testPictureUncoversClockwiseAndKeepsItsPositionThroughRotation() throws {
        XCUIDevice.shared.orientation = .portrait
        defer { XCUIDevice.shared.orientation = .portrait }
        let app = makeApp()
        app.configureTestClock(steps: ["20", "30", "60"])
        app.launch()

        let ready = try scene(in: app)
        app.buttons["Start"].tap()
        let start = try scene(in: app)
        let cover = start.quadrants[0]
        XCTAssertTrue(start.quadrants.allSatisfy { $0.isClose(to: cover) })
        XCTAssertFalse(ready.quadrants.allSatisfy { $0.isClose(to: cover) })

        app.advanceTestClock("30")
        XCTAssertEqual(app.staticTexts["Remaining time"].value as? String, "1 minute, 30 seconds")
        let quarter = try scene(in: app)
        XCTAssertEqual(quarter.quadrants.map { $0.isClose(to: cover) }, [false, true, true, true])
        XCTAssertTrue(quarter.backdrop.isClose(to: start.backdrop))

        app.advanceTestClock("30")
        XCTAssertEqual(app.staticTexts["Remaining time"].value as? String, "1 minute")
        let half = try scene(in: app)
        XCTAssertEqual(half.quadrants.map { $0.isClose(to: cover) }, [false, false, true, true])

        var current = half
        if UIDevice.current.userInterfaceIdiom == .pad {
            XCUIDevice.shared.orientation = .landscapeLeft
            waitForLandscape(in: app)
            XCTAssertTrue(app.buttons["Pause"].isHittable)
            XCTAssertTrue(app.buttons["Stop"].isHittable)
            XCTAssertEqual(app.staticTexts["Remaining time"].value as? String, "1 minute")
            current = try scene(in: app)
            XCTAssertEqual(current.quadrants.map { $0.isClose(to: cover) }, [false, false, true, true])
        }

        app.buttons["Pause"].tap()
        app.advanceTestClock("20")
        XCTAssertTrue(zip(try scene(in: app).quadrants, current.quadrants).allSatisfy {
            $0.isClose(to: $1)
        })
        app.buttons["Resume"].tap()
        XCTAssertTrue(zip(try scene(in: app).quadrants, current.quadrants).allSatisfy {
            $0.isClose(to: $1)
        })

        app.advanceTestClock("60")
        XCTAssertEqual(app.staticTexts["Remaining time"].value as? String, "0 seconds")
        XCTAssertTrue(try scene(in: app).quadrants.allSatisfy { !$0.isClose(to: cover) })

        app.buttons["Again"].tap()
        XCTAssertEqual(try scene(in: app).quadrants.map { $0.isClose(to: cover) }, [true, true, true, true])
    }

    @MainActor
    func testCountdownNumeralFadesWhileClockAndBackdropStaySteady() throws {
        XCUIDevice.shared.orientation = .portrait
        let app = makeApp()
        app.configureTestClock(steps: ["0.06", "0.599", "0.091", "20", "1"])
        app.launch()
        app.buttons["10 sec"].tap()
        app.buttons["Start"].tap()
        let empty = try cueBrightness(in: app)
        let initialBackdrop = try scene(in: app).backdrop

        app.advanceTestClock("0.06")
        let fadingIn = try cueBrightness(in: app)
        XCTAssertGreaterThan(fadingIn, empty + 30)

        app.advanceTestClock("0.06")
        let held = try cueBrightness(in: app)
        XCTAssertGreaterThan(held, fadingIn + 30)
        XCTAssertGreaterThan(held, 240)

        app.advanceTestClock("0.599")
        XCTAssertEqual(try cueBrightness(in: app), held, accuracy: 5)

        app.advanceTestClock("0.091")
        let fadingOut = try cueBrightness(in: app)
        XCTAssertEqual(fadingOut, fadingIn, accuracy: 12)
        XCTAssertEqual(app.staticTexts["Remaining time"].value as? String, "10 seconds")
        XCTAssertTrue(try scene(in: app).backdrop.isClose(to: initialBackdrop))

        app.buttons["Pause"].tap()
        XCTAssertEqual(try cueBrightness(in: app), empty, accuracy: 5)
        app.advanceTestClock("20")
        app.buttons["Resume"].tap()
        XCTAssertEqual(try cueBrightness(in: app), fadingOut, accuracy: 5)

        app.advanceTestClock("0.091")
        XCTAssertEqual(try cueBrightness(in: app), empty, accuracy: 5)
        app.advanceTestClock("0.599")
        for remaining in stride(from: 9, through: 6, by: -1) {
            XCTAssertEqual(app.staticTexts["Remaining time"].value as? String, "\(remaining) seconds")
            XCTAssertEqual(try cueBrightness(in: app), empty, accuracy: 5)
            app.advanceTestClock("1")
        }
        XCTAssertEqual(app.staticTexts["Remaining time"].value as? String, "5 seconds")
        XCTAssertGreaterThan(try cueBrightness(in: app), 240)
    }

    @MainActor
    func testReducedMotionShowsTheShortTimerCueImmediatelyAndHoldsItSteady() throws {
        XCUIDevice.shared.orientation = .portrait
        let app = makeApp()
        app.launchArguments += ["-reduceCelebrationMotion", "YES"]
        app.configureTestClock(steps: ["0.899", "0.002", "0.599", "1", "0.5"])
        app.launch()
        app.buttons["10 sec"].tap()
        app.pickerWheels.element(boundBy: 2).adjust(toPickerWheelValue: "5")
        app.buttons["Start"].tap()

        let held = try cueBrightness(in: app)
        XCTAssertEqual(app.staticTexts["Remaining time"].value as? String, "5 seconds")
        XCTAssertGreaterThan(held, 240)
        app.advanceTestClock("0.899")
        XCTAssertEqual(try cueBrightness(in: app), held, accuracy: 5)
        app.advanceTestClock("0.002")
        XCTAssertLessThan(try cueBrightness(in: app), 80)
        app.advanceTestClock("0.599")
        for remaining in stride(from: 4, through: 1, by: -1) {
            let label = remaining == 1 ? "1 second" : "\(remaining) seconds"
            XCTAssertEqual(app.staticTexts["Remaining time"].value as? String, label)
            XCTAssertGreaterThan(try cueBrightness(in: app), 240)
            app.advanceTestClock(remaining == 1 ? "0.5" : "1")
        }
        XCTAssertEqual(app.staticTexts["Remaining time"].value as? String, "0 seconds")
        XCTAssertTrue(app.staticTexts["Time’s up!"].exists)
    }

    @MainActor
    func testRunningSkipsMoveThePictureRevealWithTheClock() throws {
        XCUIDevice.shared.orientation = .portrait
        let app = makeApp()
        app.configureTestClock(steps: ["10"])
        app.launch()
        let remaining = app.staticTexts["Remaining time"]
        app.buttons["Start"].tap()
        let cover = try scene(in: app).quadrants[0]
        app.advanceTestClock("10")
        XCTAssertEqual(remaining.value as? String, "1 minute, 50 seconds")
        XCTAssertTrue(try scene(in: app).quadrants.allSatisfy { $0.isClose(to: cover) })

        app.buttons["Skip ahead 10 seconds"].tap()
        XCTAssertEqual(remaining.value as? String, "1 minute, 40 seconds")
        XCTAssertEqual(try scene(in: app).quadrants.map { $0.isClose(to: cover) }, [false, true, true, true])

        app.buttons["Skip back 10 seconds"].tap()
        XCTAssertEqual(remaining.value as? String, "1 minute, 50 seconds")
        XCTAssertTrue(try scene(in: app).quadrants.allSatisfy { $0.isClose(to: cover) })
    }

    @MainActor
    func testRunningSkipsOmitPassedCuesAndReplayCuesAfterRewinding() throws {
        XCUIDevice.shared.orientation = .portrait
        let app = makeApp()
        app.launchArguments += ["-reduceCelebrationMotion", "YES"]
        app.configureTestClock(steps: ["104.5", "0.5"])
        app.launch()
        let remaining = app.staticTexts["Remaining time"]
        let whiteNumeralThreshold = 250
        app.buttons["Start"].tap()
        app.advanceTestClock("104.5")
        XCTAssertEqual(remaining.value as? String, "16 seconds")

        app.buttons["Skip ahead 10 seconds"].tap()
        XCTAssertEqual(remaining.value as? String, "6 seconds")
        XCTAssertLessThan(try cueBrightness(in: app), whiteNumeralThreshold)
        app.advanceTestClock("0.5")
        XCTAssertEqual(remaining.value as? String, "5 seconds")
        let withCue = try cueBrightness(in: app)
        XCTAssertGreaterThan(withCue, whiteNumeralThreshold)

        app.buttons["Skip back 10 seconds"].tap()
        XCTAssertEqual(remaining.value as? String, "15 seconds")
        XCTAssertLessThan(try cueBrightness(in: app), whiteNumeralThreshold)
        app.buttons["Skip ahead 10 seconds"].tap()
        XCTAssertEqual(remaining.value as? String, "5 seconds")
        XCTAssertEqual(try cueBrightness(in: app), withCue, accuracy: 5)
    }

    @MainActor
    func testPausedSkipsMoveThePictureRevealAndKeepCountdownCuesHidden() throws {
        XCUIDevice.shared.orientation = .portrait
        let app = makeApp()
        app.launchArguments += ["-reduceCelebrationMotion", "YES"]
        app.configureTestClock(steps: ["45"])
        app.launch()
        let remaining = app.staticTexts["Remaining time"]
        let skipAhead = app.buttons["Skip ahead 10 seconds"]
        let skipBack = app.buttons["Skip back 10 seconds"]
        let whiteNumeralThreshold = 250
        app.buttons["1 min"].tap()
        app.buttons["Start"].tap()
        let cover = try scene(in: app).quadrants[0]
        app.advanceTestClock("45")
        app.buttons["Pause"].tap()
        XCTAssertEqual(remaining.value as? String, "15 seconds")
        XCTAssertTrue(try scene(in: app).quadrants[3].isClose(to: cover))

        skipAhead.tap()
        XCTAssertEqual(remaining.value as? String, "5 seconds")
        XCTAssertFalse(try scene(in: app).quadrants[3].isClose(to: cover))
        XCTAssertLessThan(try cueBrightness(in: app), whiteNumeralThreshold)

        skipBack.tap()
        XCTAssertEqual(remaining.value as? String, "15 seconds")
        XCTAssertTrue(try scene(in: app).quadrants[3].isClose(to: cover))

        skipAhead.tap()
        XCTAssertLessThan(try cueBrightness(in: app), whiteNumeralThreshold)
        app.buttons["Resume"].tap()
        XCTAssertEqual(remaining.value as? String, "5 seconds")
        XCTAssertGreaterThan(try cueBrightness(in: app), whiteNumeralThreshold)
    }

    @MainActor
    private func cueBrightness(in app: XCUIApplication) throws -> Int {
        let portrait = app.images["Puppy"].frame
        let screenshot = try Screenshot(XCUIScreen.main.screenshot(), appFrame: app.frame)
        let columns = stride(from: 0.35, through: 0.48, by: 0.01)
        let rows = stride(from: 0.35, through: 0.65, by: 0.01)
        return columns.flatMap { column in
            rows.map { row in
                let pixel = screenshot.pixel(at: CGPoint(
                    x: portrait.minX + portrait.width * column,
                    y: portrait.minY + portrait.height * row
                ))
                return min(pixel.red, pixel.green, pixel.blue)
            }
        }.max() ?? 0
    }

    @MainActor
    private func waitForLandscape(in app: XCUIApplication) {
        let deadline = Date().addingTimeInterval(3)
        var previousPortrait = CGRect.null
        var stableSamples = 0
        while Date() < deadline {
            let screen = app.frame
            let portrait = app.images["Puppy"].frame
            if screen.width > screen.height, portrait.width > 0,
               abs(portrait.width - portrait.height) < 1, portrait == previousPortrait {
                stableSamples += 1
                if stableSamples == 3 { return }
            } else {
                stableSamples = 0
            }
            previousPortrait = portrait
            RunLoop.current.run(until: Date().addingTimeInterval(0.15))
        }
        XCTFail("The circular portrait did not settle in landscape")
    }

    @MainActor
    private func makeApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = [
            "-UITestPreferencesSuite", "PictureReveal-\(UUID().uuidString)"
        ]
        return app
    }

    @MainActor
    private func scene(in app: XCUIApplication) throws -> Scene {
        let portrait = app.images["Puppy"].frame
        XCTAssertGreaterThan(portrait.width, 0)
        XCTAssertEqual(portrait.width, portrait.height, accuracy: 1)
        let screenshot = try Screenshot(XCUIScreen.main.screenshot(), appFrame: app.frame)
        let quadrants = [
            CGPoint(x: 0.72, y: 0.28),
            CGPoint(x: 0.72, y: 0.72),
            CGPoint(x: 0.28, y: 0.72),
            CGPoint(x: 0.28, y: 0.28)
        ].map { point in
            screenshot.pixel(at: CGPoint(
                x: portrait.minX + portrait.width * point.x,
                y: portrait.minY + portrait.height * point.y
            ))
        }

        return Scene(
            quadrants: quadrants,
            backdrop: screenshot.pixel(at: CGPoint(x: app.frame.minX + 10, y: portrait.midY))
        )
    }
}

private struct Scene {
    let quadrants: [Pixel]
    let backdrop: Pixel
}

private struct Pixel: Equatable {
    let red: Int
    let green: Int
    let blue: Int

    func isClose(to other: Pixel) -> Bool {
        max(abs(red - other.red), abs(green - other.green), abs(blue - other.blue)) <= 8
    }
}

private struct Screenshot {
    let pixels: [UInt8]
    let width: Int
    let height: Int
    let appFrame: CGRect

    init(_ screenshot: XCUIScreenshot, appFrame: CGRect) throws {
        let captured = screenshot.image
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let rendered = UIGraphicsImageRenderer(size: captured.size, format: format).image { _ in
            captured.draw(in: CGRect(origin: .zero, size: captured.size))
        }
        let image = try XCTUnwrap(rendered.cgImage)
        let width = image.width
        let height = image.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        try pixels.withUnsafeMutableBytes { bytes in
            let context = try XCTUnwrap(CGContext(
                data: bytes.baseAddress, width: width, height: height, bitsPerComponent: 8,
                bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ))
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        self.pixels = pixels
        self.width = width
        self.height = height
        self.appFrame = appFrame
    }

    func pixel(at point: CGPoint) -> Pixel {
        let x = min(width - 1, max(0, Int((point.x - appFrame.minX) / appFrame.width * CGFloat(width))))
        let y = min(height - 1, max(0, Int((point.y - appFrame.minY) / appFrame.height * CGFloat(height))))
        let index = (y * width + x) * 4
        return Pixel(red: Int(pixels[index]), green: Int(pixels[index + 1]), blue: Int(pixels[index + 2]))
    }
}
