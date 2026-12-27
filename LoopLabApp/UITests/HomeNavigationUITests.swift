import XCTest

final class HomeNavigationUITests: XCTestCase {
    private let fixtureLoopID = "A17E2B8C-3D41-4E67-9A12-6C5D4F3B2A10"

    @MainActor
    func testHomeDisplaysEmptyStateAndNewJamOpensSoundKit() {
        let app = XCUIApplication()
        launchFresh(app)

        XCTAssertTrue(app.buttons["home.newJam"].waitForExistence(timeout: 5))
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

        XCTAssertTrue(app.buttons["soundKit.option.afroGroove"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["soundKit.option.afroGroove"].exists)
        XCTAssertTrue(app.staticTexts["Drums · Bass · Keys"].exists)
        XCTAssertFalse(app.buttons["soundKit.continue"].isEnabled)
    }

    @MainActor
    func testPopulatedLibraryOpensAndReplaysTheExactSavedLoopWithoutCamera() {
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
        XCTAssertEqual(app.staticTexts["yourLoop.bars"].label, "8")
        XCTAssertEqual(app.staticTexts["yourLoop.tempo"].label, "96 BPM")
        XCTAssertEqual(app.staticTexts["yourLoop.meter"].label, "4/4")
        XCTAssertEqual(
            app.staticTexts["yourLoop.playbackStatus"].label,
            "Ready to play"
        )
        XCTAssertTrue(app.staticTexts["yourLoop.capabilitiesUnavailable"].exists)
        XCTAssertEqual(
            app.staticTexts["yourLoop.cameraStatus"].label,
            "Camera sensing stays off while you replay saved loops."
        )
        XCTAssertFalse(app.buttons["yourLoop.edit"].exists)
        XCTAssertTrue(app.buttons["yourLoop.remix"].exists)
        XCTAssertFalse(app.buttons["yourLoop.share"].exists)
        XCTAssertFalse(app.navigationBars["Camera Setup"].exists)

        let play = app.buttons["yourLoop.play"]
        XCTAssertTrue(play.waitForExistence(timeout: 5))
        XCTAssertEqual(play.label, "Play loop")
        assertMinimumHitTarget(play)
        captureScreenshot(of: app, named: "YourLoop-replay-ready")
        play.tap()

        let pause = app.buttons["yourLoop.pause"]
        XCTAssertTrue(pause.waitForExistence(timeout: 8))
        XCTAssertEqual(
            app.staticTexts["yourLoop.playbackStatus"].label,
            "Playing"
        )
        assertMinimumHitTarget(pause)
        captureScreenshot(of: app, named: "YourLoop-replay-playing")
        pause.tap()

        let resume = app.buttons["yourLoop.resume"]
        XCTAssertTrue(resume.waitForExistence(timeout: 5))
        XCTAssertEqual(
            app.staticTexts["yourLoop.playbackStatus"].label,
            "Paused"
        )
        assertMinimumHitTarget(resume)
        resume.tap()
        XCTAssertTrue(app.buttons["yourLoop.pause"].waitForExistence(timeout: 8))

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.buttons["home.loop.\(fixtureLoopID)"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["home.newJam"].exists)

        app.buttons["home.loop.\(fixtureLoopID)"].tap()
        XCTAssertTrue(app.buttons["yourLoop.play"].waitForExistence(timeout: 5))
        XCTAssertEqual(
            app.staticTexts["yourLoop.playbackStatus"].label,
            "Ready to play"
        )
    }

    @MainActor
    func testSavedLoopExportsWAVThroughNativeShareSheetAndKeepsPlaybackState() {
        let app = XCUIApplication()
        launchFresh(app, fixtureMode: "populated")

        app.buttons["home.loop.\(fixtureLoopID)"].tap()
        XCTAssertTrue(app.navigationBars["Your Loop"].waitForExistence(timeout: 5))

        let scroll = app.scrollViews["yourLoop.scroll"]
        XCTAssertTrue(scroll.waitForExistence(timeout: 5))
        let export = app.buttons["yourLoop.export"]
        for _ in 0..<6 where !export.isHittable {
            scroll.swipeUp()
        }

        XCTAssertTrue(export.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["yourLoop.exportDescription"].exists)
        assertMinimumHitTarget(export)
        captureScreenshot(of: app, named: "YourLoop-export-idle")
        export.tap()

        let shareSheet = app.otherElements["yourLoop.shareSheet"]
        XCTAssertTrue(
            shareSheet.waitForExistence(timeout: 30),
            "Export should present the native iOS share sheet with the generated WAV."
        )
        captureScreenshot(of: app, named: "YourLoop-export-share-sheet")

        let close = app.buttons["Close"]
        if close.waitForExistence(timeout: 5) {
            close.tap()
        } else {
            shareSheet.swipeDown()
        }

        XCTAssertTrue(app.navigationBars["Your Loop"].waitForExistence(timeout: 8))
        XCTAssertTrue(app.buttons["yourLoop.play"].exists)
        XCTAssertEqual(
            app.staticTexts["yourLoop.playbackStatus"].label,
            "Ready to play"
        )
        XCTAssertEqual(
            app.staticTexts["yourLoop.cameraStatus"].label,
            "Camera sensing stays off while you replay saved loops."
        )
        XCTAssertFalse(app.navigationBars["Camera Setup"].exists)
    }

    @MainActor
    func testSavedLoopExportPreparingStateStaysReadableAndCancelsOnExit() {
        let app = XCUIApplication()
        launchFresh(app, fixtureMode: "saved-loop-export-slow")

        app.buttons["home.loop.\(fixtureLoopID)"].tap()
        XCTAssertTrue(app.navigationBars["Your Loop"].waitForExistence(timeout: 5))

        let scroll = app.scrollViews["yourLoop.scroll"]
        XCTAssertTrue(scroll.waitForExistence(timeout: 5))
        let export = app.buttons["yourLoop.export"]
        for _ in 0..<6 where !export.isHittable {
            scroll.swipeUp()
        }

        XCTAssertTrue(export.waitForExistence(timeout: 5))
        export.tap()

        let preparing = app.descendants(matching: .any)["yourLoop.exportPreparing"]
        XCTAssertTrue(
            preparing.waitForExistence(timeout: 5),
            "Preparing state should stay visible while the export worker owns the request."
        )
        XCTAssertTrue(app.staticTexts["yourLoop.exportDescription"].exists)
        captureScreenshot(of: app, named: "YourLoop-export-preparing")

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(
            app.buttons["home.loop.\(fixtureLoopID)"].waitForExistence(timeout: 5),
            "Leaving during preparation should cancel export and preserve the saved loop."
        )
    }

    @MainActor
    func testSavedLoopExportFailureKeepsRecordAndRetryOpensShareSheet() {
        let app = XCUIApplication()
        launchFresh(app, fixtureMode: "saved-loop-export-fail-once")

        app.buttons["home.loop.\(fixtureLoopID)"].tap()
        XCTAssertTrue(app.navigationBars["Your Loop"].waitForExistence(timeout: 5))

        let scroll = app.scrollViews["yourLoop.scroll"]
        XCTAssertTrue(scroll.waitForExistence(timeout: 5))
        let export = app.buttons["yourLoop.export"]
        for _ in 0..<6 where !export.isHittable {
            scroll.swipeUp()
        }
        XCTAssertTrue(export.waitForExistence(timeout: 5))
        export.tap()

        let error = app.staticTexts["yourLoop.exportError"]
        XCTAssertTrue(error.waitForExistence(timeout: 10))
        XCTAssertEqual(error.label, "This loop couldn't be exported. Try again.")
        captureScreenshot(of: app, named: "YourLoop-export-error")

        let retry = app.buttons["yourLoop.exportRetry"]
        XCTAssertTrue(retry.waitForExistence(timeout: 5))
        assertMinimumHitTarget(retry)
        retry.tap()

        let shareSheet = app.otherElements["yourLoop.shareSheet"]
        XCTAssertTrue(
            shareSheet.waitForExistence(timeout: 30),
            "Retry should export the same saved record and present the native share sheet."
        )

        let close = app.buttons["Close"]
        if close.waitForExistence(timeout: 5) {
            close.tap()
        } else {
            shareSheet.swipeDown()
        }

        XCTAssertTrue(app.navigationBars["Your Loop"].waitForExistence(timeout: 8))
        XCTAssertTrue(app.staticTexts["yourLoop.title.\(fixtureLoopID)"].exists)
        XCTAssertEqual(
            app.staticTexts["yourLoop.playbackStatus"].label,
            "Ready to play"
        )
    }

    @MainActor
    func testRemixFullerPreviewAndSavePreservesOriginalInLibrary() {
        let app = XCUIApplication()
        launchFresh(app, fixtureMode: "remix-success")

        app.buttons["home.loop.\(fixtureLoopID)"].tap()
        let remixAction = app.buttons["yourLoop.remix"]
        XCTAssertTrue(remixAction.waitForExistence(timeout: 5))
        assertMinimumHitTarget(remixAction)
        remixAction.tap()

        XCTAssertTrue(app.navigationBars["Remix"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["remix.heading"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["remix.sourceTitle"].label, "First Loop")
        XCTAssertEqual(app.buttons["remix.feel.original"].value as? String, "Selected")
        XCTAssertFalse(app.buttons["remix.save"].exists)

        let fuller = app.buttons["remix.feel.fuller"]
        XCTAssertTrue(fuller.waitForExistence(timeout: 5))
        assertMinimumHitTarget(fuller)
        fuller.tap()
        XCTAssertEqual(fuller.value as? String, "Selected")

        let remixScroll = app.scrollViews["remix.scroll"]
        XCTAssertTrue(remixScroll.waitForExistence(timeout: 5))

        let save = app.buttons["remix.save"]
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        XCTAssertEqual(save.label, "Save Remix")
        assertMinimumHitTarget(save)
        captureScreenshot(of: app, named: "Remix-fuller-ready")

        let preview = app.buttons["remix.preview"]
        XCTAssertTrue(preview.waitForExistence(timeout: 5))
        for _ in 0..<5 where !preview.isHittable {
            remixScroll.swipeUp()
        }
        XCTAssertTrue(preview.isHittable)
        assertMinimumHitTarget(preview)
        preview.tap()

        let pause = app.buttons["remix.pausePreview"]
        XCTAssertTrue(pause.waitForExistence(timeout: 8))
        assertMinimumHitTarget(pause)
        captureScreenshot(of: app, named: "Remix-fuller-preview")
        pause.tap()
        XCTAssertTrue(app.buttons["remix.resumePreview"].waitForExistence(timeout: 5))

        for _ in 0..<5 where !save.isHittable {
            remixScroll.swipeUp()
        }
        XCTAssertTrue(save.isHittable)
        save.tap()

        XCTAssertTrue(app.navigationBars["Your Loop"].waitForExistence(timeout: 8))
        let remixTitle = app.staticTexts
            .matching(NSPredicate(format: "label == %@", "First Loop Remix"))
            .firstMatch
        XCTAssertTrue(remixTitle.waitForExistence(timeout: 8))
        XCTAssertTrue(app.buttons["yourLoop.play"].exists)

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(
            app.staticTexts["yourLoop.title.\(fixtureLoopID)"]
                .waitForExistence(timeout: 5)
        )
        XCTAssertEqual(
            app.staticTexts["yourLoop.title.\(fixtureLoopID)"].label,
            "First Loop"
        )

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.buttons["home.loop.\(fixtureLoopID)"].waitForExistence(timeout: 5))
        let remixRow = app.buttons
            .matching(
                NSPredicate(
                    format: "label BEGINSWITH %@",
                    "First Loop Remix, Afro Groove"
                )
            )
            .firstMatch
        XCTAssertTrue(
            remixRow.waitForExistence(timeout: 8),
            "Saving a remix must add a new Home row while preserving the original."
        )
        XCTAssertTrue(app.buttons["home.loop.\(fixtureLoopID)"].exists)
    }

    @MainActor
    func testRemixSaveFailureKeepsDraftAndRetrySucceeds() {
        let app = XCUIApplication()
        launchFresh(app, fixtureMode: "remix-fail-once")

        app.buttons["home.loop.\(fixtureLoopID)"].tap()
        XCTAssertTrue(app.buttons["yourLoop.remix"].waitForExistence(timeout: 5))
        app.buttons["yourLoop.remix"].tap()
        XCTAssertTrue(app.navigationBars["Remix"].waitForExistence(timeout: 5))

        let lighter = app.buttons["remix.feel.lighter"]
        XCTAssertTrue(lighter.waitForExistence(timeout: 5))
        lighter.tap()

        let save = app.buttons["remix.save"]
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        let remixScroll = app.scrollViews["remix.scroll"]
        XCTAssertTrue(remixScroll.waitForExistence(timeout: 5))
        for _ in 0..<5 where !save.isHittable {
            remixScroll.swipeUp()
        }
        XCTAssertTrue(save.isHittable)
        save.tap()

        let error = app.staticTexts["remix.saveError"]
        XCTAssertTrue(error.waitForExistence(timeout: 8))
        XCTAssertEqual(error.label, "This remix couldn't be saved. Try again.")
        XCTAssertTrue(app.navigationBars["Remix"].exists)
        XCTAssertEqual(lighter.value as? String, "Selected")
        XCTAssertEqual(app.buttons["remix.save"].label, "Try saving again")
        captureScreenshot(of: app, named: "Remix-save-error")

        app.buttons["remix.save"].tap()
        XCTAssertTrue(app.navigationBars["Your Loop"].waitForExistence(timeout: 8))
        XCTAssertTrue(
            app.staticTexts
                .matching(NSPredicate(format: "label == %@", "First Loop Remix"))
                .firstMatch
                .waitForExistence(timeout: 8)
        )
    }

    @MainActor
    func testRemixPassesAccessibilityAuditAtAX3() throws {
        let app = XCUIApplication()
        launchFresh(
            app,
            fixtureMode: "remix-success",
            additionalArguments: [
                "-UIPreferredContentSizeCategoryName",
                "UICTContentSizeCategoryAccessibilityXXXL"
            ]
        )
        openRemixForAccessibility(in: app)
        captureScreenshot(of: app, named: "Remix-accessibility-xxxl")
        try assertAccessibilityAudit(app)
        assertRemixSectionsReachable(in: app)
    }

    @MainActor
    func testRemixPassesAccessibilityAuditAtAX3InDarkAppearance() throws {
        let app = XCUIApplication()
        launchFresh(
            app,
            appearance: .dark,
            fixtureMode: "remix-success",
            additionalArguments: [
                "-UIPreferredContentSizeCategoryName",
                "UICTContentSizeCategoryAccessibilityXXXL"
            ]
        )
        openRemixForAccessibility(in: app)
        captureScreenshot(of: app, named: "Remix-accessibility-xxxl-dark")
        try assertAccessibilityAudit(app)
        assertRemixSectionsReachable(in: app)
    }

    @MainActor
    func testLibraryClearLivesInSettingsAndRequiresConfirmation() {
        let app = XCUIApplication()
        launchFresh(app, fixtureMode: "populated")
        let loopRow = app.buttons["home.loop.\(fixtureLoopID)"]
        XCTAssertTrue(loopRow.waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["home.libraryOptions"].exists)
        app.buttons["home.settings"].tap()
        let clear = app.buttons["settings.deleteAllLoops"]
        if !clear.isHittable { app.swipeUp() }
        XCTAssertTrue(clear.waitForExistence(timeout: 5))
        assertMinimumHitTarget(clear)
        clear.tap()
        let confirmation = app.alerts["Delete all loops?"]
        let destructive = confirmation.buttons["Delete all loops"]
        XCTAssertTrue(destructive.waitForExistence(timeout: 5))
        let cancel = confirmation.buttons["Cancel"]
        XCTAssertTrue(cancel.waitForExistence(timeout: 5))
        cancel.tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(loopRow.waitForExistence(timeout: 5))
        app.buttons["home.settings"].tap()
        if !clear.isHittable { app.swipeUp() }
        clear.tap()
        XCTAssertTrue(destructive.waitForExistence(timeout: 5))
        captureScreenshot(of: app, named: "Settings-clear-library-confirmation")
        destructive.tap()
        let deadline = Date().addingTimeInterval(8)
        while clear.isEnabled && Date() < deadline { RunLoop.current.run(until: Date().addingTimeInterval(0.1)) }
        XCTAssertFalse(clear.isEnabled)
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.staticTexts["Your first loop will live here."].waitForExistence(timeout: 8))
        XCTAssertFalse(loopRow.exists)
    }

    @MainActor
    func testDeleteSavedLoopWhilePlayingRequiresConfirmationAndReturnsHomeEmpty() {
        let app = XCUIApplication()
        launchFresh(app, fixtureMode: "populated")

        app.buttons["home.loop.\(fixtureLoopID)"].tap()
        XCTAssertTrue(app.buttons["yourLoop.play"].waitForExistence(timeout: 5))
        app.buttons["yourLoop.play"].tap()
        XCTAssertTrue(app.buttons["yourLoop.pause"].waitForExistence(timeout: 8))

        let scroll = app.scrollViews["yourLoop.scroll"]
        let delete = app.buttons["yourLoop.delete"]
        XCTAssertTrue(scroll.waitForExistence(timeout: 5))
        XCTAssertTrue(delete.waitForExistence(timeout: 5))
        for _ in 0..<6 where !delete.isHittable {
            scroll.swipeUp()
        }
        XCTAssertTrue(delete.isHittable)
        assertMinimumHitTarget(delete)
        delete.tap()

        let destructive = app.buttons["Delete this loop"]
        XCTAssertTrue(destructive.waitForExistence(timeout: 5))
        XCTAssertTrue(
            app.navigationBars["Your Loop"].exists,
            "Presenting confirmation must keep the saved loop intact until the destructive action runs."
        )
        captureScreenshot(of: app, named: "YourLoop-delete-confirmation")
        destructive.tap()

        XCTAssertTrue(
            app.staticTexts["Your first loop will live here."]
                .waitForExistence(timeout: 8)
        )
        XCTAssertFalse(app.navigationBars["Your Loop"].exists)
        XCTAssertFalse(app.buttons["home.loop.\(fixtureLoopID)"].exists)
        XCTAssertFalse(app.buttons["yourLoop.pause"].exists)
    }

    @MainActor
    func testDeleteSavedLoopFailureStaysVisibleAndRetrySucceeds() {
        let app = XCUIApplication()
        launchFresh(app, fixtureMode: "delete-fail-once")

        app.buttons["home.loop.\(fixtureLoopID)"].tap()
        XCTAssertTrue(
            app.staticTexts["yourLoop.title.\(fixtureLoopID)"]
                .waitForExistence(timeout: 5)
        )

        let scroll = app.scrollViews["yourLoop.scroll"]
        let delete = app.buttons["yourLoop.delete"]
        XCTAssertTrue(delete.waitForExistence(timeout: 5))
        for _ in 0..<6 where !delete.isHittable {
            scroll.swipeUp()
        }
        delete.tap()
        XCTAssertTrue(app.buttons["Delete this loop"].waitForExistence(timeout: 5))
        app.buttons["Delete this loop"].tap()

        let error = app.staticTexts["yourLoop.deleteError"]
        XCTAssertTrue(error.waitForExistence(timeout: 8))
        XCTAssertEqual(error.label, "This loop couldn’t be deleted. Try again.")
        XCTAssertTrue(
            app.staticTexts["yourLoop.title.\(fixtureLoopID)"].exists
        )
        captureScreenshot(of: app, named: "YourLoop-delete-error")

        XCTAssertTrue(delete.waitForExistence(timeout: 5))
        for _ in 0..<3 where !delete.isHittable {
            scroll.swipeUp()
        }
        XCTAssertTrue(delete.isHittable)
        delete.tap()
        XCTAssertTrue(app.buttons["Delete this loop"].waitForExistence(timeout: 5))
        app.buttons["Delete this loop"].tap()

        XCTAssertTrue(
            app.staticTexts["Your first loop will live here."]
                .waitForExistence(timeout: 8)
        )
        XCTAssertFalse(app.navigationBars["Your Loop"].exists)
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
        captureScreenshot(of: app, named: "YourLoop-accessibility-xxxl")
        try assertAccessibilityAudit(app)

        for identifier in [
            "yourLoop.playbackHeading",
            "yourLoop.detailsHeading",
            "yourLoop.exportHeading",
            "yourLoop.editingHeading",
            "yourLoop.cameraHeading"
        ] {
            let heading = app.staticTexts[identifier]
            XCTAssertTrue(heading.waitForExistence(timeout: 5))
            for _ in 0..<6 where !heading.isHittable {
                scrollView.swipeUp()
            }
            XCTAssertTrue(
                heading.isHittable,
                "\(identifier) must remain reachable at AX3. frame=\(heading.frame) scroll=\(scrollView.frame)"
            )
        }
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
        captureScreenshot(of: app, named: "YourLoop-accessibility-xxxl-dark")
        try assertAccessibilityAudit(app)

        for identifier in [
            "yourLoop.playbackHeading",
            "yourLoop.detailsHeading",
            "yourLoop.exportHeading",
            "yourLoop.editingHeading",
            "yourLoop.cameraHeading"
        ] {
            let heading = app.staticTexts[identifier]
            XCTAssertTrue(heading.waitForExistence(timeout: 5))
            for _ in 0..<6 where !heading.isHittable {
                scrollView.swipeUp()
            }
            XCTAssertTrue(
                heading.isHittable,
                "\(identifier) must remain reachable at AX3. frame=\(heading.frame) scroll=\(scrollView.frame)"
            )
        }
    }

    @MainActor
    func testSoundKitSelectionContinueAndBackPreserveTheSameKit() {
        let app = XCUIApplication()
        launchFresh(app)

        app.buttons["home.newJam"].tap()
        XCTAssertTrue(app.buttons["soundKit.option.afroGroove"].waitForExistence(timeout: 5))

        let kitOption = app.buttons["soundKit.option.afroGroove"]
        XCTAssertTrue(kitOption.waitForExistence(timeout: 5))
        let continueButton = app.buttons["soundKit.continue"]
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5))
        XCTAssertFalse(continueButton.isEnabled, "Continue must wait for an explicit kit selection.")
        XCTAssertEqual(kitOption.label, "Afro Groove")
        XCTAssertTrue(app.staticTexts["Drums · Bass · Keys"].exists)
        assertMinimumHitTarget(kitOption)

        kitOption.tap()
        XCTAssertEqual(kitOption.value as? String, "Selected")
        XCTAssertTrue(continueButton.isEnabled)
        assertMinimumHitTarget(continueButton)
        captureScreenshot(of: app, named: "SoundKit-selected")

        continueButton.tap()
        XCTAssertTrue(
            app.navigationBars["Camera Setup"].waitForExistence(timeout: 5)
        )
        let selectedKit = app.staticTexts["readiness.selectedKit"]
        XCTAssertTrue(selectedKit.waitForExistence(timeout: 5))
        XCTAssertEqual(selectedKit.label, "Afro Groove · Bounce")
        XCTAssertTrue(app.staticTexts["readiness.cameraNotStarted"].exists)

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(kitOption.waitForExistence(timeout: 5))
        XCTAssertEqual(kitOption.value as? String, "Selected")
        captureScreenshot(of: app, named: "SoundKit-restored")

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.buttons["home.newJam"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testSoundKitOffersDistinctStartingFeelsAndPreservesSelection() {
        let app = XCUIApplication()
        launchFresh(app)
        app.buttons["home.newJam"].tap()

        let kit = app.buttons["soundKit.option.afroGroove"]
        XCTAssertTrue(kit.waitForExistence(timeout: 5))
        kit.tap()

        for identifier in [
            "soundKit.profile.chill",
            "soundKit.profile.bounce",
            "soundKit.profile.drive"
        ] {
            let button = app.buttons[identifier]
            XCTAssertTrue(button.waitForExistence(timeout: 5))
            assertMinimumHitTarget(button)
        }

        let drive = app.buttons["soundKit.profile.drive"]
        drive.tap()
        XCTAssertTrue(waitForAccessibilityValue("Selected", on: drive, timeout: 3))

        app.buttons["soundKit.continue"].tap()
        let selected = app.staticTexts["readiness.selectedKit"]
        XCTAssertTrue(selected.waitForExistence(timeout: 5))
        XCTAssertEqual(selected.label, "Afro Groove · Drive")

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(waitForAccessibilityValue("Selected", on: drive, timeout: 3))
    }

    @MainActor
    func testSoundKitShowsThreeAccessibleInstrumentPreviewActions() {
        let app = XCUIApplication()
        launchFresh(app)
        app.buttons["home.newJam"].tap()
        let kit = app.buttons["soundKit.option.afroGroove"]
        XCTAssertTrue(kit.waitForExistence(timeout: 5))
        kit.tap()

        let scrollView = app.scrollViews["soundKit.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))
        scrollView.swipeUp()

        let expectedButtons = [
            ("soundKit.preview.percussion", "Preview drums"),
            ("soundKit.preview.bass", "Preview bass"),
            ("soundKit.preview.keys", "Preview keys")
        ]

        for (identifier, label) in expectedButtons {
            let button = app.buttons[identifier]
            XCTAssertTrue(button.waitForExistence(timeout: 5))
            XCTAssertEqual(button.label, label)
            assertMinimumHitTarget(button)
        }

        XCTAssertTrue(app.buttons["soundKit.continue"].exists)
    }

    @MainActor
    func testSoundKitPassesAppleAccessibilityAudit() throws {
        let app = XCUIApplication()
        launchFresh(app)
        app.buttons["home.newJam"].tap()

        XCTAssertTrue(app.buttons["soundKit.option.afroGroove"].waitForExistence(timeout: 5))
        try assertAccessibilityAudit(app)

        app.buttons["soundKit.option.afroGroove"].tap()
        try assertAccessibilityAudit(app)

        let scrollView = app.scrollViews["soundKit.scroll"]
        let continueButton = app.buttons["soundKit.continue"]
        let keysPreview = app.buttons["soundKit.preview.keys"]
        XCTAssertTrue(keysPreview.waitForExistence(timeout: 5))
        XCTAssertTrue(
            positionForUnobstructedTap(
                keysPreview,
                in: scrollView,
                above: continueButton,
                attempts: 8
            )
        )
        XCTAssertTrue(app.staticTexts["Drums"].exists)
        XCTAssertTrue(app.staticTexts["Bass"].exists)
        XCTAssertTrue(app.staticTexts["Keys"].exists)
        try assertAccessibilityAudit(app)
    }

    @MainActor
    func testSoundKitPassesAppleAccessibilityAuditInDarkAppearance() throws {
        let app = XCUIApplication()
        launchFresh(app, appearance: .dark)
        app.buttons["home.newJam"].tap()

        XCTAssertTrue(app.buttons["soundKit.option.afroGroove"].waitForExistence(timeout: 5))
        try assertAccessibilityAudit(app)

        app.buttons["soundKit.option.afroGroove"].tap()
        try assertAccessibilityAudit(app)

        let scrollView = app.scrollViews["soundKit.scroll"]
        let continueButton = app.buttons["soundKit.continue"]
        let keysPreview = app.buttons["soundKit.preview.keys"]
        XCTAssertTrue(keysPreview.waitForExistence(timeout: 5))
        XCTAssertTrue(
            positionForUnobstructedTap(
                keysPreview,
                in: scrollView,
                above: continueButton,
                attempts: 8
            )
        )
        XCTAssertTrue(app.staticTexts["Drums"].exists)
        XCTAssertTrue(app.staticTexts["Bass"].exists)
        XCTAssertTrue(app.staticTexts["Keys"].exists)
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
            app.staticTexts["Play with your rhythm"].waitForExistence(timeout: 5)
        )
        captureScreenshot(of: app, named: "Readiness-integration-pending")

        let footerButton = app.buttons["readiness.touchOnly"]
        XCTAssertTrue(footerButton.waitForExistence(timeout: 5))
        XCTAssertTrue(footerButton.isEnabled)
        XCTAssertEqual(footerButton.label, "Play without camera")
        assertMinimumHitTarget(footerButton)

        XCTAssertFalse(
            app.buttons["readiness.continue"].exists,
            "Start Live Jam should appear only after real sensing readiness."
        )

        let enableSensing = app.buttons["readiness.enableSensing"]
        XCTAssertTrue(enableSensing.waitForExistence(timeout: 5))
        XCTAssertTrue(
            positionForUnobstructedTap(
                enableSensing,
                in: scrollView,
                above: footerButton,
                attempts: 6
            )
        )
        XCTAssertTrue(enableSensing.isEnabled)
        XCTAssertEqual(enableSensing.label, "Enable camera sensing")
        assertMinimumHitTarget(enableSensing)

        let privacy = app.buttons["readiness.privacyDetails"]
        XCTAssertTrue(privacy.waitForExistence(timeout: 5))
        XCTAssertTrue(
            positionForUnobstructedTap(
                privacy,
                in: scrollView,
                above: footerButton,
                attempts: 6
            )
        )
        assertMinimumHitTarget(privacy)

        let cameraNotStarted = app.staticTexts["readiness.cameraNotStarted"]
        XCTAssertTrue(cameraNotStarted.waitForExistence(timeout: 5))
        let integrationPending = app.staticTexts["readiness.integrationPending"]
        XCTAssertTrue(integrationPending.waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["readiness.fixtureNotice"].exists)
    }

    @MainActor
    func testLocalPresageActivationPromptDoesNotStartCamera() {
        let app = XCUIApplication()
        launchFresh(app)
        openReadiness(in: app)
        let enable = app.buttons["readiness.enableSensing"]
        let scroll = app.scrollViews["readiness.scroll"]
        let touch = app.buttons["readiness.touchOnly"]
        XCTAssertTrue(positionForUnobstructedTap(enable, in: scroll, above: touch, attempts: 6))
        enable.tap()
        let field = app.secureTextFields["presage.apiKey"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["presage.saveKey"].isEnabled)
        XCTAssertTrue(app.buttons["presage.cancel"].isHittable)
        app.buttons["presage.cancel"].tap()
        XCTAssertTrue(touch.waitForExistence(timeout: 5))
        XCTAssertTrue(touch.isEnabled)
        XCTAssertTrue(app.staticTexts["readiness.cameraNotStarted"].exists)
        XCTAssertFalse(app.buttons["readiness.continue"].exists)
    }

    @MainActor
    func testReadinessTouchOnlyStartsTheRealLocalGroove() {
        let app = XCUIApplication()
        launchFresh(app)
        openReadiness(in: app)

        let touchOnlyButton = app.buttons["readiness.touchOnly"]
        XCTAssertTrue(touchOnlyButton.waitForExistence(timeout: 5))
        XCTAssertTrue(touchOnlyButton.isEnabled)
        assertMinimumHitTarget(touchOnlyButton)
        touchOnlyButton.tap()

        XCTAssertTrue(app.navigationBars["Live Jam"].waitForExistence(timeout: 5))
        let audioStatus = app.staticTexts["liveJam.audioStatus"]
        XCTAssertTrue(audioStatus.waitForExistence(timeout: 5))
        XCTAssertTrue(
            waitForLabel("Playing", on: audioStatus, timeout: 8),
            "Touch-only Live Jam should start the real local groove."
        )
        XCTAssertEqual(app.staticTexts["liveJam.cameraStatus"].label, "Off — touch only")
        XCTAssertFalse(
            app.staticTexts["liveJam.connectionHeading"].exists,
            "Touch-only performance should not retain a sensing/setup section."
        )
        XCTAssertTrue(app.staticTexts["liveJam.barPosition"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["liveJam.beatPosition"].waitForExistence(timeout: 5))

        for track in ["percussion", "bass", "keys"] {
            let button = app.buttons["liveJam.editor.\(track)"]
            XCTAssertTrue(button.waitForExistence(timeout: 5))
            assertMinimumHitTarget(button)
            XCTAssertTrue((button.value as? String ?? "").contains("active steps in this bar"))
            XCTAssertFalse(app.buttons["liveJam.mute.\(track)"].exists)
            XCTAssertFalse(app.buttons["liveJam.solo.\(track)"].exists)
        }

        XCTAssertFalse(app.staticTexts["Pattern"].exists)
        XCTAssertFalse(app.staticTexts["Phrase"].exists)

        let drumsEditor = app.buttons["liveJam.editor.percussion"]
        XCTAssertTrue(drumsEditor.waitForExistence(timeout: 5))
        assertMinimumHitTarget(drumsEditor)
        drumsEditor.tap()

        for identifier in [
            "liveJam.voice.kick",
            "liveJam.voice.clap",
            "liveJam.voice.closedHat",
            "liveJam.voice.openHat",
            "liveJam.voice.shaker",
            "liveJam.voice.congaLow",
            "liveJam.voice.congaHigh"
        ] {
            XCTAssertTrue(
                app.descendants(matching: .any)[identifier].waitForExistence(timeout: 5),
                "The focused Drums editor must expose the real \(identifier) voice lane."
            )
        }

        let editorScroll = app.scrollViews["liveJam.editor.scroll"]
        XCTAssertTrue(editorScroll.waitForExistence(timeout: 5))
        if !app.buttons["liveJam.pattern.sparse"].isHittable { editorScroll.swipeDown() }

        for identifier in [
            "liveJam.pattern.sparse",
            "liveJam.pattern.steady",
            "liveJam.pattern.driving"
        ] {
            let patternButton = app.buttons[identifier]
            XCTAssertTrue(patternButton.waitForExistence(timeout: 5))
            assertMinimumHitTarget(patternButton)
        }

        let lightPattern = app.buttons["liveJam.pattern.sparse"]
        let fullPattern = app.buttons["liveJam.pattern.driving"]
        let patternToChange = (fullPattern.value as? String) == "Selected"
            ? lightPattern
            : fullPattern
        patternToChange.tap()
        XCTAssertTrue(waitForAccessibilityValue("Selected", on: patternToChange, timeout: 3))
        for identifier in ["liveJam.mute.percussion", "liveJam.solo.percussion"] {
            XCTAssertTrue(app.buttons[identifier].isHittable)
            assertMinimumHitTarget(app.buttons[identifier])
        }
        captureScreenshot(of: app, named: "LiveJam-Drums-sheet")
        app.buttons["liveJam.editor.done"].tap()

        let bassEditor = app.buttons["liveJam.editor.bass"]
        XCTAssertTrue(bassEditor.waitForExistence(timeout: 5))
        assertMinimumHitTarget(bassEditor)
        bassEditor.tap()
        XCTAssertTrue(app.descendants(matching: .any)["liveJam.voice.bassFoundation"].waitForExistence(timeout: 5))
        let grooveBass = app.buttons["liveJam.bassPhrase.groove"]
        let runBass = app.buttons["liveJam.bassPhrase.run"]
        let holdBass = app.buttons["liveJam.bassPhrase.hold"]
        XCTAssertTrue(grooveBass.waitForExistence(timeout: 5))
        if !runBass.isHittable { app.scrollViews["liveJam.editor.scroll"].swipeDown() }
        for phrase in [holdBass, grooveBass, runBass] {
            XCTAssertTrue(phrase.exists)
            assertMinimumHitTarget(phrase)
        }
        runBass.tap()
        XCTAssertTrue(waitForAccessibilityValue("Selected", on: runBass, timeout: 3))
        captureScreenshot(of: app, named: "LiveJam-Bass-phrase")
        holdBass.tap()
        XCTAssertTrue(waitForAccessibilityValue("Selected", on: holdBass, timeout: 3))
        assertMinimumHitTarget(app.buttons["liveJam.solo.bass"])
        assertMinimumHitTarget(app.buttons["liveJam.mute.bass"])
        let bassSolo = app.buttons["liveJam.solo.bass"]
        XCTAssertEqual(bassSolo.label, "Solo Bass")
        bassSolo.tap()
        XCTAssertEqual(bassSolo.label, "Unsolo Bass")
        bassSolo.tap()
        XCTAssertEqual(bassSolo.label, "Solo Bass")

        let bassMute = app.buttons["liveJam.mute.bass"]
        XCTAssertEqual(bassMute.label, "Mute Bass")
        bassMute.tap()
        XCTAssertEqual(bassMute.label, "Unmute Bass")
        bassMute.tap()
        XCTAssertEqual(bassMute.label, "Mute Bass")

        app.buttons["liveJam.editor.done"].tap()

        let keysEditor = app.buttons["liveJam.editor.keys"]
        XCTAssertTrue(keysEditor.waitForExistence(timeout: 5))
        keysEditor.tap()
        XCTAssertTrue(
            app.descendants(matching: .any)["liveJam.voice.keysLead"].waitForExistence(timeout: 5)
        )
        let liftedKeys = app.buttons["liveJam.phrase.lifted"]
        XCTAssertTrue(liftedKeys.waitForExistence(timeout: 5))
        assertMinimumHitTarget(liftedKeys)
        liftedKeys.tap()
        XCTAssertTrue(waitForAccessibilityValue("Selected", on: liftedKeys, timeout: 3))
        for identifier in ["liveJam.mute.keys", "liveJam.solo.keys"] {
            XCTAssertTrue(app.buttons[identifier].isHittable)
            assertMinimumHitTarget(app.buttons[identifier])
        }
        captureScreenshot(of: app, named: "LiveJam-Keys-sheet")
        app.buttons["liveJam.editor.done"].tap()

        captureScreenshot(of: app, named: "LiveJam-playing")

        let pauseButton = app.buttons["liveJam.pause"]
        XCTAssertTrue(pauseButton.waitForExistence(timeout: 5))
        assertMinimumHitTarget(pauseButton)
        pauseButton.tap()

        let resumeButton = app.buttons["liveJam.resume"]
        XCTAssertTrue(resumeButton.waitForExistence(timeout: 5))
        assertMinimumHitTarget(resumeButton)
        resumeButton.tap()

        XCTAssertTrue(app.buttons["liveJam.pause"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testTouchOnlyFinishSavesExactLoopAndReturnsHomeWithSavedRow() {
        let app = XCUIApplication()
        launchFresh(app, fixtureMode: "save-success")
        finishTouchOnlyJam(in: app)

        XCTAssertEqual(app.staticTexts["jamResult.kit"].label, "Afro Groove")
        XCTAssertEqual(app.staticTexts["jamResult.saveStatus"].label, "Not saved yet")
        XCTAssertEqual(
            app.staticTexts["jamResult.saveMessage"].label,
            "Save this loop to keep it in your library."
        )
        XCTAssertEqual(app.staticTexts["jamResult.duration"].label, "0:20")
        XCTAssertEqual(app.staticTexts["jamResult.bars"].label, "8")
        XCTAssertEqual(app.staticTexts["jamResult.tempo"].label, "96 BPM")
        XCTAssertEqual(app.staticTexts["jamResult.meter"].label, "4/4")

        for identifier in [
            "jamResult.track.percussion",
            "jamResult.track.bass",
            "jamResult.track.keys"
        ] {
            XCTAssertTrue(
                app.otherElements[identifier].waitForExistence(timeout: 5),
                "The result must show the real opening pattern for \(identifier)."
            )
        }

        let save = app.buttons["jamResult.save"]
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        XCTAssertEqual(save.label, "Save to Library")
        assertMinimumHitTarget(save)
        XCTAssertTrue(app.buttons["jamResult.notNow"].exists)
        XCTAssertFalse(app.buttons["jamResult.replay"].exists)
        XCTAssertFalse(app.buttons["jamResult.edit"].exists)
        XCTAssertFalse(app.buttons["jamResult.remix"].exists)
        XCTAssertFalse(app.buttons["jamResult.share"].exists)
        XCTAssertFalse(app.buttons["liveJam.pause"].exists)
        XCTAssertFalse(app.navigationBars["Live Jam"].exists)
        XCTAssertEqual(app.navigationBars["Your Loop"].buttons.count, 0)

        captureScreenshot(of: app, named: "JamResult-unsaved")
        save.tap()

        let savedStatus = app.staticTexts["jamResult.saveStatus"]
        XCTAssertTrue(
            waitForLabel("Saved to your library", on: savedStatus, timeout: 8)
        )
        XCTAssertEqual(
            app.staticTexts["jamResult.saveMessage"].label,
            "You’ll find it on Home."
        )
        XCTAssertFalse(app.buttons["jamResult.save"].exists)

        let done = app.buttons["jamResult.done"]
        XCTAssertTrue(done.waitForExistence(timeout: 5))
        assertMinimumHitTarget(done)
        captureScreenshot(of: app, named: "JamResult-saved")
        done.tap()

        XCTAssertTrue(app.buttons["home.newJam"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.navigationBars["Your Loop"].exists)
        XCTAssertFalse(app.buttons["liveJam.pause"].exists)

        let savedLoop = app.buttons
            .matching(
                NSPredicate(
                    format: "identifier BEGINSWITH %@ AND label CONTAINS %@",
                    "home.loop.", ", Afro Groove, 0:20"
                )
            )
            .firstMatch
        XCTAssertTrue(
            savedLoop.waitForExistence(timeout: 8),
            "A successful Save must refresh Home from the same repository."
        )
        assertMinimumHitTarget(savedLoop)
    }

    @MainActor
    func testJamResultSaveFailureStaysOnResultAndRetrySucceeds() {
        let app = XCUIApplication()
        launchFresh(app, fixtureMode: "save-fail-once")
        finishTouchOnlyJam(in: app)

        let save = app.buttons["jamResult.save"]
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        save.tap()

        let status = app.staticTexts["jamResult.saveStatus"]
        XCTAssertTrue(waitForLabel("Couldn’t save", on: status, timeout: 8))
        XCTAssertEqual(
            app.staticTexts["jamResult.saveMessage"].label,
            "Your loop is still here. Try again."
        )
        XCTAssertTrue(app.navigationBars["Your Loop"].exists)
        XCTAssertFalse(app.buttons["jamResult.done"].exists)

        let retry = app.buttons["jamResult.save"]
        XCTAssertTrue(retry.waitForExistence(timeout: 5))
        XCTAssertEqual(retry.label, "Try again")
        assertMinimumHitTarget(retry)
        captureScreenshot(of: app, named: "JamResult-save-error")
        retry.tap()

        XCTAssertTrue(
            waitForLabel("Saved to your library", on: status, timeout: 8)
        )
        XCTAssertTrue(app.buttons["jamResult.done"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testJamResultPassesAccessibilityAuditAtAX3() throws {
        let app = XCUIApplication()
        launchFresh(
            app,
            additionalArguments: [
                "-UIPreferredContentSizeCategoryName",
                "UICTContentSizeCategoryAccessibilityXXXL"
            ]
        )
        finishTouchOnlyJam(in: app)

        let heading = app.staticTexts["jamResult.heading"]
        XCTAssertTrue(heading.waitForExistence(timeout: 5))
        XCTAssertTrue(heading.isHittable)
        captureScreenshot(of: app, named: "JamResult-accessibility-xxxl")
        try assertAccessibilityAudit(app)
    }

    @MainActor
    func testJamResultPassesAccessibilityAuditAtAX3InDarkAppearance() throws {
        let app = XCUIApplication()
        launchFresh(
            app,
            appearance: .dark,
            additionalArguments: [
                "-UIPreferredContentSizeCategoryName",
                "UICTContentSizeCategoryAccessibilityXXXL"
            ]
        )
        finishTouchOnlyJam(in: app)

        let heading = app.staticTexts["jamResult.heading"]
        XCTAssertTrue(heading.waitForExistence(timeout: 5))
        XCTAssertTrue(heading.isHittable)
        captureScreenshot(of: app, named: "JamResult-accessibility-xxxl-dark")
        try assertAccessibilityAudit(app)
    }

    @MainActor
    func testLiveJamSignalTransitionsKeepLayoutStable() {
        let app = XCUIApplication()
        launchFresh(app, fixtureMode: "readiness-ready",
                    additionalArguments: ["-LOOPLAB_UI_TEST_SIGNAL_TRANSITIONS"])
        openReadiness(in: app)
        let start = app.buttons["readiness.continue"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        start.tap()
        let pulse = app.descendants(matching: .any)["liveJam.pulseSignal"]
        let breath = app.descendants(matching: .any)["liveJam.breathSignal"]
        let heading = app.staticTexts["liveJam.grooveHeading"]
        let finish = app.buttons["liveJam.finish"]
        let next = app.buttons["liveJam.layoutFixtureNext"]
        XCTAssertTrue(heading.waitForExistence(timeout: 12))
        XCTAssertTrue(finish.waitForExistence(timeout: 5))
        XCTAssertTrue(next.isHittable)
        let initialHeadingY = heading.frame.minY
        let initialFinishY = finish.frame.minY
        let readings = [("72 BPM", "12 / min"), ("105 BPM", "24 / min"), ("Unavailable", "Unavailable")]
        for reading in readings {
            next.tap()
            XCTAssertTrue(waitForLabel("Pulse. \(reading.0). Signal target: Drums", on: pulse, timeout: 5))
            XCTAssertTrue(waitForLabel("Breath. \(reading.1). Signal target: Keys phrase", on: breath, timeout: 5))
            XCTAssertEqual(heading.frame.minY, initialHeadingY, accuracy: 2, "Metrics must not move instrument controls")
            XCTAssertEqual(finish.frame.minY, initialFinishY, accuracy: 2, "Transport must stay anchored")
        }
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
        XCTAssertEqual(app.staticTexts["liveJam.profileTempo"].label, "Bounce · 96 BPM")
        let audioStatus = app.staticTexts["liveJam.audioStatus"]
        XCTAssertTrue(audioStatus.waitForExistence(timeout: 5))
        XCTAssertTrue(
            waitForLabel("Playing", on: audioStatus, timeout: 8),
            "The base groove should start independently of sensing readiness."
        )
        XCTAssertEqual(app.staticTexts["liveJam.cameraStatus"].label, "Not connected")
        XCTAssertFalse(
            app.buttons["liveJam.restartSensing"].exists,
            "The test-only sensing-ready fixture must never expose a fake production restart path."
        )
        XCTAssertFalse(
            app.staticTexts["liveJam.kitSelected"].exists,
            "The selected kit is already presented in its own section; avoid redundant copy."
        )
        XCTAssertTrue(app.staticTexts["liveJam.barPosition"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["liveJam.pause"].exists)
        let pulseSignal = app.descendants(matching: .any)["liveJam.pulseSignal"]
        let breathSignal = app.descendants(matching: .any)["liveJam.breathSignal"]
        let chestSignal = app.descendants(matching: .any)["liveJam.chestSignal"]
        let abdomenSignal = app.descendants(matching: .any)["liveJam.abdomenSignal"]
        XCTAssertTrue(pulseSignal.exists)
        XCTAssertTrue(breathSignal.exists)
        XCTAssertTrue(
            chestSignal.exists,
            "Sensing Live Jam must expose chest movement → Keys tone causality."
        )
        XCTAssertTrue(
            abdomenSignal.exists,
            "Sensing Live Jam must expose abdominal movement → Bass causality."
        )
        XCTAssertTrue(pulseSignal.label.contains("Signal target: Drums"))
        XCTAssertTrue(breathSignal.label.contains("Signal target: Keys phrase"))
        XCTAssertTrue(chestSignal.label.contains("Not connected"))
        XCTAssertTrue(chestSignal.label.contains("Signal target: Keys tone"))
        XCTAssertTrue(abdomenSignal.label.contains("Not connected"))
        XCTAssertTrue(abdomenSignal.label.contains("Signal target: Bass"))
        let expressionSignal = app.descendants(matching: .any)["liveJam.expressionSignal"]
        XCTAssertTrue(expressionSignal.exists)
        XCTAssertTrue(expressionSignal.label.contains("Waiting"))
        let finishButton = app.buttons["liveJam.finish"]
        XCTAssertTrue(finishButton.waitForExistence(timeout: 5))
        assertMinimumHitTarget(finishButton)
        XCTAssertTrue(finishButton.isHittable)
        XCTAssertGreaterThan(finishButton.frame.midY, app.frame.midY)
        XCTAssertTrue(app.descendants(matching: .any)["sensing.cameraPreview"].exists)
        // This is a navigation fixture, not a genuine SmartSpectra camera run.
        captureScreenshot(of: app, named: "LiveJam-approved-layout-no-camera-fixture")

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(
            app.staticTexts["Camera ready"].waitForExistence(timeout: 5)
        )
        XCTAssertEqual(app.staticTexts["readiness.selectedKit"].label, "Afro Groove · Bounce")
    }


#if DEBUG
    @MainActor
    func testDeveloperSignalInspectorShowsAllFiveChannelsWithoutInventingSamples() {
        let app = XCUIApplication()
        launchFresh(app, fixtureMode: "readiness-ready")
        openReadiness(in: app)

        let continueButton = app.buttons["readiness.continue"]
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5))
        continueButton.tap()

        let inspectorButton = app.buttons["liveJam.signalInspector"]
        XCTAssertTrue(
            inspectorButton.waitForExistence(timeout: 5),
            "The sensing-mode debug build should expose the local Signal Inspector."
        )
        assertMinimumHitTarget(inspectorButton)
        inspectorButton.tap()

        XCTAssertTrue(app.navigationBars["Signal Inspector"].waitForExistence(timeout: 5))
        XCTAssertTrue(
            app.descendants(matching: .any)
                .matching(identifier: "signalInspector.noSamples")
                .firstMatch.waitForExistence(timeout: 5),
            "A test-only readiness fixture must not fabricate sensor samples."
        )

        let inspectorList = app.descendants(matching: .any)
            .matching(identifier: "signalInspector.list")
            .firstMatch
        XCTAssertTrue(inspectorList.waitForExistence(timeout: 5))

        let metricIdentifiers = [
            "signalInspector.metric.pulseRate",
            "signalInspector.metric.breathingRate",
            "signalInspector.metric.chestTrace",
            "signalInspector.metric.abdomenTrace",
            "signalInspector.metric.expressions"
        ]
        for identifier in metricIdentifiers {
            let metricHeader = app.descendants(matching: .any)
                .matching(identifier: identifier)
                .firstMatch
            var scrollAttempts = 0
            while !metricHeader.exists && scrollAttempts < 10 {
                inspectorList.swipeUp()
                scrollAttempts += 1
            }
            XCTAssertTrue(
                metricHeader.waitForExistence(timeout: 3),
                "Signal Inspector must account for every requested SDK channel after \(scrollAttempts) scrolls: \(identifier)"
            )
        }
        XCTAssertTrue(app.buttons["signalInspector.done"].exists)
    }

#endif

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
        let audioStatus = app.staticTexts["liveJam.audioStatus"]
        XCTAssertTrue(audioStatus.waitForExistence(timeout: 5))
        XCTAssertTrue(waitForLabel("Playing", on: audioStatus, timeout: 8))

        let title = app.navigationBars["Live Jam"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertTrue(title.isHittable, "The single Live Jam navigation title must remain visible. frame=\(title.frame) scroll=\(scrollView.frame)")
        let selectedKit = app.staticTexts["liveJam.selectedKit"]
        XCTAssertTrue(selectedKit.waitForExistence(timeout: 5))
        XCTAssertTrue(
            waitForElementFullyVisible(selectedKit, in: scrollView, timeout: 5),
            "The selected kit must be fully visible before the fresh-launch audit. frame=\(selectedKit.frame) scroll=\(scrollView.frame)"
        )
        XCTAssertTrue(app.staticTexts["liveJam.audioStatus"].exists)
        XCTAssertTrue(app.staticTexts["liveJam.cameraStatus"].exists)
        let finishButton = app.buttons["liveJam.finish"]
        XCTAssertTrue(finishButton.waitForExistence(timeout: 5))
        XCTAssertLessThanOrEqual(
            scrollView.frame.maxY, finishButton.frame.minY + 1,
            "Transport must not overlap the scroll viewport."
        )
        let headingAtLaunch = app.staticTexts["liveJam.connectionHeading"]
        XCTAssertTrue(headingAtLaunch.waitForExistence(timeout: 5))
        XCTAssertTrue(
            waitForElementFullyVisible(headingAtLaunch, in: scrollView, timeout: 5),
            "Live signals heading should be fully visible at AX3 before the audit. frame=\(headingAtLaunch.frame) scroll=\(scrollView.frame)"
        )
        print("LIVEJAM_A11Y_GEOMETRY|appearance=light|title=\(title.frame)|scroll=\(scrollView.frame)")
        captureScreenshot(of: app, named: "LiveJam-accessibility-xxxl")

        try assertAccessibilityAudit(app)
        let connectionHeading = app.staticTexts["liveJam.connectionHeading"]
        XCTAssertTrue(
            positionElementFullyVisible(connectionHeading, in: scrollView, attempts: 8),
            "Connection heading must remain reachable at AX3. frame=\(connectionHeading.frame) scroll=\(scrollView.frame)"
        )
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
        let audioStatus = app.staticTexts["liveJam.audioStatus"]
        XCTAssertTrue(audioStatus.waitForExistence(timeout: 5))
        XCTAssertTrue(
            waitForLabel("Playing", on: audioStatus, timeout: 8),
            "Audio must actually report Playing within eight seconds; observed label: \(audioStatus.label); recovery message: \(app.descendants(matching: .any)["liveJam.audioMessage"].exists ? app.descendants(matching: .any)["liveJam.audioMessage"].label : "none")"
        )

        let title = app.navigationBars["Live Jam"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertTrue(title.isHittable, "The single Live Jam navigation title must remain visible. frame=\(title.frame) scroll=\(scrollView.frame)")
        let selectedKit = app.staticTexts["liveJam.selectedKit"]
        XCTAssertTrue(selectedKit.waitForExistence(timeout: 5))
        XCTAssertTrue(
            waitForElementFullyVisible(selectedKit, in: scrollView, timeout: 5),
            "The selected kit must be fully visible before the fresh-launch audit. frame=\(selectedKit.frame) scroll=\(scrollView.frame)"
        )
        XCTAssertTrue(app.staticTexts["liveJam.audioStatus"].exists)
        XCTAssertTrue(app.staticTexts["liveJam.cameraStatus"].exists)
        let finishButton = app.buttons["liveJam.finish"]
        XCTAssertTrue(finishButton.waitForExistence(timeout: 5))
        XCTAssertLessThanOrEqual(
            scrollView.frame.maxY, finishButton.frame.minY + 1,
            "Transport must not overlap the scroll viewport."
        )
        let headingAtLaunch = app.staticTexts["liveJam.connectionHeading"]
        XCTAssertTrue(headingAtLaunch.waitForExistence(timeout: 5))
        XCTAssertTrue(
            waitForElementFullyVisible(headingAtLaunch, in: scrollView, timeout: 5),
            "Live signals heading should be fully visible at AX3 before the audit. frame=\(headingAtLaunch.frame) scroll=\(scrollView.frame)"
        )
        print("LIVEJAM_A11Y_GEOMETRY|appearance=dark|title=\(title.frame)|scroll=\(scrollView.frame)")
        captureScreenshot(of: app, named: "LiveJam-accessibility-xxxl-dark")

        try assertAccessibilityAudit(app)
        let connectionHeading = app.staticTexts["liveJam.connectionHeading"]
        XCTAssertTrue(
            positionElementFullyVisible(connectionHeading, in: scrollView, attempts: 8),
            "Connection heading must remain reachable at AX3. frame=\(connectionHeading.frame) scroll=\(scrollView.frame)"
        )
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

        try assertReadinessSetupAccessibility(in: app, appearance: "light")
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

        try assertReadinessSetupAccessibility(in: app, appearance: "dark")
    }

    @MainActor
    private func assertReadinessSetupAccessibility(
        in app: XCUIApplication,
        appearance: String
    ) throws {
        let scrollView = app.scrollViews["readiness.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))

        let heading = app.staticTexts["readiness.introductionHeading"]
        XCTAssertTrue(heading.waitForExistence(timeout: 5))
        XCTAssertEqual(heading.label, "Play with your rhythm")
        XCTAssertTrue(
            waitForElementFullyVisible(heading, in: scrollView, timeout: 5),
            "Readiness should open on its concise first step. heading=\(heading.frame) scroll=\(scrollView.frame)"
        )

        let explanation = app.staticTexts["readiness.introductionExplanation"]
        XCTAssertTrue(explanation.waitForExistence(timeout: 5))
        XCTAssertEqual(
            explanation.label,
            "Use live pulse and breathing to change the jam."
        )

        XCTAssertFalse(
            app.buttons["readiness.continue"].exists,
            "The sensing-only primary action should stay out of the initial setup screen."
        )
        let footerButton = app.buttons["readiness.touchOnly"]
        XCTAssertTrue(footerButton.waitForExistence(timeout: 5))
        assertMinimumHitTarget(footerButton)
        XCTAssertLessThanOrEqual(
            scrollView.frame.maxY,
            footerButton.frame.minY + 1,
            "The Readiness scroll viewport must end above the fixed fallback footer at AX3."
        )

        let enable = app.buttons["readiness.enableSensing"]
        XCTAssertTrue(enable.waitForExistence(timeout: 5))
        XCTAssertTrue(
            positionForUnobstructedTap(
                enable,
                in: scrollView,
                above: footerButton,
                attempts: 8
            )
        )
        assertMinimumHitTarget(enable)

        let privacy = app.buttons["readiness.privacyDetails"]
        XCTAssertTrue(privacy.waitForExistence(timeout: 5))
        XCTAssertTrue(
            positionForUnobstructedTap(
                privacy,
                in: scrollView,
                above: footerButton,
                attempts: 8
            )
        )
        assertMinimumHitTarget(privacy)

        captureScreenshot(of: app, named: "Readiness-setup-xxxl-\(appearance)")
        print("READINESS_A11Y_GEOMETRY|appearance=\(appearance)|heading=\(heading.frame)|scroll=\(scrollView.frame)|footer=\(footerButton.frame)")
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
        XCTAssertTrue(app.navigationBars["Settings & Privacy"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.segmentedControls["settings.appearance"].waitForExistence(timeout: 5))
        let haptics = app.switches["settings.haptics"]
        XCTAssertTrue(haptics.waitForExistence(timeout: 5))
        XCTAssertTrue(haptics.isHittable)
        assertMinimumHitTarget(haptics)
        XCTAssertTrue(app.staticTexts["Camera runs only during a sensing jam"].exists)
        XCTAssertTrue(app.staticTexts["Raw camera video is not saved"].exists)

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.buttons["home.newJam"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["home.newJam"].exists)

        let guideButton = app.buttons["home.controlGuide"]
        XCTAssertTrue(guideButton.waitForExistence(timeout: 5))
        XCTAssertEqual(guideButton.label, "Learn the controls")
        assertMinimumHitTarget(guideButton)
        guideButton.tap()
        XCTAssertTrue(app.navigationBars["Control Guide"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["controlGuide.heading"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["controlGuide.heading"].label, "Shape the loop two ways")
        XCTAssertTrue(app.descendants(matching: .any)["controlGuide.pulseLesson"].exists)
        XCTAssertTrue(app.descendants(matching: .any)["controlGuide.breathLesson"].exists)
        XCTAssertTrue(app.descendants(matching: .any)["controlGuide.abdomenLesson"].exists)
        XCTAssertTrue(app.staticTexts["Touch is always available"].exists)
        XCTAssertFalse(app.staticTexts["LIFT"].exists)
        XCTAssertFalse(app.staticTexts["SPARK"].exists)
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.buttons["home.newJam"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testControlGuideSupportsAccessibilityTextSizeAndDarkAppearance() {
        let app = XCUIApplication()
        launchFresh(
            app,
            appearance: .dark,
            additionalArguments: [
                "-UIPreferredContentSizeCategoryName",
                "UICTContentSizeCategoryAccessibilityXXXL"
            ]
        )

        let guideButton = app.buttons["home.controlGuide"]
        XCTAssertTrue(guideButton.waitForExistence(timeout: 5))
        if !guideButton.isHittable {
            app.scrollViews.firstMatch.swipeUp()
        }
        XCTAssertTrue(guideButton.isHittable)
        assertMinimumHitTarget(guideButton)
        guideButton.tap()

        let heading = app.staticTexts["controlGuide.heading"]
        XCTAssertTrue(heading.waitForExistence(timeout: 5))
        XCTAssertGreaterThan(heading.frame.height, CGFloat(44))

        let scroll = app.scrollViews["controlGuide.scroll"]
        XCTAssertTrue(scroll.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["controlGuide.pulseLesson"].exists)
        XCTAssertTrue(app.descendants(matching: .any)["controlGuide.breathLesson"].exists)
        XCTAssertTrue(app.descendants(matching: .any)["controlGuide.abdomenLesson"].exists)

        let cameraNote = app.descendants(matching: .any)["controlGuide.cameraNote"]
        for _ in 0..<4 where !cameraNote.exists {
            scroll.swipeUp()
        }
        XCTAssertTrue(app.staticTexts["Touch is always available"].waitForExistence(timeout: 5))
        XCTAssertTrue(cameraNote.waitForExistence(timeout: 5))
        captureScreenshot(of: app, named: "ControlGuide-accessibility-dark")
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
        let heading = app.buttons["home.newJam"]
        XCTAssertTrue(heading.waitForExistence(timeout: 5))
        assertMinimumHitTarget(heading)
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
        if !loopRow.isHittable { app.scrollViews.firstMatch.swipeUp() }
        XCTAssertTrue(loopRow.isHittable)
        assertMinimumHitTarget(loopRow)

        let guideButton = app.buttons["home.controlGuide"]
        XCTAssertTrue(guideButton.waitForExistence(timeout: 5))
        XCTAssertTrue(guideButton.isHittable)
        assertMinimumHitTarget(guideButton)
    }


    @MainActor
    private func finishTouchOnlyJam(in app: XCUIApplication) {
        openReadiness(in: app)

        let touchOnlyButton = app.buttons["readiness.touchOnly"]
        XCTAssertTrue(touchOnlyButton.waitForExistence(timeout: 5))
        XCTAssertTrue(touchOnlyButton.isEnabled)
        touchOnlyButton.tap()

        XCTAssertTrue(app.navigationBars["Live Jam"].waitForExistence(timeout: 5))
        let audioStatus = app.staticTexts["liveJam.audioStatus"]
        XCTAssertTrue(audioStatus.waitForExistence(timeout: 5))
        XCTAssertTrue(waitForLabel("Playing", on: audioStatus, timeout: 8))

        let finish = app.buttons["liveJam.finish"]
        XCTAssertTrue(finish.waitForExistence(timeout: 5))
        XCTAssertTrue(waitForEnabledState(on: finish, timeout: 3))
        assertMinimumHitTarget(finish)
        finish.tap()

        XCTAssertTrue(app.navigationBars["Your Loop"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["jamResult.heading"].waitForExistence(timeout: 5))
    }

    @MainActor
    private func openReadiness(in app: XCUIApplication) {
        let newJamButton = app.buttons["home.newJam"]
        XCTAssertTrue(newJamButton.waitForExistence(timeout: 5))
        newJamButton.tap()

        XCTAssertTrue(app.buttons["soundKit.option.afroGroove"].waitForExistence(timeout: 5))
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
            app.navigationBars["Camera Setup"]
                .waitForExistence(timeout: 5)
        )
    }

    @MainActor
    private func positionElementFullyVisible(
        _ element: XCUIElement,
        in scrollView: XCUIElement,
        attempts: Int
    ) -> Bool {
        guard scrollView.exists else { return false }

        for _ in 0..<attempts {
            let elementFrame = element.frame
            let viewportFrame = scrollView.frame
            let visibleTop = viewportFrame.minY + 8
            let visibleBottom = viewportFrame.maxY - 8

            if element.exists,
               elementFrame.minY >= visibleTop,
               elementFrame.maxY <= visibleBottom,
               element.isHittable {
                return true
            }

            let startY: CGFloat
            let endY: CGFloat
            if elementFrame.maxY < visibleTop {
                // Element is above the viewport: move content downward.
                startY = 0.35
                endY = 0.68
            } else {
                // Element is below the viewport (or not yet laid out): move content upward.
                startY = 0.72
                endY = 0.42
            }

            let start = scrollView.coordinate(
                withNormalizedOffset: CGVector(dx: 0.5, dy: startY)
            )
            let end = scrollView.coordinate(
                withNormalizedOffset: CGVector(dx: 0.5, dy: endY)
            )
            start.press(forDuration: 0.05, thenDragTo: end)
        }

        let elementFrame = element.frame
        let viewportFrame = scrollView.frame
        return element.exists
            && elementFrame.minY >= viewportFrame.minY + 8
            && elementFrame.maxY <= viewportFrame.maxY - 8
            && element.isHittable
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
    private func waitForLabel(
        _ expectedLabel: String,
        on element: XCUIElement,
        timeout: TimeInterval
    ) -> Bool {
        let predicate = NSPredicate { object, _ in
            (object as? XCUIElement)?.label == expectedLabel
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
    private func openRemixForAccessibility(in app: XCUIApplication) {
        let loopRow = app.buttons["home.loop.\(fixtureLoopID)"]
        XCTAssertTrue(loopRow.waitForExistence(timeout: 10))
        loopRow.tap()

        let savedScroll = app.scrollViews["yourLoop.scroll"]
        XCTAssertTrue(savedScroll.waitForExistence(timeout: 5))
        let remix = app.buttons["yourLoop.remix"]
        XCTAssertTrue(remix.waitForExistence(timeout: 5))
        for _ in 0..<6 where !remix.isHittable {
            savedScroll.swipeUp()
        }
        XCTAssertTrue(remix.isHittable)
        remix.tap()

        XCTAssertTrue(app.navigationBars["Remix"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["remix.heading"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.scrollViews["remix.scroll"].waitForExistence(timeout: 5))
    }

    @MainActor
    private func assertRemixSectionsReachable(in app: XCUIApplication) {
        let scroll = app.scrollViews["remix.scroll"]

        for identifier in [
            "remix.feelHeading",
            "remix.previewHeading",
            "remix.saveHeading"
        ] {
            let heading = app.staticTexts[identifier]
            XCTAssertTrue(heading.waitForExistence(timeout: 5))
            for _ in 0..<7 where !heading.isHittable {
                scroll.swipeUp()
            }
            XCTAssertTrue(
                heading.isHittable,
                "\(identifier) must remain reachable at AX3."
            )
        }

        // The section-heading checks leave the scroll view near the bottom.
        // Return to the top once, then walk the choices in document order.
        // At AX3 each row may fill most of the viewport, so later choices
        // must advance downward with swipeUp rather than repeatedly moving
        // back toward the top.
        for _ in 0..<8 {
            scroll.swipeDown()
        }

        for identifier in [
            "remix.feel.lighter",
            "remix.feel.original",
            "remix.feel.fuller"
        ] {
            let choice = app.buttons[identifier]
            XCTAssertTrue(choice.waitForExistence(timeout: 5))
            for _ in 0..<8 where !choice.isHittable {
                scroll.swipeUp()
            }
            XCTAssertTrue(
                choice.isHittable,
                "\(identifier) must remain reachable at AX3."
            )
            assertMinimumHitTarget(choice)
        }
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
        let selectedFixtureMode = fixtureMode ?? "empty"
        app.launchArguments = additionalArguments + [
            "-LOOPLAB_UI_TEST_MODE",
            selectedFixtureMode
        ]
        app.launchEnvironment["LOOPLAB_UI_TEST_MODE"] = selectedFixtureMode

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
