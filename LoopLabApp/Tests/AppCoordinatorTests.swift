import XCTest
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

    func testReturningHomeKeepsTheSameHomePresentationModel() {
        let coordinator = AppCoordinator()
        let originalModel = coordinator.homeViewModel

        coordinator.openSettings()
        coordinator.path.removeLast()

        XCTAssertTrue(coordinator.homeViewModel === originalModel)
        XCTAssertTrue(coordinator.path.isEmpty)
    }
}
