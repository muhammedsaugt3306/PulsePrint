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
