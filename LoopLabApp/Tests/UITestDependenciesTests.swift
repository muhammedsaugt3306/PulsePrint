import XCTest
@testable import LoopLab

@MainActor
final class UITestDependenciesTests: XCTestCase {
    func testPopulatedModeReturnsTheStableFixtureLoopFromEnvironment() async throws {
        let repository = UITestDependencies.makeLoopLibraryRepository(
            arguments: [],
            environment: ["LOOPLAB_UI_TEST_MODE": "populated"]
        )

        let loops = try await repository.loadRecentLoops()

        XCTAssertEqual(loops.count, 1)
        XCTAssertEqual(loops.first?.id, UITestDependencies.populatedLoopID)
        XCTAssertEqual(loops.first?.title, "First Loop")
    }

    func testPopulatedModeReturnsTheStableFixtureLoopFromLaunchArguments() async throws {
        let repository = UITestDependencies.makeLoopLibraryRepository(
            arguments: ["LoopLab", "-LOOPLAB_UI_TEST_MODE", "populated"],
            environment: [:]
        )

        let loops = try await repository.loadRecentLoops()

        XCTAssertEqual(loops.count, 1)
        XCTAssertEqual(loops.first?.id, UITestDependencies.populatedLoopID)
    }

    func testRetryModeFailsOnceThenReturnsTheStableFixtureLoop() async throws {
        let repository = UITestDependencies.makeLoopLibraryRepository(
            arguments: [],
            environment: ["LOOPLAB_UI_TEST_MODE": "retry"]
        )

        do {
            _ = try await repository.loadRecentLoops()
            XCTFail("The first retry-mode load should fail.")
        } catch {
            // Expected: the UI must expose a recoverable initial read failure.
        }

        let loops = try await repository.loadRecentLoops()
        XCTAssertEqual(loops.count, 1)
        XCTAssertEqual(loops.first?.id, UITestDependencies.populatedLoopID)
    }

    func testSavedLoopDetailRetryModeFailsOnceThenReturnsTheRequestedLoop() async throws {
        let repository = UITestDependencies.makeLoopLibraryRepository(
            arguments: [],
            environment: ["LOOPLAB_UI_TEST_MODE": "saved-loop-retry"]
        )

        do {
            _ = try await repository.loadLoop(id: UITestDependencies.populatedLoopID)
            XCTFail("The first detail lookup should fail.")
        } catch {
            // Expected: Your Loop must expose a retry action for a recoverable read failure.
        }

        let loop = try await repository.loadLoop(id: UITestDependencies.populatedLoopID)
        XCTAssertEqual(loop?.id, UITestDependencies.populatedLoopID)
        XCTAssertEqual(loop?.title, "First Loop")
    }

    func testReadinessReadyModeInjectsOnlyTheExplicitReadyFixture() {
        let state = UITestDependencies.makeReadinessState(
            arguments: [],
            environment: ["LOOPLAB_UI_TEST_MODE": "readiness-ready"]
        )

        XCTAssertEqual(state, .uiTestReady)
        XCTAssertTrue(state.canContinue)
        XCTAssertTrue(state.usesUITestFixture)
    }

    func testNormalModeKeepsReadinessIntegrationPending() {
        let state = UITestDependencies.makeReadinessState(
            arguments: [],
            environment: [:]
        )

        XCTAssertEqual(state, .integrationPending)
        XCTAssertFalse(state.canContinue)
        XCTAssertFalse(state.usesUITestFixture)
    }
}
