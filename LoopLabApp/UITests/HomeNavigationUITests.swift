import XCTest

final class HomeNavigationUITests: XCTestCase {
    private let fixtureLoopID = "A17E2B8C-3D41-4E67-9A12-6C5D4F3B2A10"

    @MainActor
    func testHomeDisplaysEmptyStateAndNewJamOpensSoundKit() {
        let app = XCUIApplication()
        launchFresh(app)

        XCTAssertTrue(app.staticTexts["Make a new loop"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Your first loop will live here."].waitForExistence(timeout: 5))
        captureScreenshot(of: app, named: "Home-empty-library")

        let settingsButton = app.buttons["home.settings"]
        XCTAssertTrue(settingsButton.waitForExistence(timeout: 5))
        XCTAssertEqual(settingsButton.label, "Settings & Privacy")
        assertMinimumHitTarget(settingsButton)

        let newJamButton = app.buttons["home.newJam"]
        XCTAssertTrue(newJamButton.waitForExistence(timeout: 5))
        XCTAssertEqual(newJamButton.label, "New Jam")
        assertMinimumHitTarget(newJamButton)
        newJamButton.tap()

        XCTAssertTrue(app.staticTexts["Choose your sound"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["soundKit.option.afroGroove"].exists)
        XCTAssertTrue(app.staticTexts["A rhythm-led palette built around percussion, bass and keys."].exists)
        XCTAssertFalse(app.buttons["soundKit.continue"].isEnabled)
    }

    @MainActor
    func testPopulatedLibraryOpensTheSelectedSavedLoop() {
        let app = XCUIApplication()
        launchFresh(app, fixtureMode: "populated")

        let loopRow = app.buttons["home.loop.\(fixtureLoopID)"]
        XCTAssertTrue(
            loopRow.waitForExistence(timeout: 10),
            "Expected the populated fixture row to be exposed as a native Button. "
        )
        XCTAssertTrue(loopRow.isHittable, "The saved-loop row should be visible and tappable.")
        XCTAssertTrue(loopRow.label.hasPrefix("First Loop, Afro Groove, 0:20"))
        assertMinimumHitTarget(loopRow)
        captureScreenshot(of: app, named: "Home-populated-library")

        loopRow.tap()

        XCTAssertTrue(app.navigationBars["Your Loop"].waitForExistence(timeout: 5))
        let loopTitle = app.staticTexts["yourLoop.title.\(fixtureLoopID)"]
        XCTAssertTrue(loopTitle.waitForExistence(timeout: 5))
        XCTAssertEqual(loopTitle.label, "First Loop")
        XCTAssertEqual(app.staticTexts["yourLoop.kit"].label, "Afro Groove")
        XCTAssertEqual(app.staticTexts["yourLoop.duration"].label, "0:20")
        XCTAssertTrue(app.staticTexts["yourLoop.arrangementUnavailable"].exists)
        XCTAssertTrue(app.staticTexts["yourLoop.capabilitiesUnavailable"].exists)
        XCTAssertEqual(
            app.staticTexts["yourLoop.cameraStatus"].label,
            "Viewing a saved loop does not start camera sensing."
        )
        XCTAssertFalse(app.buttons["yourLoop.replay"].exists)
        XCTAssertFalse(app.buttons["yourLoop.edit"].exists)
        XCTAssertFalse(app.buttons["yourLoop.remix"].exists)
        XCTAssertFalse(app.buttons["yourLoop.share"].exists)
        XCTAssertFalse(app.navigationBars["Camera Consent & Positioning"].exists)
        captureScreenshot(of: app, named: "YourLoop-saved-metadata")

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.buttons["home.loop.\(fixtureLoopID)"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Make a new loop"].exists)
    }

    @MainActor
    func testSavedLoopDetailFailureCanRetryWithoutLosingTheSelectedLoop() {
        let app = XCUIApplication()
        launchFresh(app, fixtureMode: "saved-loop-retry")

        let loopRow = app.buttons["home.loop.\(fixtureLoopID)"]
        XCTAssertTrue(loopRow.waitForExistence(timeout: 10))
        loopRow.tap()

        let error = app.staticTexts["yourLoop.error"]
        XCTAssertTrue(error.waitForExistence(timeout: 5))
        let retry = app.buttons["yourLoop.retry"]
        XCTAssertTrue(retry.waitForExistence(timeout: 5))
        XCTAssertEqual(retry.label, "Try again")
        assertMinimumHitTarget(retry)
        captureScreenshot(of: app, named: "YourLoop-load-error")

        retry.tap()
        XCTAssertTrue(
            app.staticTexts["yourLoop.title.\(fixtureLoopID)"].waitForExistence(timeout: 5)
        )
        XCTAssertEqual(app.staticTexts["yourLoop.kit"].label, "Afro Groove")
    }

    @MainActor
    func testYourLoopPassesAccessibilityAuditAtAX3() throws {
        let app = XCUIApplication()
        launchFresh(
            app,
            fixtureMode: "populated",
            additionalArguments: [
                "-UIPreferredContentSizeCategoryName",
                "UICTContentSizeCategoryAccessibilityXXXL"
            ]
        )

        let loopRow = app.buttons["home.loop.\(fixtureLoopID)"]
        XCTAssertTrue(loopRow.waitForExistence(timeout: 10))
        loopRow.tap()

        let title = app.staticTexts["yourLoop.title.\(fixtureLoopID)"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertTrue(title.isHittable, "Your Loop title must be visible before contrast is audited.")

        let scrollView = app.scrollViews["yourLoop.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))

        let kit = app.staticTexts["yourLoop.kit"]
        XCTAssertTrue(kit.waitForExistence(timeout: 5))
        XCTAssertTrue(kit.isHittable, "Your Loop kit must be visible in the initial AX3 viewport.")
        try assertAccessibilityAudit(app)

        let arrangementHeading = app.staticTexts["yourLoop.arrangementHeading"]
        let arrangementExplanation = app.staticTexts["yourLoop.arrangementUnavailable"]
        XCTAssertTrue(arrangementHeading.waitForExistence(timeout: 5))
        XCTAssertTrue(arrangementExplanation.waitForExistence(timeout: 5))
        XCTAssertTrue(
            positionSectionForIsolatedAudit(
                heading: arrangementHeading,
                body: arrangementExplanation,
                in: scrollView,
                hiding: [title, kit],
                attempts: 14
            ),
            "Arrangement heading and explanation must be fully visible together before contrast is audited. heading=\(arrangementHeading.frame) explanation=\(arrangementExplanation.frame) scroll=\(scrollView.frame)"
        )
        captureScreenshot(of: app, named: "YourLoop-accessibility-xxxl")
        try assertAccessibilityAudit(app)

        let playbackHeading = app.staticTexts["yourLoop.playbackHeading"]
        let playbackExplanation = app.staticTexts["yourLoop.capabilitiesUnavailable"]
        XCTAssertTrue(playbackHeading.waitForExistence(timeout: 5))
        XCTAssertTrue(playbackExplanation.waitForExistence(timeout: 5))
        XCTAssertTrue(
            positionSectionForIsolatedAudit(
                heading: playbackHeading,
                body: playbackExplanation,
                in: scrollView,
                hiding: [arrangementHeading, arrangementExplanation],
                attempts: 14
            ),
            "Playback heading and explanation must be fully visible together before contrast is audited. heading=\(playbackHeading.frame) explanation=\(playbackExplanation.frame) scroll=\(scrollView.frame)"
        )
        try assertAccessibilityAudit(app)

        let cameraHeading = app.staticTexts["yourLoop.cameraHeading"]
        let cameraStatus = app.staticTexts["yourLoop.cameraStatus"]
        XCTAssertTrue(cameraHeading.waitForExistence(timeout: 5))
        XCTAssertTrue(cameraStatus.waitForExistence(timeout: 5))
        XCTAssertTrue(
            positionSectionForIsolatedAudit(
                heading: cameraHeading,
                body: cameraStatus,
                in: scrollView,
                hiding: [playbackHeading, playbackExplanation],
                attempts: 14
            ),
            "Camera heading and explanation must be fully visible together before contrast is audited. heading=\(cameraHeading.frame) explanation=\(cameraStatus.frame) scroll=\(scrollView.frame)"
        )
        try assertAccessibilityAudit(app)
    }

    @MainActor
    func testYourLoopPassesAccessibilityAuditAtAX3InDarkAppearance() throws {
        let app = XCUIApplication()
        launchFresh(
            app,
            appearance: .dark,
            fixtureMode: "populated",
            additionalArguments: [
                "-UIPreferredContentSizeCategoryName",
                "UICTContentSizeCategoryAccessibilityXXXL"
            ]
        )

        let loopRow = app.buttons["home.loop.\(fixtureLoopID)"]
        XCTAssertTrue(loopRow.waitForExistence(timeout: 10))
        loopRow.tap()

        let title = app.staticTexts["yourLoop.title.\(fixtureLoopID)"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertTrue(title.isHittable, "Your Loop title must be visible before contrast is audited.")

        let scrollView = app.scrollViews["yourLoop.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))

        let kit = app.staticTexts["yourLoop.kit"]
        XCTAssertTrue(kit.waitForExistence(timeout: 5))
        XCTAssertTrue(kit.isHittable, "Your Loop kit must be visible in the initial AX3 viewport.")
        try assertAccessibilityAudit(app)

        let arrangementHeading = app.staticTexts["yourLoop.arrangementHeading"]
        let arrangementExplanation = app.staticTexts["yourLoop.arrangementUnavailable"]
        XCTAssertTrue(arrangementHeading.waitForExistence(timeout: 5))
        XCTAssertTrue(arrangementExplanation.waitForExistence(timeout: 5))
        XCTAssertTrue(
            positionSectionForIsolatedAudit(
                heading: arrangementHeading,
                body: arrangementExplanation,
                in: scrollView,
                hiding: [title, kit],
                attempts: 14
            ),
            "Arrangement heading and explanation must be fully visible together before contrast is audited. heading=\(arrangementHeading.frame) explanation=\(arrangementExplanation.frame) scroll=\(scrollView.frame)"
        )
        captureScreenshot(of: app, named: "YourLoop-accessibility-xxxl-dark")
        try assertAccessibilityAudit(app)

        let playbackHeading = app.staticTexts["yourLoop.playbackHeading"]
        let playbackExplanation = app.staticTexts["yourLoop.capabilitiesUnavailable"]
        XCTAssertTrue(playbackHeading.waitForExistence(timeout: 5))
        XCTAssertTrue(playbackExplanation.waitForExistence(timeout: 5))
        XCTAssertTrue(
            positionSectionForIsolatedAudit(
                heading: playbackHeading,
                body: playbackExplanation,
                in: scrollView,
                hiding: [arrangementHeading, arrangementExplanation],
                attempts: 14
            ),
            "Playback heading and explanation must be fully visible together before contrast is audited. heading=\(playbackHeading.frame) explanation=\(playbackExplanation.frame) scroll=\(scrollView.frame)"
        )
        try assertAccessibilityAudit(app)

        let cameraHeading = app.staticTexts["yourLoop.cameraHeading"]
        let cameraStatus = app.staticTexts["yourLoop.cameraStatus"]
        XCTAssertTrue(cameraHeading.waitForExistence(timeout: 5))
        XCTAssertTrue(cameraStatus.waitForExistence(timeout: 5))
        XCTAssertTrue(
            positionSectionForIsolatedAudit(
                heading: cameraHeading,
                body: cameraStatus,
                in: scrollView,
                hiding: [playbackHeading, playbackExplanation],
                attempts: 14
            ),
            "Camera heading and explanation must be fully visible together before contrast is audited. heading=\(cameraHeading.frame) explanation=\(cameraStatus.frame) scroll=\(scrollView.frame)"
        )
        try assertAccessibilityAudit(app)
    }

    @MainActor
    func testSoundKitSelectionContinueAndBackPreserveTheSameKit() {
        let app = XCUIApplication()
        launchFresh(app)

        app.buttons["home.newJam"].tap()
        XCTAssertTrue(app.staticTexts["Choose your sound"].waitForExistence(timeout: 5))

        let kitOption = app.buttons["soundKit.option.afroGroove"]
        XCTAssertTrue(kitOption.waitForExistence(timeout: 5))
        let continueButton = app.buttons["soundKit.continue"]
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5))
        XCTAssertFalse(continueButton.isEnabled, "Continue must wait for an explicit kit selection.")
        XCTAssertEqual(kitOption.label, "Afro Groove")
        XCTAssertTrue(app.staticTexts["A rhythm-led palette built around percussion, bass and keys."].exists)
        assertMinimumHitTarget(kitOption)

        kitOption.tap()
        XCTAssertEqual(kitOption.value as? String, "Selected")
        XCTAssertTrue(continueButton.isEnabled)
        assertMinimumHitTarget(continueButton)
        captureScreenshot(of: app, named: "SoundKit-selected")

        continueButton.tap()
        XCTAssertTrue(
            app.navigationBars["Camera Consent & Positioning"].waitForExistence(timeout: 5)
        )
        let selectedKit = app.staticTexts["Afro Groove"]
        XCTAssertTrue(selectedKit.waitForExistence(timeout: 5))
        XCTAssertEqual(selectedKit.label, "Afro Groove")
        XCTAssertTrue(app.staticTexts["Camera access has not started."].exists)

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(kitOption.waitForExistence(timeout: 5))
        XCTAssertEqual(kitOption.value as? String, "Selected")
        captureScreenshot(of: app, named: "SoundKit-restored")

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.staticTexts["Make a new loop"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testSoundKitPassesAppleAccessibilityAudit() throws {
        let app = XCUIApplication()
        launchFresh(app)
        app.buttons["home.newJam"].tap()

        XCTAssertTrue(app.staticTexts["Choose your sound"].waitForExistence(timeout: 5))
        try assertAccessibilityAudit(app)

        app.buttons["soundKit.option.afroGroove"].tap()
        try assertAccessibilityAudit(app)

        app.scrollViews.firstMatch.swipeUp()
        XCTAssertTrue(app.staticTexts["Drums / percussion"].exists)
        XCTAssertTrue(app.staticTexts["Bass"].exists)
        XCTAssertTrue(app.staticTexts["Keys / melody"].exists)
        try assertAccessibilityAudit(app)
    }

    @MainActor
    func testSoundKitPassesAppleAccessibilityAuditInDarkAppearance() throws {
        let app = XCUIApplication()
        launchFresh(app, appearance: .dark)
        app.buttons["home.newJam"].tap()

        XCTAssertTrue(app.staticTexts["Choose your sound"].waitForExistence(timeout: 5))
        try assertAccessibilityAudit(app)

        app.buttons["soundKit.option.afroGroove"].tap()
        try assertAccessibilityAudit(app)

        app.scrollViews.firstMatch.swipeUp()
        XCTAssertTrue(app.staticTexts["Drums / percussion"].exists)
        XCTAssertTrue(app.staticTexts["Bass"].exists)
        XCTAssertTrue(app.staticTexts["Keys / melody"].exists)
        try assertAccessibilityAudit(app)
    }

    @MainActor
    func testSoundKitSupportsAccessibilityTextSizeAndTouchTargets() {
        let app = XCUIApplication()
        launchFresh(
            app,
            additionalArguments: [
                "-UIPreferredContentSizeCategoryName",
                "UICTContentSizeCategoryAccessibilityXXXL"
            ]
        )

        app.buttons["home.newJam"].tap()
        let kitOption = app.buttons["soundKit.option.afroGroove"]
        XCTAssertTrue(kitOption.waitForExistence(timeout: 5))
        let scrollView = app.scrollViews["soundKit.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))
        let continueButton = app.buttons["soundKit.continue"]
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5))

        XCTAssertTrue(
            positionForUnobstructedTap(
                kitOption,
                in: scrollView,
                above: continueButton,
                attempts: 4
            ),
            "Afro Groove must be fully visible above the fixed Continue footer before tapping."
        )
        XCTAssertTrue(kitOption.isHittable)
        assertMinimumHitTarget(kitOption)
        captureScreenshot(of: app, named: "SoundKit-accessibility-xxxl")

        print(
            "SOUND_KIT_AX3_TAP_GEOMETRY|kit=\(kitOption.frame)|scroll=\(scrollView.frame)|footer=\(continueButton.frame)"
        )
        kitOption.tap()

        let selectedKitOption = app.buttons["soundKit.option.afroGroove"]
        XCTAssertTrue(
            waitForAccessibilityValue(
                "Selected",
                on: selectedKitOption,
                timeout: 3
            ),
            "Afro Groove should become selected after the tap."
        )

        XCTAssertTrue(
            waitForEnabledState(on: continueButton, timeout: 3),
            "Continue should enable after the selected-kit state reaches the UI process."
        )
        XCTAssertTrue(continueButton.isHittable)
        assertMinimumHitTarget(continueButton)
    }

    @MainActor
    func testReadinessProductionShellIsTruthfulAndBlocked() {
        let app = XCUIApplication()
        launchFresh(app)
        openReadiness(in: app)

        let scrollView = app.scrollViews["readiness.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))
        XCTAssertTrue(
            app.staticTexts["Before camera sensing starts"].waitForExistence(timeout: 5)
        )
        captureScreenshot(of: app, named: "Readiness-integration-pending")

        let cameraNotStarted = app.staticTexts["Camera access has not started."]
        for _ in 0..<4 where !cameraNotStarted.isHittable {
            scrollView.swipeUp()
        }
        XCTAssertTrue(cameraNotStarted.isHittable)

        let integrationPending = app.staticTexts["readiness.integrationPending"]
        for _ in 0..<5 where !integrationPending.isHittable {
            scrollView.swipeUp()
        }
        XCTAssertTrue(integrationPending.isHittable)
        XCTAssertFalse(app.staticTexts["readiness.fixtureNotice"].exists)

        let continueButton = app.buttons["readiness.continue"]
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5))
        XCTAssertFalse(continueButton.isEnabled)
        assertMinimumHitTarget(continueButton)
    }

    @MainActor
    func testReadinessReadyFixtureCanContinueThroughTestOnlyNavigation() {
        let app = XCUIApplication()
        launchFresh(app, fixtureMode: "readiness-ready")
        openReadiness(in: app)

        let scrollView = app.scrollViews["readiness.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))
        let fixtureNotice = app.staticTexts["readiness.fixtureNotice"]
        for _ in 0..<6 where !fixtureNotice.isHittable {
            scrollView.swipeUp()
        }
        XCTAssertTrue(fixtureNotice.waitForExistence(timeout: 5))
        XCTAssertTrue(fixtureNotice.isHittable)

        let continueButton = app.buttons["readiness.continue"]
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5))
        XCTAssertTrue(continueButton.isEnabled)
        assertMinimumHitTarget(continueButton)
        continueButton.tap()

        XCTAssertTrue(app.navigationBars["Live Jam"].waitForExistence(timeout: 5))
        let selectedKit = app.staticTexts["liveJam.selectedKit"]
        XCTAssertTrue(selectedKit.waitForExistence(timeout: 5))
        XCTAssertEqual(selectedKit.label, "Afro Groove")
        XCTAssertEqual(app.staticTexts["liveJam.audioStatus"].label, "Not connected")
        XCTAssertEqual(app.staticTexts["liveJam.cameraStatus"].label, "Not connected")
        XCTAssertFalse(
            app.staticTexts["liveJam.kitSelected"].exists,
            "The selected kit is already presented in its own section; avoid redundant copy."
        )
        XCTAssertEqual(
            app.staticTexts["liveJam.title"].label,
            "Live Jam is not active yet"
        )
        XCTAssertFalse(app.buttons["liveJam.play"].exists)
        XCTAssertFalse(app.buttons["liveJam.pause"].exists)
        XCTAssertFalse(app.buttons["liveJam.finish"].exists)

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(
            app.staticTexts["Before camera sensing starts"].waitForExistence(timeout: 5)
        )
        XCTAssertEqual(app.staticTexts["readiness.selectedKit"].label, "Afro Groove")
    }

    @MainActor
    func testLiveJamPassesAccessibilityAuditAtAX3() throws {
        let app = XCUIApplication()
        launchFresh(
            app,
            fixtureMode: "readiness-ready",
            additionalArguments: [
                "-UIPreferredContentSizeCategoryName",
                "UICTContentSizeCategoryAccessibilityXXXL"
            ]
        )
        openReadiness(in: app)

        let continueButton = app.buttons["readiness.continue"]
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5))
        XCTAssertTrue(continueButton.isEnabled)
        continueButton.tap()

        let scrollView = app.scrollViews["liveJam.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))

        let title = app.staticTexts["liveJam.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertTrue(title.isHittable, "The Live Jam title must be visible before contrast is audited. frame=\(title.frame) scroll=\(scrollView.frame)")
        let selectedKitHeading = app.staticTexts["liveJam.selectedKitHeading"]
        XCTAssertTrue(selectedKitHeading.waitForExistence(timeout: 5))
        XCTAssertTrue(selectedKitHeading.isHittable, "Selected Kit heading must be visible before contrast is audited. frame=\(selectedKitHeading.frame) scroll=\(scrollView.frame)")
        XCTAssertTrue(app.staticTexts["liveJam.selectedKit"].exists)
        XCTAssertTrue(app.staticTexts["liveJam.audioStatus"].exists)
        XCTAssertTrue(app.staticTexts["liveJam.cameraStatus"].exists)
        print("LIVEJAM_A11Y_GEOMETRY|appearance=light|title=\(title.frame)|scroll=\(scrollView.frame)")
        captureScreenshot(of: app, named: "LiveJam-accessibility-xxxl")

        try assertAccessibilityAudit(app)
        let connectionHeading = app.staticTexts["liveJam.connectionHeading"]
        for _ in 0..<4 where !connectionHeading.isHittable {
            scrollView.swipeUp()
        }
        XCTAssertTrue(connectionHeading.isHittable, "Connection heading must be visible before contrast is audited. frame=\(connectionHeading.frame) scroll=\(scrollView.frame)")
        try assertAccessibilityAudit(app)
    }

    @MainActor
    func testLiveJamPassesAccessibilityAuditAtAX3InDarkAppearance() throws {
        let app = XCUIApplication()
        launchFresh(
            app,
            appearance: .dark,
            fixtureMode: "readiness-ready",
            additionalArguments: [
                "-UIPreferredContentSizeCategoryName",
                "UICTContentSizeCategoryAccessibilityXXXL"
            ]
        )
        openReadiness(in: app)

        let continueButton = app.buttons["readiness.continue"]
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5))
        XCTAssertTrue(continueButton.isEnabled)
        continueButton.tap()

        let scrollView = app.scrollViews["liveJam.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))

        let title = app.staticTexts["liveJam.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertTrue(title.isHittable, "The Live Jam title must be visible before contrast is audited. frame=\(title.frame) scroll=\(scrollView.frame)")
        let selectedKitHeading = app.staticTexts["liveJam.selectedKitHeading"]
        XCTAssertTrue(selectedKitHeading.waitForExistence(timeout: 5))
        XCTAssertTrue(selectedKitHeading.isHittable, "Selected Kit heading must be visible before contrast is audited. frame=\(selectedKitHeading.frame) scroll=\(scrollView.frame)")
        XCTAssertTrue(app.staticTexts["liveJam.selectedKit"].exists)
        XCTAssertTrue(app.staticTexts["liveJam.audioStatus"].exists)
        XCTAssertTrue(app.staticTexts["liveJam.cameraStatus"].exists)
        print("LIVEJAM_A11Y_GEOMETRY|appearance=dark|title=\(title.frame)|scroll=\(scrollView.frame)")
        captureScreenshot(of: app, named: "LiveJam-accessibility-xxxl-dark")

        try assertAccessibilityAudit(app)
        let connectionHeading = app.staticTexts["liveJam.connectionHeading"]
        for _ in 0..<4 where !connectionHeading.isHittable {
            scrollView.swipeUp()
        }
        XCTAssertTrue(connectionHeading.isHittable, "Connection heading must be visible before contrast is audited. frame=\(connectionHeading.frame) scroll=\(scrollView.frame)")
        try assertAccessibilityAudit(app)
    }

    @MainActor
    func testReadinessPassesAccessibilityAuditAtAX3() throws {
        let app = XCUIApplication()
        launchFresh(
            app,
            additionalArguments: [
                "-UIPreferredContentSizeCategoryName",
                "UICTContentSizeCategoryAccessibilityXXXL"
            ]
        )
        openReadiness(in: app)

        let scrollView = app.scrollViews["readiness.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))
        let introductionHeading = app.staticTexts["readiness.introductionHeading"]
        XCTAssertTrue(introductionHeading.waitForExistence(timeout: 5))
        XCTAssertTrue(
            waitForElementFullyVisible(introductionHeading, in: scrollView, timeout: 5),
            "Readiness must open at its introduction, not inherit the previous screen's scroll offset. heading=\(introductionHeading.frame) scroll=\(scrollView.frame)"
        )
        let introductionExplanation = app.staticTexts["readiness.introductionExplanation"]
        XCTAssertTrue(introductionExplanation.waitForExistence(timeout: 5))
        XCTAssertEqual(
            introductionExplanation.label,
            "Understand what the camera is for, then position yourself for a stable jam."
        )

        let continueButton = app.buttons["readiness.continue"]
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5))
        assertMinimumHitTarget(continueButton)
        XCTAssertLessThanOrEqual(
            scrollView.frame.maxY,
            continueButton.frame.minY + 1,
            "The Readiness scroll viewport must end above the fixed Continue footer at AX3."
        )

        let selectedKitHeading = app.staticTexts["readiness.selectedKitHeading"]
        let selectedKit = app.staticTexts["readiness.selectedKit"]
        XCTAssertTrue(selectedKitHeading.waitForExistence(timeout: 5))
        XCTAssertTrue(selectedKit.waitForExistence(timeout: 5))
        let cameraHeading = app.staticTexts["WHY THE CAMERA"]
        let positioningHeading = app.staticTexts["Keep the phone steady"]
        let currentStatus = app.staticTexts["CURRENT STATUS"]
        captureScreenshot(of: app, named: "Readiness-accessibility-xxxl")
        print("READINESS_A11Y_GEOMETRY|appearance=light|scroll=\(scrollView.frame)|footer=\(continueButton.frame)")
        try assertAccessibilityAudit(app)

        // AX3 can place the explanation below the initial viewport. Keep the
        // heading visible on entry, then let normal scrolling reveal the
        // explanation before its own strict contrast audit.
        XCTAssertTrue(
            positionSectionForIsolatedAudit(
                heading: introductionHeading,
                body: introductionExplanation,
                in: scrollView,
                hiding: [],
                attempts: 12
            ),
            "The Readiness introduction heading and explanation must be fully visible together before their AX3 audit. heading=\(introductionHeading.frame) explanation=\(introductionExplanation.frame) scroll=\(scrollView.frame)"
        )
        print("READINESS_A11Y_VISIBLE|appearance=light|section=introduction-explanation|frame=\(introductionExplanation.frame)|scroll=\(scrollView.frame)")
        try assertAccessibilityAudit(app)


        XCTAssertTrue(cameraHeading.waitForExistence(timeout: 5))
        XCTAssertTrue(
            positionElementForIsolatedAudit(
                cameraHeading,
                in: scrollView,
                hiding: [
                    introductionHeading,
                    introductionExplanation,
                    selectedKitHeading,
                    selectedKit
                ],
                attempts: 16
            ),
            "WHY THE CAMERA must be isolated from the already-audited introduction before contrast is audited. heading=\(cameraHeading.frame) intro=\(introductionExplanation.frame)"
        )
        print("READINESS_A11Y_VISIBLE|appearance=light|section=camera|frame=\(cameraHeading.frame)")
        try assertAccessibilityAudit(app)

        XCTAssertTrue(positioningHeading.waitForExistence(timeout: 5))
        XCTAssertTrue(
            positionElementForIsolatedAudit(
                positioningHeading,
                in: scrollView,
                hiding: [cameraHeading],
                attempts: 12
            ),
            "Positioning guidance must be isolated from the previous Camera section before its contrast is audited. positioning=\(positioningHeading.frame) camera=\(cameraHeading.frame)"
        )
        print("READINESS_A11Y_VISIBLE|appearance=light|section=positioning|frame=\(positioningHeading.frame)|intro=\(introductionHeading.frame)|scroll=\(scrollView.frame)")
        captureScreenshot(of: app, named: "Readiness-positioning-viewport-xxxl")
        try assertAccessibilityAudit(app)

        XCTAssertTrue(currentStatus.waitForExistence(timeout: 5))
        XCTAssertTrue(
            positionElementForIsolatedAudit(
                currentStatus,
                in: scrollView,
                hiding: [positioningHeading],
                attempts: 12
            ),
            "CURRENT STATUS must be isolated from the previous Positioning section before its contrast is audited. status=\(currentStatus.frame) positioning=\(positioningHeading.frame)"
        )
        print("READINESS_A11Y_VISIBLE|appearance=light|section=status|frame=\(currentStatus.frame)")
        try assertAccessibilityAudit(app)
    }

    @MainActor
    func testReadinessPassesAccessibilityAuditAtAX3InDarkAppearance() throws {
        let app = XCUIApplication()
        launchFresh(
            app,
            appearance: .dark,
            additionalArguments: [
                "-UIPreferredContentSizeCategoryName",
                "UICTContentSizeCategoryAccessibilityXXXL"
            ]
        )
        openReadiness(in: app)

        let scrollView = app.scrollViews["readiness.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))
        let introductionHeading = app.staticTexts["readiness.introductionHeading"]
        XCTAssertTrue(introductionHeading.waitForExistence(timeout: 5))
        XCTAssertTrue(
            waitForElementFullyVisible(introductionHeading, in: scrollView, timeout: 5),
            "Readiness must open at its introduction, not inherit the previous screen's scroll offset. heading=\(introductionHeading.frame) scroll=\(scrollView.frame)"
        )
        let introductionExplanation = app.staticTexts["readiness.introductionExplanation"]
        XCTAssertTrue(introductionExplanation.waitForExistence(timeout: 5))
        XCTAssertEqual(
            introductionExplanation.label,
            "Understand what the camera is for, then position yourself for a stable jam."
        )

        let continueButton = app.buttons["readiness.continue"]
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5))
        assertMinimumHitTarget(continueButton)
        XCTAssertLessThanOrEqual(
            scrollView.frame.maxY,
            continueButton.frame.minY + 1,
            "The Readiness scroll viewport must end above the fixed Continue footer at AX3."
        )

        let selectedKitHeading = app.staticTexts["readiness.selectedKitHeading"]
        let selectedKit = app.staticTexts["readiness.selectedKit"]
        XCTAssertTrue(selectedKitHeading.waitForExistence(timeout: 5))
        XCTAssertTrue(selectedKit.waitForExistence(timeout: 5))
        let cameraHeading = app.staticTexts["WHY THE CAMERA"]
        let positioningHeading = app.staticTexts["Keep the phone steady"]
        let currentStatus = app.staticTexts["CURRENT STATUS"]
        captureScreenshot(of: app, named: "Readiness-accessibility-xxxl-dark")
        print("READINESS_A11Y_GEOMETRY|appearance=dark|scroll=\(scrollView.frame)|footer=\(continueButton.frame)")
        try assertAccessibilityAudit(app)

        // AX3 can place the explanation below the initial viewport. Keep the
        // heading visible on entry, then let normal scrolling reveal the
        // explanation before its own strict contrast audit.
        XCTAssertTrue(
            positionSectionForIsolatedAudit(
                heading: introductionHeading,
                body: introductionExplanation,
                in: scrollView,
                hiding: [],
                attempts: 12
            ),
            "The Readiness introduction heading and explanation must be fully visible together before their AX3 audit. heading=\(introductionHeading.frame) explanation=\(introductionExplanation.frame) scroll=\(scrollView.frame)"
        )
        print("READINESS_A11Y_VISIBLE|appearance=dark|section=introduction-explanation|frame=\(introductionExplanation.frame)|scroll=\(scrollView.frame)")
        try assertAccessibilityAudit(app)

        XCTAssertTrue(cameraHeading.waitForExistence(timeout: 5))
        XCTAssertTrue(
            positionElementForIsolatedAudit(
                cameraHeading,
                in: scrollView,
                hiding: [
                    introductionHeading,
                    introductionExplanation,
                    selectedKitHeading,
                    selectedKit
                ],
                attempts: 16
            ),
            "WHY THE CAMERA must be isolated from the already-audited introduction before contrast is audited. heading=\(cameraHeading.frame) intro=\(introductionExplanation.frame)"
        )
        print("READINESS_A11Y_VISIBLE|appearance=dark|section=camera|frame=\(cameraHeading.frame)")
        try assertAccessibilityAudit(app)

        XCTAssertTrue(positioningHeading.waitForExistence(timeout: 5))
        XCTAssertTrue(
            positionElementForIsolatedAudit(
                positioningHeading,
                in: scrollView,
                hiding: [cameraHeading],
                attempts: 12
            ),
            "Positioning guidance must be isolated from the previous Camera section before its contrast is audited. positioning=\(positioningHeading.frame) camera=\(cameraHeading.frame)"
        )
        print("READINESS_A11Y_VISIBLE|appearance=dark|section=positioning|frame=\(positioningHeading.frame)|intro=\(introductionHeading.frame)|scroll=\(scrollView.frame)")
        captureScreenshot(of: app, named: "Readiness-positioning-viewport-xxxl-dark")
        try assertAccessibilityAudit(app)

        XCTAssertTrue(currentStatus.waitForExistence(timeout: 5))
        XCTAssertTrue(
            positionElementForIsolatedAudit(
                currentStatus,
                in: scrollView,
                hiding: [positioningHeading],
                attempts: 12
            ),
            "CURRENT STATUS must be isolated from the previous Positioning section before its contrast is audited. status=\(currentStatus.frame) positioning=\(positioningHeading.frame)"
        )
        print("READINESS_A11Y_VISIBLE|appearance=dark|section=status|frame=\(currentStatus.frame)")
        try assertAccessibilityAudit(app)
    }

    @MainActor
    func testEmptyHomePassesAppleAccessibilityAudit() throws {
        let app = XCUIApplication()
        launchFresh(app)

        try assertAccessibilityAudit(app)
    }

    @MainActor
    func testEmptyHomePassesAppleAccessibilityAuditInDarkAppearance() throws {
        let app = XCUIApplication()
        launchFresh(app, appearance: .dark)
        try assertAccessibilityAudit(app)
    }

    @MainActor
    func testPopulatedHomePassesAppleAccessibilityAudit() throws {
        let app = XCUIApplication()
        launchFresh(app, fixtureMode: "populated")

        try assertAccessibilityAudit(app)
        app.scrollViews.firstMatch.swipeUp()
        try assertAccessibilityAudit(app)
    }

    @MainActor
    func testPopulatedHomePassesAppleAccessibilityAuditInDarkAppearance() throws {
        let app = XCUIApplication()
        launchFresh(app, appearance: .dark, fixtureMode: "populated")

        try assertAccessibilityAudit(app)
        app.scrollViews.firstMatch.swipeUp()
        try assertAccessibilityAudit(app)
    }

    @MainActor
    func testLibraryFailureShowsRetryAndRecovers() {
        let app = XCUIApplication()
        launchFresh(app, fixtureMode: "retry")

        XCTAssertTrue(
            app.staticTexts["Your loops couldn't be loaded. Try again."]
                .waitForExistence(timeout: 5),
            "Expected the retry fixture error state. "
        )
        captureScreenshot(of: app, named: "Home-library-error")

        let retryButton = app.buttons["home.retryLibrary"]
        XCTAssertTrue(retryButton.waitForExistence(timeout: 5))
        XCTAssertEqual(retryButton.label, "Try again")
        assertMinimumHitTarget(retryButton)
        retryButton.tap()

        let recoveredLoop = app.buttons["home.loop.\(fixtureLoopID)"]
        XCTAssertTrue(
            recoveredLoop.waitForExistence(timeout: 10),
            "Retry should reveal the recovered saved-loop row as a native Button. "
        )
        XCTAssertTrue(recoveredLoop.isHittable, "The recovered saved-loop row should be visible and tappable.")
        assertMinimumHitTarget(recoveredLoop)
        captureScreenshot(of: app, named: "Home-library-recovered")
    }

    @MainActor
    func testSettingsAndControlGuideHaveRealNavigationActions() {
        let app = XCUIApplication()
        launchFresh(app)

        let settingsButton = app.buttons["home.settings"]
        XCTAssertTrue(settingsButton.waitForExistence(timeout: 5))
        XCTAssertEqual(settingsButton.label, "Settings & Privacy")
        assertMinimumHitTarget(settingsButton)
        settingsButton.tap()
        XCTAssertTrue(app.staticTexts["Camera consent, privacy information and app preferences will be added in their own implementation slice."].waitForExistence(timeout: 5))

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.staticTexts["Make a new loop"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["home.newJam"].exists)

        let guideButton = app.buttons["home.controlGuide"]
        XCTAssertTrue(guideButton.waitForExistence(timeout: 5))
        XCTAssertEqual(guideButton.label, "Learn the controls")
        assertMinimumHitTarget(guideButton)
        guideButton.tap()
        XCTAssertTrue(app.staticTexts["Learn how pulse, breathing, LIFT, SPARK and touch can shape a loop."].waitForExistence(timeout: 5))
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.staticTexts["Make a new loop"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testHomeSupportsAccessibilityTextSize() {
        let app = XCUIApplication()
        launchFresh(
            app,
            fixtureMode: "populated",
            additionalArguments: [
                "-UIPreferredContentSizeCategoryName",
                "UICTContentSizeCategoryAccessibilityXXXL"
            ]
        )

        let window = app.windows.firstMatch
        let heading = app.staticTexts["Make a new loop"]
        XCTAssertTrue(heading.waitForExistence(timeout: 5))
        XCTAssertGreaterThan(heading.frame.height, CGFloat(44), "AX3 should visibly enlarge the large-title heading.")
        XCTAssertGreaterThanOrEqual(heading.frame.minX, window.frame.minX)
        XCTAssertLessThanOrEqual(heading.frame.maxX, window.frame.maxX)

        let settingsButton = app.buttons["home.settings"]
        XCTAssertTrue(settingsButton.waitForExistence(timeout: 5))
        XCTAssertTrue(settingsButton.isHittable)
        assertMinimumHitTarget(settingsButton)

        let newJamButton = app.buttons["home.newJam"]
        XCTAssertTrue(newJamButton.waitForExistence(timeout: 5))
        XCTAssertTrue(newJamButton.isHittable)
        assertMinimumHitTarget(newJamButton)
        captureScreenshot(of: app, named: "Home-accessibility-xxxl")

        let loopRow = app.buttons["home.loop.\(fixtureLoopID)"]
        XCTAssertTrue(loopRow.waitForExistence(timeout: 10))
        app.scrollViews.firstMatch.swipeUp()
        XCTAssertTrue(loopRow.isHittable)
        assertMinimumHitTarget(loopRow)

        let guideButton = app.buttons["home.controlGuide"]
        XCTAssertTrue(guideButton.waitForExistence(timeout: 5))
        XCTAssertTrue(guideButton.isHittable)
        assertMinimumHitTarget(guideButton)
    }

    @MainActor
    private func openReadiness(in app: XCUIApplication) {
        let newJamButton = app.buttons["home.newJam"]
        XCTAssertTrue(newJamButton.waitForExistence(timeout: 5))
        newJamButton.tap()

        XCTAssertTrue(app.staticTexts["Choose your sound"].waitForExistence(timeout: 5))
        let kitOption = app.buttons["soundKit.option.afroGroove"]
        let soundKitScroll = app.scrollViews["soundKit.scroll"]
        let soundKitContinue = app.buttons["soundKit.continue"]

        XCTAssertTrue(kitOption.waitForExistence(timeout: 5))
        XCTAssertTrue(soundKitScroll.waitForExistence(timeout: 5))
        XCTAssertTrue(soundKitContinue.waitForExistence(timeout: 5))
        XCTAssertTrue(
            positionForUnobstructedTap(
                kitOption,
                in: soundKitScroll,
                above: soundKitContinue,
                attempts: 4
            )
        )

        kitOption.tap()
        XCTAssertTrue(
            waitForAccessibilityValue(
                "Selected",
                on: app.buttons["soundKit.option.afroGroove"],
                timeout: 3
            )
        )
        XCTAssertTrue(waitForEnabledState(on: soundKitContinue, timeout: 3))
        soundKitContinue.tap()

        XCTAssertTrue(
            app.navigationBars["Camera Consent & Positioning"]
                .waitForExistence(timeout: 5)
        )
    }

    @MainActor
    private func waitForElementFullyVisible(
        _ element: XCUIElement,
        in scrollView: XCUIElement,
        timeout: TimeInterval
    ) -> Bool {
        let predicate = NSPredicate { _, _ in
            let elementFrame = element.frame
            let viewportFrame = scrollView.frame
            return element.isHittable
                && elementFrame.minX >= viewportFrame.minX
                && elementFrame.maxX <= viewportFrame.maxX
                && elementFrame.minY >= viewportFrame.minY
                && elementFrame.maxY <= viewportFrame.maxY
        }
        let expectation = XCTNSPredicateExpectation(
            predicate: predicate,
            object: element
        )
        return XCTWaiter.wait(for: [expectation], timeout: timeout) == .completed
    }

    @MainActor
    private func positionElementFullyVisible(
        _ element: XCUIElement,
        in scrollView: XCUIElement,
        attempts: Int
    ) -> Bool {
        guard scrollView.exists, element.exists else {
            return false
        }

        for _ in 0..<attempts {
            let elementFrame = element.frame
            let viewportFrame = scrollView.frame
            let visibleTop = viewportFrame.minY + 8
            let visibleBottom = viewportFrame.maxY - 8

            if elementFrame.minY >= visibleTop,
               elementFrame.maxY <= visibleBottom,
               element.isHittable {
                return true
            }

            let startY: CGFloat
            let endY: CGFloat

            if elementFrame.maxY > visibleBottom {
                // Target is below the viewport: move content upward in a small,
                // controlled step instead of using a full-page swipe.
                startY = 0.60
                endY = 0.52
            } else if elementFrame.minY < visibleTop {
                // Target is above the viewport: move content downward so a
                // small overshoot can recover instead of compounding.
                startY = 0.40
                endY = 0.48
            } else {
                return element.isHittable
            }

            let start = scrollView.coordinate(
                withNormalizedOffset: CGVector(dx: 0.5, dy: startY)
            )
            let end = scrollView.coordinate(
                withNormalizedOffset: CGVector(dx: 0.5, dy: endY)
            )
            start.press(forDuration: 0.08, thenDragTo: end)
        }

        return waitForElementFullyVisible(element, in: scrollView, timeout: 1)
    }

    @MainActor
    private func positionElementForIsolatedAudit(
        _ element: XCUIElement,
        in scrollView: XCUIElement,
        hiding previousElements: [XCUIElement],
        attempts: Int
    ) -> Bool {
        guard scrollView.exists, element.exists else {
            return false
        }

        for _ in 0..<attempts {
            let elementFrame = element.frame
            let viewportFrame = scrollView.frame
            let visibleTop = viewportFrame.minY + 8
            let visibleBottom = viewportFrame.maxY - 8
            let targetFullyVisible = elementFrame.minY >= visibleTop
                && elementFrame.maxY <= visibleBottom
                && element.isHittable
            let previousHidden = previousElements.allSatisfy { previous in
                guard previous.exists else { return true }
                let frame = previous.frame
                return frame.maxY <= visibleTop || frame.minY >= visibleBottom
            }

            if targetFullyVisible && previousHidden {
                return true
            }

            let startY: CGFloat
            let endY: CGFloat

            if elementFrame.minY < visibleTop {
                // Recover downward if the target itself moved above the viewport.
                startY = 0.40
                endY = 0.48
            } else if !previousHidden || elementFrame.maxY > visibleBottom {
                // Move the next section upward in a small step until the
                // previous audited content is no longer hittable.
                startY = 0.60
                endY = 0.52
            } else {
                return targetFullyVisible && previousHidden
            }

            let start = scrollView.coordinate(
                withNormalizedOffset: CGVector(dx: 0.5, dy: startY)
            )
            let end = scrollView.coordinate(
                withNormalizedOffset: CGVector(dx: 0.5, dy: endY)
            )
            start.press(forDuration: 0.08, thenDragTo: end)
        }

        let finalFrame = element.frame
        let finalViewport = scrollView.frame
        let finalVisible = finalFrame.minY >= finalViewport.minY + 8
            && finalFrame.maxY <= finalViewport.maxY - 8
            && element.isHittable
        let finalVisibleTop = finalViewport.minY + 8
        let finalVisibleBottom = finalViewport.maxY - 8
        let previousHidden = previousElements.allSatisfy { previous in
            guard previous.exists else { return true }
            let frame = previous.frame
            return frame.maxY <= finalVisibleTop || frame.minY >= finalVisibleBottom
        }
        return finalVisible && previousHidden
    }

    @MainActor
    private func positionSectionForIsolatedAudit(
        heading: XCUIElement,
        body: XCUIElement,
        in scrollView: XCUIElement,
        hiding previousElements: [XCUIElement],
        attempts: Int
    ) -> Bool {
        guard scrollView.exists, heading.exists, body.exists else {
            return false
        }

        for _ in 0..<attempts {
            let viewport = scrollView.frame
            let visibleTop = viewport.minY + 8
            let visibleBottom = viewport.maxY - 8
            let sectionMinY = min(heading.frame.minY, body.frame.minY)
            let sectionMaxY = max(heading.frame.maxY, body.frame.maxY)
            let sectionVisible = sectionMinY >= visibleTop
                && sectionMaxY <= visibleBottom
                && heading.isHittable
                && body.isHittable
            let previousHidden = previousElements.allSatisfy { previous in
                guard previous.exists else { return true }
                let frame = previous.frame
                return frame.maxY <= visibleTop || frame.minY >= visibleBottom
            }

            if sectionVisible && previousHidden {
                return true
            }

            let startY: CGFloat
            let endY: CGFloat

            if sectionMinY < visibleTop {
                startY = 0.40
                endY = 0.48
            } else if sectionMaxY > visibleBottom || !previousHidden {
                startY = 0.60
                endY = 0.52
            } else {
                return sectionVisible && previousHidden
            }

            let start = scrollView.coordinate(
                withNormalizedOffset: CGVector(dx: 0.5, dy: startY)
            )
            let end = scrollView.coordinate(
                withNormalizedOffset: CGVector(dx: 0.5, dy: endY)
            )
            start.press(forDuration: 0.08, thenDragTo: end)
        }

        let viewport = scrollView.frame
        let visibleTop = viewport.minY + 8
        let visibleBottom = viewport.maxY - 8
        let sectionMinY = min(heading.frame.minY, body.frame.minY)
        let sectionMaxY = max(heading.frame.maxY, body.frame.maxY)
        let sectionVisible = sectionMinY >= visibleTop
            && sectionMaxY <= visibleBottom
            && heading.isHittable
            && body.isHittable
        let previousHidden = previousElements.allSatisfy { previous in
            guard previous.exists else { return true }
            let frame = previous.frame
            return frame.maxY <= visibleTop || frame.minY >= visibleBottom
        }
        return sectionVisible && previousHidden
    }

    @MainActor
    private func positionForUnobstructedTap(
        _ element: XCUIElement,
        in scrollView: XCUIElement,
        above obstruction: XCUIElement,
        attempts: Int
    ) -> Bool {
        guard scrollView.exists, obstruction.exists else {
            return false
        }

        for _ in 0..<attempts {
            let elementFrame = element.frame
            let scrollFrame = scrollView.frame
            let visibleTop = scrollFrame.minY + 8
            let visibleBottom = min(scrollFrame.maxY, obstruction.frame.minY) - 8

            if elementFrame.minY >= visibleTop,
               elementFrame.maxY <= visibleBottom,
               element.isHittable {
                return true
            }

            let startY: CGFloat
            let endY: CGFloat
            if elementFrame.maxY > visibleBottom {
                startY = 0.72
                endY = 0.48
            } else {
                startY = 0.38
                endY = 0.60
            }

            let start = scrollView.coordinate(
                withNormalizedOffset: CGVector(dx: 0.5, dy: startY)
            )
            let end = scrollView.coordinate(
                withNormalizedOffset: CGVector(dx: 0.5, dy: endY)
            )
            start.press(forDuration: 0.05, thenDragTo: end)
        }

        let finalFrame = element.frame
        let finalScrollFrame = scrollView.frame
        let finalVisibleBottom = min(
            finalScrollFrame.maxY,
            obstruction.frame.minY
        ) - 8
        return finalFrame.minY >= finalScrollFrame.minY + 8
            && finalFrame.maxY <= finalVisibleBottom
            && element.isHittable
    }

    @MainActor
    private func waitForAccessibilityValue(
        _ expectedValue: String,
        on element: XCUIElement,
        timeout: TimeInterval
    ) -> Bool {
        let predicate = NSPredicate { object, _ in
            guard let element = object as? XCUIElement else {
                return false
            }
            return element.value as? String == expectedValue
        }

        let expectation = XCTNSPredicateExpectation(
            predicate: predicate,
            object: element
        )
        return XCTWaiter.wait(for: [expectation], timeout: timeout) == .completed
    }

    @MainActor
    private func waitForEnabledState(
        on element: XCUIElement,
        timeout: TimeInterval
    ) -> Bool {
        let predicate = NSPredicate { object, _ in
            (object as? XCUIElement)?.isEnabled == true
        }

        let expectation = XCTNSPredicateExpectation(
            predicate: predicate,
            object: element
        )
        return XCTWaiter.wait(for: [expectation], timeout: timeout) == .completed
    }

    @MainActor
    private func assertAccessibilityAudit(
        _ app: XCUIApplication,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws {
        var issues: [String] = []
        try app.performAccessibilityAudit { issue in
            if issue.auditType == .contrast,
               let element = issue.element,
               !element.isHittable {
                print("ACCESSIBILITY_AUDIT_OFFSCREEN_CONTRAST|label=\(element.label)|identifier=\(element.identifier)|frame=\(element.frame)")
                return true
            }

            let elementSummary = issue.element.map {
                "label=\($0.label), identifier=\($0.identifier), frame=\($0.frame)"
            } ?? "no associated element"

            let detailLine = "ACCESSIBILITY_AUDIT_DETAIL|type=\(String(describing: issue.auditType))|summary=\(issue.compactDescription)|details=\(issue.detailedDescription.replacingOccurrences(of: "\\n", with: " | "))|label=\(issue.element?.label ?? "<none>")|identifier=\(issue.element?.identifier ?? "<none>")|frame=\(elementSummary)"
            print(detailLine)
            issues.append(detailLine)
            return true
        }

        XCTAssertTrue(
            issues.isEmpty,
            issues.joined(separator: "\n\n---\n\n"),
            file: file,
            line: line
        )
    }

    @MainActor
    private func launchFresh(
        _ app: XCUIApplication,
        appearance: XCUIDevice.Appearance = .light,
        fixtureMode: String? = nil,
        additionalArguments: [String] = []
    ) {
        if app.state == .runningForeground
            || app.state == .runningBackground
            || app.state == .runningBackgroundSuspended {
            app.terminate()
        }

        XCUIDevice.shared.appearance = appearance
        app.launchArguments = additionalArguments
        if let fixtureMode {
            app.launchArguments += [
                "-LOOPLAB_UI_TEST_MODE",
                fixtureMode
            ]
            app.launchEnvironment["LOOPLAB_UI_TEST_MODE"] = fixtureMode
        }

        app.launch()
    }

    @MainActor
    private func assertMinimumHitTarget(
        _ element: XCUIElement,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertGreaterThanOrEqual(
            element.frame.width,
            CGFloat(44),
            "The accessible hit region must be at least 44 points wide.",
            file: file,
            line: line
        )
        XCTAssertGreaterThanOrEqual(
            element.frame.height,
            CGFloat(44),
            "The accessible hit region must be at least 44 points high.",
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
