import XCTest

@MainActor
final class HomeScreenUITests: XCTestCase {
    private let fixtureLoopIdentifier = "home.savedLoop.7A7F2B14-0F6A-4B2C-9F8A-1C2D3E4F5A60"

    private func launch(arguments: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing"] + arguments
        app.launch()
        return app
    }

    func testFirstLaunchShowsHonestEmptyLibraryAndNewJam() {
        let app = launch()

        XCTAssertTrue(app.staticTexts["Make a new loop"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["home.newJam"].exists)
        XCTAssertTrue(app.staticTexts["Your first loop will live here."].exists)
        XCTAssertFalse(app.staticTexts["Evening Groove"].exists)
    }

    func testNewJamOpensSoundKitAndBackReturnsToHome() {
        let app = launch()

        let newJamButton = app.buttons["home.newJam"]
        XCTAssertTrue(newJamButton.waitForExistence(timeout: 5))
        newJamButton.tap()

        XCTAssertTrue(app.navigationBars["Sound Kit"].waitForExistence(timeout: 5))
        app.navigationBars.buttons.firstMatch.tap()

        XCTAssertTrue(app.buttons["home.newJam"].waitForExistence(timeout: 5))
    }

    func testSettingsAndControlGuideOpenAndReturn() {
        let app = launch()

        let settingsButton = app.buttons["home.settings"]
        XCTAssertTrue(settingsButton.waitForExistence(timeout: 5))
        settingsButton.tap()
        XCTAssertTrue(app.navigationBars["Settings & Privacy"].waitForExistence(timeout: 5))
        app.navigationBars.buttons.firstMatch.tap()

        let guideButton = app.buttons["home.controlGuide"]
        XCTAssertTrue(guideButton.waitForExistence(timeout: 5))
        guideButton.tap()
        XCTAssertTrue(app.navigationBars["Control Guide"].waitForExistence(timeout: 5))
        app.navigationBars.buttons.firstMatch.tap()

        XCTAssertTrue(app.buttons["home.newJam"].waitForExistence(timeout: 5))
    }

    func testSavedLoopOpensItsRouteWithoutRequestingCameraAccess() {
        let app = launch(arguments: ["--library-populated"])

        let savedLoop = app.buttons[fixtureLoopIdentifier]
        XCTAssertTrue(savedLoop.waitForExistence(timeout: 5))
        savedLoop.tap()

        XCTAssertTrue(app.navigationBars["Your Loop"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.alerts.count, 0)
        XCTAssertTrue(app.staticTexts["Saved-loop playback and editing will be added in a later milestone. Opening a saved loop does not start the camera."].exists)
    }

    func testLibraryRetryRecoversAfterAnInitialReadFailure() {
        let app = launch(arguments: ["--library-fail-once"])

        XCTAssertTrue(app.staticTexts["Your loops couldn't be loaded."].waitForExistence(timeout: 5))
        let retryButton = app.buttons["home.retryLibrary"]
        XCTAssertTrue(retryButton.exists)
        retryButton.tap()

        XCTAssertTrue(app.buttons[fixtureLoopIdentifier].waitForExistence(timeout: 5))
    }

    func testReturningFromChildRoutePreservesLoadedLibrarySnapshot() {
        let app = launch(arguments: ["--library-fail-after-first-load"])

        let savedLoop = app.buttons[fixtureLoopIdentifier]
        XCTAssertTrue(savedLoop.waitForExistence(timeout: 5))

        app.buttons["home.controlGuide"].tap()
        XCTAssertTrue(app.navigationBars["Control Guide"].waitForExistence(timeout: 5))
        app.navigationBars.buttons.firstMatch.tap()

        XCTAssertTrue(app.buttons[fixtureLoopIdentifier].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["Your loops couldn't be loaded."].exists)
    }

    func testHomeEmptyStatePassesAccessibilityAudit() throws {
        let app = launch()

        XCTAssertTrue(app.staticTexts["Make a new loop"].waitForExistence(timeout: 5))
        try app.performAccessibilityAudit()
    }

    func testHomeErrorStatePassesAccessibilityAudit() throws {
        let app = launch(arguments: ["--library-fail-once"])

        XCTAssertTrue(app.staticTexts["Your loops couldn't be loaded."].waitForExistence(timeout: 5))
        let retryButton = app.buttons["home.retryLibrary"]
        XCTAssertTrue(retryButton.waitForExistence(timeout: 5))
        XCTAssertTrue(retryButton.isHittable)
        XCTAssertGreaterThanOrEqual(retryButton.frame.width, 44)
        XCTAssertGreaterThanOrEqual(retryButton.frame.height, 44)
        try app.performAccessibilityAudit()
    }

    func testHomePopulatedStatePassesAccessibilityAudit() throws {
        let app = launch(arguments: ["--library-populated"])

        XCTAssertTrue(app.buttons[fixtureLoopIdentifier].waitForExistence(timeout: 5))
        try app.performAccessibilityAudit()
    }

    func testHomeDarkAppearancePassesAccessibilityAudit() throws {
        let app = launch(arguments: [
            "-uiUserInterfaceStyle",
            "Dark",
            "--library-populated"
        ])

        XCTAssertTrue(app.buttons[fixtureLoopIdentifier].waitForExistence(timeout: 5))
        try app.performAccessibilityAudit()
    }

    func testHomeRemainsUsableAtLargestDynamicType() {
        let app = launch(arguments: [
            "-UIPreferredContentSizeCategoryName",
            "UICTContentSizeCategoryAccessibilityXXXL"
        ])

        XCTAssertTrue(app.staticTexts["Make a new loop"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["home.newJam"].isHittable)

        let scrollView = app.scrollViews.firstMatch
        XCTAssertTrue(scrollView.exists)
        scrollView.swipeUp()

        let controlGuide = app.buttons["home.controlGuide"]
        XCTAssertTrue(controlGuide.waitForExistence(timeout: 5))
        XCTAssertTrue(controlGuide.isHittable)
    }
}
