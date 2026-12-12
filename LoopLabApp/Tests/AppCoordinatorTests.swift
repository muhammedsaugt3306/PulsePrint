import LoopLabCore
import XCTest
import LoopLabCore
@testable import LoopLab

@MainActor
final class AppCoordinatorTests: XCTestCase {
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

    func testOpeningSavedLoopDoesNotCreateAJamSession() {
        let coordinator = AppCoordinator()
        let loopID = UUID()

        coordinator.openSavedLoop(id: loopID)

        XCTAssertEqual(coordinator.path, [.savedLoop(loopID: loopID)])
        XCTAssertNil(coordinator.sessionStore.currentSession)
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

    private func makeActiveTouchOnlyCoordinator() async -> (
        coordinator: AppCoordinator,
        playback: CoordinatorFinishPlayback,
        sessionID: UUID
    ) {
        let playback = CoordinatorFinishPlayback()
        let audioController = LiveJamAudioController(playback: playback)
        let coordinator = AppCoordinator(liveJamAudioController: audioController)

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
