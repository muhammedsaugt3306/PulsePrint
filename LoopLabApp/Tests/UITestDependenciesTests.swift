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
}
