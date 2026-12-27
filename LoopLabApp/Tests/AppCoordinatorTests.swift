import XCTest
import LoopLabCore
@testable import LoopLab

@MainActor
final class AppCoordinatorTests: XCTestCase {
    #if DEBUG
    func testLocalCredentialLifecycleNeverRequestsCameraByItself() throws {
        let store = TestOnlyPresageCredentialStore()
        let camera = CoordinatorCameraPermission(state: .notDetermined)
        let coordinator = AppCoordinator(
            cameraPermissionService: camera,
            sensingAuthenticationProvider: {
                (try? store.load()).map(SmartSpectraAuthentication.apiKey) ?? .missingCredential
            },
            localPresageCredentials: store
        )
        XCTAssertTrue(coordinator.shouldPromptForPresageCredential())
        XCTAssertFalse(coordinator.hasLocalPresageCredential)
        XCTAssertFalse(coordinator.saveLocalPresageCredential("bad key"))
        XCTAssertTrue(coordinator.saveLocalPresageCredential("fixture-key"))
        XCTAssertTrue(coordinator.hasLocalPresageCredential)
        XCTAssertFalse(coordinator.shouldPromptForPresageCredential())
        XCTAssertTrue(coordinator.removeLocalPresageCredential())
        XCTAssertFalse(coordinator.hasLocalPresageCredential)
        XCTAssertTrue(coordinator.shouldPromptForPresageCredential())
        XCTAssertEqual(camera.requestCount, 0)
        XCTAssertFalse(coordinator.sensingService.isCaptureActive)
    }
    #endif

    func testOpeningControlGuideDoesNotResolveAuthenticationOrStartCamera() {
        var authenticationResolutionCount = 0
        let camera = CoordinatorCameraPermission(state: .notDetermined)
        let coordinator = AppCoordinator(
            cameraPermissionService: camera,
            sensingAuthenticationProvider: {
                authenticationResolutionCount += 1
                return .missingCredential
            }
        )

        coordinator.openControlGuide()

        XCTAssertEqual(coordinator.path, [.controlGuide])
        XCTAssertEqual(authenticationResolutionCount, 0)
        XCTAssertEqual(camera.requestCount, 0)
        XCTAssertFalse(coordinator.sensingService.isCaptureActive)
        XCTAssertEqual(coordinator.sensingService.phase, .configured)
    }

    func testHomeAndReadinessDoNotResolvePresageAuthenticationBeforeExplicitSensingIntent() {
        var authenticationResolutionCount = 0
        let camera = CoordinatorCameraPermission(state: .authorized)
        let coordinator = AppCoordinator(
            cameraPermissionService: camera,
            sensingAuthenticationProvider: {
                authenticationResolutionCount += 1
                return .missingCredential
            }
        )

        // Cold launch constructs the coordinator without resolving provider auth.
        XCTAssertEqual(authenticationResolutionCount, 0)
        XCTAssertEqual(camera.requestCount, 0)

        coordinator.beginNewJam()
        let sessionID = coordinator.sessionStore.currentSession!.id
        XCTAssertTrue(coordinator.sessionStore.selectKit(.afroGroove, for: sessionID))
        XCTAssertTrue(coordinator.continueToReadiness(sessionID: sessionID))

        // Browsing Home, Sound Kit and Camera Setup does not authenticate or start capture.
        XCTAssertEqual(authenticationResolutionCount, 0)
        XCTAssertEqual(camera.requestCount, 0)
        XCTAssertFalse(coordinator.sensingService.isCaptureActive)
        XCTAssertEqual(coordinator.readinessStore.state.sensing, .notConnected)
    }

    func testReadinessEntryPolicyAllowsLiveJamOnceCaptureIsRunning() {
        let ready = ReadinessPresentationState(
            cameraAccess: .authorized,
            sensing: .ready
        )

        XCTAssertTrue(
            ReadinessEntryPolicy.canEnterSensingJam(
                state: ready,
                sensingPhase: .running,
                isCaptureActive: true
            )
        )
        XCTAssertFalse(
            ReadinessEntryPolicy.canEnterSensingJam(
                state: ready,
                sensingPhase: .starting,
                isCaptureActive: true
            )
        )
        XCTAssertFalse(
            ReadinessEntryPolicy.canEnterSensingJam(
                state: ready,
                sensingPhase: .running,
                isCaptureActive: false
            )
        )
    }

    func testRapidNewJamActivationCreatesOnlyOneSessionAndRoute() {
        let coordinator = AppCoordinator()

        coordinator.beginNewJam()
        guard let firstSessionID = coordinator.sessionStore.currentSession?.id else {
            XCTFail("New Jam should create a session.")
            return
        }

        coordinator.beginNewJam()

        XCTAssertEqual(coordinator.sessionStore.currentSession?.id, firstSessionID)
        XCTAssertEqual(coordinator.path, [.soundKit(sessionID: firstSessionID)])
    }

    func testAfroGrooveSelectionUpdatesTheCurrentSessionOnlyOnce() {
        let coordinator = AppCoordinator()
        coordinator.beginNewJam()
        guard let sessionID = coordinator.sessionStore.currentSession?.id else {
            XCTFail("New Jam should create a session.")
            return
        }

        XCTAssertTrue(coordinator.sessionStore.selectKit(.afroGroove, for: sessionID))
        XCTAssertFalse(coordinator.sessionStore.selectKit(.afroGroove, for: sessionID))
        XCTAssertEqual(coordinator.sessionStore.currentSession?.id, sessionID)
        XCTAssertEqual(coordinator.sessionStore.currentSession?.selectedKit, .afroGroove)
    }

    func testAfroGrooveSelectionDefaultsToBounceAndProfileCanChange() {
        let coordinator = AppCoordinator()
        coordinator.beginNewJam()
        guard let sessionID = coordinator.sessionStore.currentSession?.id else {
            return XCTFail("New Jam should create a session.")
        }

        XCTAssertTrue(coordinator.sessionStore.selectKit(.afroGroove, for: sessionID))
        XCTAssertEqual(coordinator.sessionStore.currentSession?.selectedProfile, .bounce)

        XCTAssertTrue(coordinator.sessionStore.selectProfile(.drive, for: sessionID))
        XCTAssertEqual(coordinator.sessionStore.currentSession?.selectedProfile, .drive)
        XCTAssertFalse(coordinator.sessionStore.selectProfile(.drive, for: sessionID))
    }

    func testContinueRequiresASelectedKitAndPreservesTheSameSession() {
        let coordinator = AppCoordinator()
        coordinator.beginNewJam()
        guard let sessionID = coordinator.sessionStore.currentSession?.id else {
            XCTFail("New Jam should create a session.")
            return
        }

        XCTAssertFalse(coordinator.continueToReadiness(sessionID: sessionID))
        XCTAssertEqual(coordinator.path, [.soundKit(sessionID: sessionID)])

        XCTAssertTrue(coordinator.sessionStore.selectKit(.afroGroove, for: sessionID))
        XCTAssertTrue(coordinator.continueToReadiness(sessionID: sessionID))
        XCTAssertEqual(
            coordinator.path,
            [.soundKit(sessionID: sessionID), .readiness(sessionID: sessionID)]
        )
        XCTAssertEqual(coordinator.sessionStore.currentSession?.id, sessionID)
        XCTAssertEqual(coordinator.sessionStore.currentSession?.selectedKit, .afroGroove)
    }

    func testRepeatedContinueDoesNotDuplicateReadinessRouteAndBackKeepsSelection() {
        let coordinator = AppCoordinator()
        coordinator.beginNewJam()
        guard let sessionID = coordinator.sessionStore.currentSession?.id else {
            XCTFail("New Jam should create a session.")
            return
        }
        XCTAssertTrue(coordinator.sessionStore.selectKit(.afroGroove, for: sessionID))

        XCTAssertTrue(coordinator.continueToReadiness(sessionID: sessionID))
        XCTAssertFalse(coordinator.continueToReadiness(sessionID: sessionID))
        XCTAssertEqual(coordinator.path.count, 2)

        coordinator.path.removeLast()
        XCTAssertEqual(coordinator.path, [.soundKit(sessionID: sessionID)])
        XCTAssertEqual(coordinator.sessionStore.currentSession?.selectedKit, .afroGroove)
    }

    func testObsoleteSoundKitRouteCannotChangeOrContinueANewerSession() {
        let coordinator = AppCoordinator()
        coordinator.beginNewJam()
        guard let oldSessionID = coordinator.sessionStore.currentSession?.id else {
            XCTFail("New Jam should create a session.")
            return
        }

        coordinator.path.removeLast()
        coordinator.beginNewJam()
        guard let newSessionID = coordinator.sessionStore.currentSession?.id else {
            XCTFail("A second New Jam should create a session.")
            return
        }

        XCTAssertNotEqual(oldSessionID, newSessionID)
        XCTAssertFalse(coordinator.sessionStore.selectKit(.afroGroove, for: oldSessionID))
        XCTAssertFalse(coordinator.continueToReadiness(sessionID: oldSessionID))
        XCTAssertEqual(coordinator.path, [.soundKit(sessionID: newSessionID)])
        XCTAssertNil(coordinator.sessionStore.currentSession?.selectedKit)
    }

    func testProductionReadinessCannotContinueWithoutRealIntegration() {
        let coordinator = AppCoordinator()
        coordinator.beginNewJam()
        guard let sessionID = coordinator.sessionStore.currentSession?.id else {
            XCTFail("New Jam should create a session.")
            return
        }

        XCTAssertTrue(coordinator.sessionStore.selectKit(.afroGroove, for: sessionID))
        XCTAssertTrue(coordinator.continueToReadiness(sessionID: sessionID))
        XCTAssertEqual(coordinator.readinessStore.state, .integrationPending)

        XCTAssertFalse(coordinator.continueToLiveJam(sessionID: sessionID))
        XCTAssertEqual(
            coordinator.path,
            [.soundKit(sessionID: sessionID), .readiness(sessionID: sessionID)]
        )
    }

    func testEnableSensingKeepsCameraDeniedAsAnHonestFallbackState() async {
        let camera = CoordinatorCameraPermission(state: .denied)
        let coordinator = AppCoordinator(
            cameraPermissionService: camera,
            sensingAuthenticationProvider: { .apiKey("unused-because-camera-is-denied") }
        )
        coordinator.beginNewJam()
        let sessionID = coordinator.sessionStore.currentSession!.id
        _ = coordinator.sessionStore.selectKit(.afroGroove, for: sessionID)
        _ = coordinator.continueToReadiness(sessionID: sessionID)

        let started = await coordinator.enableSensing(sessionID: sessionID)

        XCTAssertFalse(started)
        XCTAssertEqual(coordinator.readinessStore.state.cameraAccess, .denied)
        XCTAssertEqual(coordinator.readinessStore.state.sensing, .notConnected)
        XCTAssertFalse(coordinator.sensingService.isCaptureActive)
        XCTAssertFalse(coordinator.continueToLiveJam(sessionID: sessionID))
    }

    func testEnableSensingWithoutCredentialFailsBeforeCameraPermission() async {
        let camera = CoordinatorCameraPermission(state: .authorized)
        let coordinator = AppCoordinator(
            cameraPermissionService: camera,
            sensingAuthenticationProvider: { .missingCredential }
        )
        coordinator.beginNewJam()
        let sessionID = coordinator.sessionStore.currentSession!.id
        _ = coordinator.sessionStore.selectKit(.afroGroove, for: sessionID)
        _ = coordinator.continueToReadiness(sessionID: sessionID)

        let started = await coordinator.enableSensing(sessionID: sessionID)

        XCTAssertFalse(started)
        XCTAssertEqual(coordinator.readinessStore.state.cameraAccess, .notStarted)
        XCTAssertEqual(camera.requestCount, 0)
        XCTAssertEqual(
            coordinator.readinessStore.state.sensing,
            .failed(.missingCredential)
        )
        XCTAssertFalse(coordinator.sensingService.isCaptureActive)
        XCTAssertFalse(coordinator.continueToLiveJam(sessionID: sessionID))
    }

    func testInvalidOAuthConfigurationFailsBeforeRequestingCameraPermission() async {
        let camera = CoordinatorCameraPermission(state: .notDetermined)
        let coordinator = AppCoordinator(
            cameraPermissionService: camera,
            sensingAuthenticationProvider: { .configurationFailed }
        )
        coordinator.beginNewJam()
        let sessionID = coordinator.sessionStore.currentSession!.id
        _ = coordinator.sessionStore.selectKit(.afroGroove, for: sessionID)
        _ = coordinator.continueToReadiness(sessionID: sessionID)

        let started = await coordinator.enableSensing(sessionID: sessionID)

        XCTAssertFalse(started)
        XCTAssertEqual(camera.requestCount, 0)
        XCTAssertEqual(coordinator.readinessStore.state.cameraAccess, .notStarted)
        XCTAssertEqual(
            coordinator.readinessStore.state.sensing,
            .failed(.configurationFailed)
        )
        XCTAssertFalse(coordinator.sensingService.isCaptureActive)
    }

    func testCameraAuthorizationRefreshDoesNotAutoStartSensing() {
        let camera = CoordinatorCameraPermission(state: .denied)
        let coordinator = AppCoordinator(
            cameraPermissionService: camera,
            sensingAuthenticationProvider: { .apiKey("credential-not-used-by-refresh") }
        )

        coordinator.refreshCameraAuthorizationState()
        XCTAssertEqual(coordinator.readinessStore.state.cameraAccess, .denied)
        XCTAssertEqual(coordinator.readinessStore.state.sensing, .notConnected)
        XCTAssertFalse(coordinator.sensingService.isCaptureActive)

        camera.setState(.authorized)
        coordinator.refreshCameraAuthorizationState()

        XCTAssertEqual(coordinator.readinessStore.state.cameraAccess, .authorized)
        XCTAssertEqual(coordinator.readinessStore.state.sensing, .notConnected)
        XCTAssertFalse(coordinator.sensingService.isCaptureActive)
        XCTAssertFalse(coordinator.readinessStore.state.canContinue)
    }

    func testLiveJamSensingRestartStillRequiresProductionCredential() async {
        let camera = CoordinatorCameraPermission(state: .authorized)
        let coordinator = AppCoordinator(
            cameraPermissionService: camera,
            sensingAuthenticationProvider: { .missingCredential }
        )
        coordinator.beginNewJam()
        let sessionID = coordinator.sessionStore.currentSession!.id
        _ = coordinator.sessionStore.selectKit(.afroGroove, for: sessionID)
        _ = coordinator.continueToReadiness(sessionID: sessionID)
        coordinator.path.append(
            .liveJam(sessionID: sessionID, mode: .sensing)
        )

        let restarted = await coordinator.restartSensingInLiveJam(
            sessionID: sessionID
        )

        XCTAssertFalse(restarted)
        XCTAssertEqual(coordinator.readinessStore.state.cameraAccess, .notStarted)
        XCTAssertEqual(camera.requestCount, 0)
        XCTAssertEqual(
            coordinator.readinessStore.state.sensing,
            .failed(.missingCredential)
        )
        XCTAssertFalse(coordinator.sensingService.isCaptureActive)
    }

    func testProductionReadinessCanEnterTouchOnlyLiveJamWithoutPretendingSensingIsReady() {
        let coordinator = AppCoordinator()
        coordinator.beginNewJam()
        guard let sessionID = coordinator.sessionStore.currentSession?.id else {
            XCTFail("New Jam should create a session.")
            return
        }

        XCTAssertTrue(coordinator.sessionStore.selectKit(.afroGroove, for: sessionID))
        XCTAssertTrue(coordinator.continueToReadiness(sessionID: sessionID))
        XCTAssertEqual(coordinator.readinessStore.state, .integrationPending)

        XCTAssertTrue(coordinator.continueToTouchOnlyLiveJam(sessionID: sessionID))
        XCTAssertFalse(coordinator.continueToTouchOnlyLiveJam(sessionID: sessionID))
        XCTAssertEqual(
            coordinator.path,
            [
                .soundKit(sessionID: sessionID),
                .readiness(sessionID: sessionID),
                .liveJam(sessionID: sessionID, mode: .touchOnly)
            ]
        )
    }

    func testUITestReadinessFixtureCanContinueOnlyOnceForCurrentSession() {
        let coordinator = AppCoordinator(readinessState: .uiTestReady)
        coordinator.beginNewJam()
        guard let sessionID = coordinator.sessionStore.currentSession?.id else {
            XCTFail("New Jam should create a session.")
            return
        }

        XCTAssertTrue(coordinator.sessionStore.selectKit(.afroGroove, for: sessionID))
        XCTAssertTrue(coordinator.continueToReadiness(sessionID: sessionID))
        XCTAssertTrue(coordinator.continueToLiveJam(sessionID: sessionID))
        XCTAssertFalse(coordinator.continueToLiveJam(sessionID: sessionID))
        XCTAssertEqual(
            coordinator.path,
            [
                .soundKit(sessionID: sessionID),
                .readiness(sessionID: sessionID),
                .liveJam(sessionID: sessionID, mode: .sensing)
            ]
        )
    }

    func testStaleReadinessRouteCannotAdvanceANewerSession() {
        let coordinator = AppCoordinator(readinessState: .uiTestReady)
        coordinator.beginNewJam()
        guard let staleSessionID = coordinator.sessionStore.currentSession?.id else {
            XCTFail("New Jam should create a session.")
            return
        }

        XCTAssertTrue(coordinator.sessionStore.selectKit(.afroGroove, for: staleSessionID))
        XCTAssertTrue(coordinator.continueToReadiness(sessionID: staleSessionID))

        _ = coordinator.sessionStore.beginNewJam()

        XCTAssertFalse(coordinator.continueToLiveJam(sessionID: staleSessionID))
        XCTAssertEqual(
            coordinator.path,
            [
                .soundKit(sessionID: staleSessionID),
                .readiness(sessionID: staleSessionID)
            ]
        )
    }

    func testOpeningSavedLoopDoesNotCreateJamSessionOrAudioEngine() {
        let coordinator = AppCoordinator()
        let loopID = UUID()

        coordinator.openSavedLoop(id: loopID)

        XCTAssertEqual(coordinator.path, [.savedLoop(loopID: loopID)])
        XCTAssertNil(coordinator.sessionStore.currentSession)
        XCTAssertEqual(coordinator.savedLoopReplayController.state, .idle)
        XCTAssertNil(coordinator.savedLoopReplayController.activeLoopID)
        XCTAssertFalse(coordinator.audioEngineOwner.hasCreatedEngine)
    }

    func testExportingSavedLoopDoesNotCreateSharedAudioEngineOrJamSession() async throws {
        let coordinator = AppCoordinator()
        let composition = AfroGrooveComposer().compose(
            CompositionRequest(
                seed: 42,
                bars: 1,
                tempoBPM: 96,
                influence: MusicalInfluence(
                    grooveDensity: .steady,
                    breathingExpression: 0.5
                )
            )
        )
        let createdAt = Date(timeIntervalSince1970: 1_796_000_000)
        let record = SavedLoopRecord(
            id: UUID(),
            title: "Export Fixture",
            selectedKit: .afroGroove,
            composition: composition,
            createdAt: createdAt,
            savedAt: createdAt.addingTimeInterval(2)
        )

        let url = try await coordinator.savedLoopAudioExporter.export(record: record)

        XCTAssertFalse(coordinator.audioEngineOwner.hasCreatedEngine)
        XCTAssertNil(coordinator.sessionStore.currentSession)
        XCTAssertEqual(coordinator.savedLoopReplayController.state, .idle)
        await coordinator.savedLoopAudioExporter.removeExport(at: url)
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
    }


    func testFinishCapturesExactCompositionStopsAudioClearsSessionAndReplacesRoute() async throws {
        let (coordinator, playback, sessionID) = await makeActiveTouchOnlyCoordinator()
        let expectedComposition = try XCTUnwrap(coordinator.liveJamAudioController.activeComposition)
        let sessionCreatedAt = try XCTUnwrap(coordinator.sessionStore.currentSession?.createdAt)
        let stopCountBeforeFinish = playback.stopCount

        XCTAssertTrue(coordinator.finishLiveJam(sessionID: sessionID, mode: .touchOnly))

        guard case .jamResult(let resultID) = coordinator.path.last else {
            return XCTFail("Finish should replace the live flow with a result route.")
        }
        XCTAssertEqual(coordinator.path, [.jamResult(resultID: resultID)])

        let result = try XCTUnwrap(coordinator.jamResultStore.result(id: resultID))
        XCTAssertEqual(result.sessionID, sessionID)
        XCTAssertEqual(result.selectedKit, .afroGroove)
        XCTAssertEqual(result.mode, .touchOnly)
        XCTAssertEqual(result.sessionCreatedAt, sessionCreatedAt)
        XCTAssertGreaterThanOrEqual(result.finishedAt, sessionCreatedAt)
        XCTAssertEqual(result.composition, expectedComposition)
        XCTAssertEqual(result.durationSeconds, 20, accuracy: 0.001)
        XCTAssertEqual(result.composition.bars, 8)
        XCTAssertEqual(result.composition.tempoBPM, 96)
        XCTAssertEqual(result.composition.meterNumerator, 4)
        XCTAssertEqual(result.composition.meterDenominator, 4)
        XCTAssertFalse(result.steps(for: .percussion, bar: 0).isEmpty)
        XCTAssertFalse(result.steps(for: .bass, bar: 0).isEmpty)
        XCTAssertFalse(result.steps(for: .keys, bar: 0).isEmpty)

        XCTAssertNil(coordinator.sessionStore.currentSession)
        XCTAssertEqual(coordinator.liveJamAudioController.state, .idle)
        XCTAssertNil(coordinator.liveJamAudioController.activeComposition)
        XCTAssertNil(coordinator.liveJamAudioController.activeSessionID)
        XCTAssertEqual(playback.stopCount, stopCountBeforeFinish + 1)
    }

    func testDuplicateFinishIsRejectedAndDoesNotCreateAnotherResult() async throws {
        let (coordinator, _, sessionID) = await makeActiveTouchOnlyCoordinator()

        XCTAssertTrue(coordinator.finishLiveJam(sessionID: sessionID, mode: .touchOnly))
        let firstRoute = try XCTUnwrap(coordinator.path.last)

        XCTAssertFalse(coordinator.finishLiveJam(sessionID: sessionID, mode: .touchOnly))
        XCTAssertEqual(coordinator.path, [firstRoute])
    }

    func testFinishRejectsStaleSessionWrongModeAndWrongTopRoute() async {
        let (coordinator, _, sessionID) = await makeActiveTouchOnlyCoordinator()

        XCTAssertFalse(coordinator.finishLiveJam(sessionID: UUID(), mode: .touchOnly))
        XCTAssertFalse(coordinator.finishLiveJam(sessionID: sessionID, mode: .sensing))

        coordinator.path.removeLast()
        XCTAssertFalse(coordinator.finishLiveJam(sessionID: sessionID, mode: .touchOnly))
        XCTAssertEqual(coordinator.sessionStore.currentSession?.id, sessionID)
        XCTAssertEqual(coordinator.liveJamAudioController.state, .playing)
    }

    func testFinishRejectsLiveRouteWithoutAnActiveComposition() {
        let coordinator = AppCoordinator()
        coordinator.beginNewJam()
        guard let sessionID = coordinator.sessionStore.currentSession?.id else {
            return XCTFail("New Jam should create a session.")
        }

        XCTAssertTrue(coordinator.sessionStore.selectKit(.afroGroove, for: sessionID))
        XCTAssertTrue(coordinator.continueToReadiness(sessionID: sessionID))
        XCTAssertTrue(coordinator.continueToTouchOnlyLiveJam(sessionID: sessionID))

        XCTAssertFalse(coordinator.finishLiveJam(sessionID: sessionID, mode: .touchOnly))
        XCTAssertEqual(
            coordinator.path.last,
            .liveJam(sessionID: sessionID, mode: .touchOnly)
        )
        XCTAssertNotNil(coordinator.sessionStore.currentSession)
    }

    func testDoneClearsTransientResultAndReturnsHome() async throws {
        let (coordinator, _, sessionID) = await makeActiveTouchOnlyCoordinator()
        XCTAssertTrue(coordinator.finishLiveJam(sessionID: sessionID, mode: .touchOnly))

        guard case .jamResult(let resultID) = coordinator.path.last else {
            return XCTFail("Expected transient result route.")
        }
        XCTAssertNotNil(coordinator.jamResultStore.result(id: resultID))

        coordinator.doneWithJamResult(resultID: resultID)

        XCTAssertTrue(coordinator.path.isEmpty)
        XCTAssertNil(coordinator.jamResultStore.result(id: resultID))
        XCTAssertNil(coordinator.sessionStore.currentSession)
        XCTAssertEqual(coordinator.liveJamAudioController.state, .idle)
    }

    func testDoneFromUnknownTransientResultStillReturnsHomeWithoutFabricatingData() {
        let coordinator = AppCoordinator()
        let resultID = UUID()
        coordinator.path = [.jamResult(resultID: resultID)]

        XCTAssertNil(coordinator.jamResultStore.result(id: resultID))
        coordinator.doneWithJamResult(resultID: resultID)

        XCTAssertTrue(coordinator.path.isEmpty)
    }

    func testSavingResultPersistsExactCompositionMarksSavedAndRefreshesHome() async throws {
        let repository = CoordinatorLoopLibraryRepository()
        let (coordinator, _, sessionID) = await makeActiveTouchOnlyCoordinator(
            repository: repository
        )
        XCTAssertTrue(coordinator.finishLiveJam(sessionID: sessionID, mode: .touchOnly))

        guard case .jamResult(let resultID) = coordinator.path.last else {
            return XCTFail("Expected result route.")
        }
        let snapshot = try XCTUnwrap(coordinator.jamResultStore.result(id: resultID))

        let didSave = await coordinator.saveJamResult(resultID: resultID)
        XCTAssertTrue(didSave)

        let saved = try XCTUnwrap(repository.savedRecords.first)
        XCTAssertEqual(repository.saveCount, 1)
        XCTAssertEqual(saved.id, resultID)
        XCTAssertEqual(saved.title, SavedLoopRecord.generatedTitle(for: resultID))
        XCTAssertEqual(saved.selectedKit, snapshot.selectedKit)
        XCTAssertEqual(saved.composition, snapshot.composition)
        XCTAssertEqual(saved.createdAt, snapshot.sessionCreatedAt)
        XCTAssertGreaterThanOrEqual(saved.savedAt, snapshot.finishedAt)
        XCTAssertEqual(
            coordinator.jamResultStore.saveState(id: resultID),
            .saved(loopID: resultID)
        )
        XCTAssertEqual(coordinator.homeViewModel.loops.map(\.id), [resultID])
    }

    func testSaveFailureKeepsResultAndRetryPersistsOnceSuccessfully() async throws {
        let repository = CoordinatorLoopLibraryRepository(failFirstSave: true)
        let (coordinator, _, sessionID) = await makeActiveTouchOnlyCoordinator(
            repository: repository
        )
        XCTAssertTrue(coordinator.finishLiveJam(sessionID: sessionID, mode: .touchOnly))

        guard case .jamResult(let resultID) = coordinator.path.last else {
            return XCTFail("Expected result route.")
        }

        let firstSaveSucceeded = await coordinator.saveJamResult(resultID: resultID)
        XCTAssertFalse(firstSaveSucceeded)
        XCTAssertEqual(
            coordinator.jamResultStore.saveState(id: resultID),
            .failed
        )
        XCTAssertEqual(coordinator.path, [.jamResult(resultID: resultID)])
        XCTAssertNotNil(coordinator.jamResultStore.result(id: resultID))
        XCTAssertTrue(coordinator.homeViewModel.loops.isEmpty)

        let retrySaveSucceeded = await coordinator.saveJamResult(resultID: resultID)
        XCTAssertTrue(retrySaveSucceeded)
        XCTAssertEqual(repository.saveCount, 2)
        XCTAssertEqual(repository.savedRecords.count, 1)
        XCTAssertEqual(
            coordinator.jamResultStore.saveState(id: resultID),
            .saved(loopID: resultID)
        )
        XCTAssertEqual(coordinator.homeViewModel.loops.map(\.id), [resultID])
    }

    func testDeleteSavedLoopRemovesExactRecordRefreshesHomeAndReturnsHome() async throws {
        let repository = CoordinatorLoopLibraryRepository()
        let record = makeCoordinatorSavedRecord(title: "Keep me until confirmed")
        try await repository.save(record)
        let coordinator = AppCoordinator(repository: repository)
        await coordinator.homeViewModel.loadIfNeeded()
        coordinator.openSavedLoop(id: record.id)

        let deleted = await coordinator.deleteSavedLoop(loopID: record.id)

        XCTAssertTrue(deleted)
        XCTAssertTrue(coordinator.path.isEmpty)
        XCTAssertTrue(repository.savedRecords.isEmpty)
        XCTAssertEqual(repository.deleteCount, 1)
        XCTAssertTrue(coordinator.homeViewModel.loops.isEmpty)
    }

    func testDeleteSavedLoopFailureKeepsRouteAndRecord() async throws {
        let repository = CoordinatorLoopLibraryRepository(failFirstDelete: true)
        let record = makeCoordinatorSavedRecord(title: "Still here")
        try await repository.save(record)
        let coordinator = AppCoordinator(repository: repository)
        await coordinator.homeViewModel.loadIfNeeded()
        coordinator.openSavedLoop(id: record.id)

        let deleted = await coordinator.deleteSavedLoop(loopID: record.id)

        XCTAssertFalse(deleted)
        XCTAssertEqual(coordinator.path, [.savedLoop(loopID: record.id)])
        XCTAssertEqual(repository.savedRecords, [record])
        XCTAssertEqual(coordinator.homeViewModel.loops, [record.summary])
    }

    func testDeleteAllSavedLoopsWorksOnlyFromSettingsAndRefreshesLibrary() async throws {
        let repository = CoordinatorLoopLibraryRepository()
        let first = makeCoordinatorSavedRecord(title: "First")
        let second = makeCoordinatorSavedRecord(title: "Second")
        try await repository.save(first)
        try await repository.save(second)
        let coordinator = AppCoordinator(repository: repository)
        await coordinator.homeViewModel.loadIfNeeded()

        coordinator.openSavedLoop(id: first.id)
        let rejectedOffHome = await coordinator.deleteAllSavedLoops()
        XCTAssertFalse(rejectedOffHome)
        XCTAssertEqual(repository.savedRecords.count, 2)

        coordinator.path.removeAll()
        let rejectedHome = await coordinator.deleteAllSavedLoops()
        XCTAssertFalse(rejectedHome)
        coordinator.openSettings()
        let deleted = await coordinator.deleteAllSavedLoops()

        XCTAssertTrue(deleted)
        XCTAssertEqual(repository.deleteAllCount, 1)
        XCTAssertTrue(repository.savedRecords.isEmpty)
        XCTAssertTrue(coordinator.homeViewModel.loops.isEmpty)
    }

    func testRemixSaveCreatesNewRecordPreservesOriginalAndNavigatesToRemix() async throws {
        let repository = CoordinatorLoopLibraryRepository()
        let source = makeCoordinatorSavedRecord(title: "First Loop")
        try await repository.save(source)
        let coordinator = AppCoordinator(repository: repository)
        await coordinator.homeViewModel.loadIfNeeded()
        coordinator.openSavedLoop(id: source.id)

        XCTAssertTrue(coordinator.openRemix(sourceLoopID: source.id))
        guard case .remix(let sourceLoopID, let remixID) = coordinator.path.last else {
            return XCTFail("Expected Remix route.")
        }
        XCTAssertEqual(sourceLoopID, source.id)
        XCTAssertNotEqual(remixID, source.id)

        let saved = await coordinator.saveRemix(
            source: source,
            remixID: remixID,
            feel: .fuller
        )

        XCTAssertTrue(saved)
        XCTAssertEqual(repository.savedRecords.count, 2)
        XCTAssertEqual(
            repository.savedRecords.first { $0.id == source.id },
            source
        )

        let remix = try XCTUnwrap(
            repository.savedRecords.first { $0.id == remixID }
        )
        XCTAssertEqual(remix.title, "First Loop Remix")
        XCTAssertEqual(remix.selectedKit, source.selectedKit)
        XCTAssertEqual(
            remix.composition,
            CompositionRemixer().remix(source.composition, feel: .fuller)
        )
        XCTAssertEqual(
            coordinator.path,
            [
                .savedLoop(loopID: source.id),
                .savedLoop(loopID: remixID)
            ]
        )
        XCTAssertEqual(
            Set(coordinator.homeViewModel.loops.map(\.id)),
            Set([source.id, remixID])
        )
    }

    func testRemixSaveFailureKeepsDraftRouteAndOriginalOnly() async throws {
        let repository = CoordinatorLoopLibraryRepository()
        let source = makeCoordinatorSavedRecord(title: "First Loop")
        try await repository.save(source)
        repository.failNextSave()
        let coordinator = AppCoordinator(repository: repository)
        await coordinator.homeViewModel.loadIfNeeded()
        coordinator.openSavedLoop(id: source.id)
        XCTAssertTrue(coordinator.openRemix(sourceLoopID: source.id))

        guard case .remix(_, let remixID) = coordinator.path.last else {
            return XCTFail("Expected Remix route.")
        }

        let saved = await coordinator.saveRemix(
            source: source,
            remixID: remixID,
            feel: .lighter
        )

        XCTAssertFalse(saved)
        XCTAssertEqual(
            coordinator.path.last,
            .remix(sourceLoopID: source.id, remixID: remixID)
        )
        XCTAssertEqual(repository.savedRecords, [source])
        XCTAssertEqual(coordinator.homeViewModel.loops, [source.summary])
    }

    func testRemixRejectsUnchangedOriginalAndWrongRoute() async throws {
        let repository = CoordinatorLoopLibraryRepository()
        let source = makeCoordinatorSavedRecord(title: "First Loop")
        try await repository.save(source)
        let coordinator = AppCoordinator(repository: repository)

        XCTAssertFalse(coordinator.openRemix(sourceLoopID: source.id))
        coordinator.openSavedLoop(id: source.id)
        XCTAssertTrue(coordinator.openRemix(sourceLoopID: source.id))

        guard case .remix(_, let remixID) = coordinator.path.last else {
            return XCTFail("Expected Remix route.")
        }

        let saved = await coordinator.saveRemix(
            source: source,
            remixID: remixID,
            feel: .original
        )

        XCTAssertFalse(saved)
        XCTAssertEqual(repository.savedRecords, [source])
        XCTAssertEqual(
            coordinator.path.last,
            .remix(sourceLoopID: source.id, remixID: remixID)
        )
    }

    func testSaveCannotRunTwiceAfterSuccessAndDoneIsBlockedWhileSaving() async throws {
        let repository = CoordinatorLoopLibraryRepository()
        let (coordinator, _, sessionID) = await makeActiveTouchOnlyCoordinator(
            repository: repository
        )
        XCTAssertTrue(coordinator.finishLiveJam(sessionID: sessionID, mode: .touchOnly))

        guard case .jamResult(let resultID) = coordinator.path.last else {
            return XCTFail("Expected result route.")
        }

        XCTAssertTrue(coordinator.jamResultStore.beginSaving(id: resultID))
        coordinator.doneWithJamResult(resultID: resultID)
        XCTAssertEqual(coordinator.path, [.jamResult(resultID: resultID)])
        XCTAssertNotNil(coordinator.jamResultStore.result(id: resultID))

        _ = coordinator.jamResultStore.markSaveFailed(resultID: resultID)
        let saveSucceeded = await coordinator.saveJamResult(resultID: resultID)
        let duplicateSaveSucceeded = await coordinator.saveJamResult(resultID: resultID)
        XCTAssertTrue(saveSucceeded)
        XCTAssertFalse(duplicateSaveSucceeded)
        XCTAssertEqual(repository.saveCount, 1)
        XCTAssertEqual(repository.savedRecords.count, 1)
    }

    private func makeCoordinatorSavedRecord(
        title: String
    ) -> SavedLoopRecord {
        let composition = AfroGrooveComposer().compose(
            CompositionRequest(
                seed: 42,
                bars: 8,
                tempoBPM: 96,
                influence: MusicalInfluence(
                    grooveDensity: .steady,
                    breathingExpression: 0.5
                )
            )
        )
        let createdAt = Date(timeIntervalSince1970: 1_796_000_000)

        return SavedLoopRecord(
            id: UUID(),
            title: title,
            selectedKit: .afroGroove,
            composition: composition,
            createdAt: createdAt,
            savedAt: createdAt.addingTimeInterval(2)
        )
    }

    private func makeActiveTouchOnlyCoordinator(
        repository: (any LoopLibraryRepository)? = nil
    ) async -> (
        coordinator: AppCoordinator,
        playback: CoordinatorFinishPlayback,
        sessionID: UUID
    ) {
        let playback = CoordinatorFinishPlayback()
        let audioController = LiveJamAudioController(playback: playback)
        let coordinator = AppCoordinator(
            repository: repository,
            liveJamAudioController: audioController
        )

        coordinator.beginNewJam()
        let sessionID = coordinator.sessionStore.currentSession!.id
        _ = coordinator.sessionStore.selectKit(.afroGroove, for: sessionID)
        _ = coordinator.continueToReadiness(sessionID: sessionID)
        _ = coordinator.continueToTouchOnlyLiveJam(sessionID: sessionID)
        await audioController.start(sessionID: sessionID, selectedKit: .afroGroove)

        return (coordinator, playback, sessionID)
    }

    func testReturningHomeKeepsTheSameHomePresentationModel() {
        let coordinator = AppCoordinator()
        let originalModel = coordinator.homeViewModel

        coordinator.openSettings()
        coordinator.path.removeLast()

        XCTAssertTrue(coordinator.homeViewModel === originalModel)
        XCTAssertTrue(coordinator.path.isEmpty)
    }


}

@MainActor
private final class CoordinatorCameraPermission: CameraPermissionProviding {
    private var state: CameraAuthorizationState
    private(set) var requestCount = 0

    init(state: CameraAuthorizationState) {
        self.state = state
    }

    func authorizationState() -> CameraAuthorizationState {
        state
    }

    func requestAuthorization() async -> CameraAuthorizationState {
        requestCount += 1
        return state
    }

    func setState(_ state: CameraAuthorizationState) {
        self.state = state
    }
}

@MainActor
private final class CoordinatorLoopLibraryRepository: LoopLibraryRepository {
    enum MutationError: Error {
        case failed
    }

    private(set) var savedRecords: [SavedLoopRecord] = []
    private(set) var saveCount = 0
    private(set) var deleteCount = 0
    private(set) var deleteAllCount = 0
    private var shouldFailNextSave: Bool
    private var shouldFailNextDelete: Bool

    init(
        failFirstSave: Bool = false,
        failFirstDelete: Bool = false
    ) {
        shouldFailNextSave = failFirstSave
        shouldFailNextDelete = failFirstDelete
    }

    func loadRecentLoops() async throws -> [LoopSummary] {
        savedRecords
            .map(\.summary)
            .sorted { $0.createdAt > $1.createdAt }
    }

    func loadLoop(id: UUID) async throws -> LoopSummary? {
        let loops = try await loadRecentLoops()
        return loops.first { $0.id == id }
    }

    func loadSavedLoop(id: UUID) async throws -> SavedLoopRecord? {
        savedRecords.first { $0.id == id }
    }

    func save(_ loop: SavedLoopRecord) async throws {
        saveCount += 1
        if shouldFailNextSave {
            shouldFailNextSave = false
            throw MutationError.failed
        }

        if let index = savedRecords.firstIndex(where: { $0.id == loop.id }) {
            savedRecords[index] = loop
        } else {
            savedRecords.append(loop)
        }
    }

    func failNextSave() {
        shouldFailNextSave = true
    }

    func deleteLoop(id: UUID) async throws {
        deleteCount += 1
        if shouldFailNextDelete {
            shouldFailNextDelete = false
            throw MutationError.failed
        }
        savedRecords.removeAll { $0.id == id }
    }

    func deleteAllLoops() async throws {
        deleteAllCount += 1
        if shouldFailNextDelete {
            shouldFailNextDelete = false
            throw MutationError.failed
        }
        savedRecords.removeAll()
    }
}

@MainActor
private final class CoordinatorFinishPlayback: LoopFullAudioPlayback {
    var onPlaybackInterrupted: (@MainActor () -> Void)?
    var stopCount = 0

    func prepare(_ composition: Composition) async throws {}
    func play() async throws {}
    func pause() {}
    func resume() async throws {}

    func stop() {
        stopCount += 1
    }

    func currentTransportPosition() -> LoopTransportPosition? {
        nil
    }

    func setTrackGain(_ gain: Float, for track: InstrumentTrack) {}
    func shutdown() {}
}
