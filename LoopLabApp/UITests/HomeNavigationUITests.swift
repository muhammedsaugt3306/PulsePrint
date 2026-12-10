import XCTest

final class HomeNavigationUITests: XCTestCase {
    private let fixtureLoopID = "A17E2B8C-3D41-4E67-9A12-6C5D4F3B2A10"

    @MainActor
    func testHomeDisplaysEmptyStateAndNewJamOpensSoundKit() {
        let app = XCUIApplication()
        launchFresh(app)
        assertFixtureMode(app, expected: "empty")

        XCTAssertTrue(app.staticTexts["Make a new loop"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Your first loop will live here."].waitForExistence(timeout: 5))
        captureScreenshot(of: app, named: "Home-empty-library")

        let newJamButton = app.buttons["home.newJam"]
        XCTAssertTrue(newJamButton.waitForExistence(timeout: 5))
        newJamButton.tap()

        XCTAssertTrue(app.staticTexts["Choose the sound palette for your next jam."].waitForExistence(timeout: 5))
    }

    @MainActor
    func testPopulatedLibraryOpensTheSelectedSavedLoop() {
        let app = XCUIApplication()
        launchFresh(app, fixtureMode: "populated")
        assertFixtureMode(app, expected: "populated")

        let loopRow = app.buttons["home.loop.\(fixtureLoopID)"]
        let homeBrand = app.descendants(matching: .any)
            .matching(identifier: "home.brand")
            .firstMatch
        XCTAssertTrue(
            loopRow.waitForExistence(timeout: 10),
            "Expected the populated fixture row. Home state: \(homeBrand.value ?? "missing"); accessibility tree:\n\(app.debugDescription)"
        )
        captureScreenshot(of: app, named: "Home-populated-library")

        loopRow.tap()

        let selectedLoopMessage = app.staticTexts[
            "yourLoop.message.\(fixtureLoopID)"
        ]
        XCTAssertTrue(selectedLoopMessage.waitForExistence(timeout: 5))
        XCTAssertTrue(
            app.navigationBars["Your Loop"].waitForExistence(timeout: 5)
        )
    }

    @MainActor
    func testLibraryFailureShowsRetryAndRecovers() {
        let app = XCUIApplication()
        launchFresh(app, fixtureMode: "retry")
        assertFixtureMode(app, expected: "retry")

        XCTAssertTrue(
            app.staticTexts["Your loops couldn't be loaded. Try again."]
                .waitForExistence(timeout: 5),
            "Expected the retry fixture error state. Home accessibility tree:\n\(app.debugDescription)"
        )
        captureScreenshot(of: app, named: "Home-library-error")

        let retryButton = app.buttons["home.retryLibrary"]
        XCTAssertTrue(retryButton.waitForExistence(timeout: 5))
        retryButton.tap()

        let recoveredLoop = app.buttons["home.loop.\(fixtureLoopID)"]
        let homeBrand = app.descendants(matching: .any)
            .matching(identifier: "home.brand")
            .firstMatch
        XCTAssertTrue(
            recoveredLoop.waitForExistence(timeout: 5),
            "The retry button was tapped but the saved loop did not appear. Home state: \(homeBrand.value ?? "missing"); accessibility tree:\n\(app.debugDescription)"
        )
        captureScreenshot(of: app, named: "Home-library-recovered")
    }

    @MainActor
    func testSettingsAndControlGuideHaveRealNavigationActions() {
        let app = XCUIApplication()
        launchFresh(app)
        assertFixtureMode(app, expected: "empty")

        let settingsButton = app.buttons["home.settings"]
        XCTAssertTrue(settingsButton.waitForExistence(timeout: 5))
        settingsButton.tap()
        XCTAssertTrue(app.staticTexts["Camera consent, privacy information and app preferences will be added in their own implementation slice."].waitForExistence(timeout: 5))

        app.navigationBars.buttons.element(boundBy: 0).tap()

        let guideButton = app.buttons["home.controlGuide"]
        XCTAssertTrue(guideButton.waitForExistence(timeout: 5))
        guideButton.tap()
        XCTAssertTrue(app.staticTexts["Learn how pulse, breathing, LIFT, SPARK and touch can shape a loop."].waitForExistence(timeout: 5))
    }

    @MainActor
    private func launchFresh(
        _ app: XCUIApplication,
        fixtureMode: String? = nil
    ) {
        if app.state == .runningForeground
            || app.state == .runningBackground
            || app.state == .runningBackgroundSuspended {
            app.terminate()
        }

        if let fixtureMode {
            app.launchArguments = [
                "-LOOPLAB_UI_TEST_MODE",
                fixtureMode
            ]
            app.launchEnvironment["LOOPLAB_UI_TEST_MODE"] = fixtureMode
        }

        app.launch()
    }

    @MainActor
    private func assertFixtureMode(
        _ app: XCUIApplication,
        expected: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let brand = app.descendants(matching: .any)
            .matching(identifier: "home.brand")
            .firstMatch
        guard brand.waitForExistence(timeout: 5) else {
            XCTFail("Home brand marker missing; the DEBUG fixture marker may not be in the app accessibility tree.", file: file, line: line)
            return
        }
        XCTAssertEqual(
            brand.value as? String,
            "Fixture mode: \(expected)",
            "The app process did not receive the expected UI-test fixture mode.",
            file: file,
            line: line
        )
    }

    @MainActor
    private func captureScreenshot(of app: XCUIApplication, named name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
