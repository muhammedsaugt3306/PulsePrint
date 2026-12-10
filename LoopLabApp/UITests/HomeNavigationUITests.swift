import XCTest

final class HomeNavigationUITests: XCTestCase {
    @MainActor
    func testHomeDisplaysEmptyStateAndNewJamOpensSoundKit() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["Make a new loop"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Your first loop will live here."].waitForExistence(timeout: 5))

        let newJamButton = app.buttons["home.newJam"]
        XCTAssertTrue(newJamButton.waitForExistence(timeout: 5))
        newJamButton.tap()

        XCTAssertTrue(app.staticTexts["Choose the sound palette for your next jam."].waitForExistence(timeout: 5))
    }

    @MainActor
    func testSettingsAndControlGuideHaveRealNavigationActions() {
        let app = XCUIApplication()
        app.launch()

        let settingsButton = app.buttons["home.settings"]
        XCTAssertTrue(settingsButton.waitForExistence(timeout: 5))
        settingsButton.tap()
        XCTAssertTrue(app.staticTexts["Camera consent, privacy information and app preferences will be added in their own implementation slice."].waitForExistence(timeout: 5))

        app.navigationBars.buttons.element(boundBy: 0).tap()

        let guideButton = app.buttons["home.controlGuide"]
        XCTAssertTrue(guideButton.waitForExistence(timeout: 5))
        guideButton.tap()
        XCTAssertTrue(app.staticTexts["Learn how pulse, breathing, LIFT, SPARK and touch can shape a loop."].exists)
    }
}
