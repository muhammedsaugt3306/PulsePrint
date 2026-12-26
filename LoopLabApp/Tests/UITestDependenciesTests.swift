import XCTest
import LoopLabCore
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

        let record = try await repository.loadSavedLoop(
            id: UITestDependencies.populatedLoopID
        )
        XCTAssertEqual(record?.id, UITestDependencies.populatedLoopID)
        XCTAssertEqual(record?.composition.bars, 8)
        XCTAssertEqual(record?.composition.tempoBPM, 96)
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

    func testSavedLoopDetailRetryModeFailsOnceThenReturnsTheRequestedRecord() async throws {
        let repository = UITestDependencies.makeLoopLibraryRepository(
            arguments: [],
            environment: ["LOOPLAB_UI_TEST_MODE": "saved-loop-retry"]
        )

        do {
            _ = try await repository.loadSavedLoop(
                id: UITestDependencies.populatedLoopID
            )
            XCTFail("The first detail lookup should fail.")
        } catch {
            // Expected: Your Loop must expose a retry action for a recoverable read failure.
        }

        let record = try await repository.loadSavedLoop(
            id: UITestDependencies.populatedLoopID
        )
        XCTAssertEqual(record?.id, UITestDependencies.populatedLoopID)
        XCTAssertEqual(record?.title, "First Loop")
        XCTAssertEqual(record?.composition.bars, 8)
        XCTAssertEqual(record?.composition.tempoBPM, 96)
    }

    func testUITestingRequiresAnExplicitFixtureSignal() {
        XCTAssertFalse(
            UITestDependencies.isUITesting(
                arguments: ["LoopLab"],
                environment: [:]
            )
        )
        XCTAssertTrue(
            UITestDependencies.isUITesting(
                arguments: ["LoopLab", "-LOOPLAB_UI_TEST_MODE", "empty"],
                environment: [:]
            )
        )
        XCTAssertTrue(
            UITestDependencies.isUITesting(
                arguments: ["LoopLab"],
                environment: ["LOOPLAB_UI_TEST_MODE": "save-success"]
            )
        )
    }

    func testSaveSuccessFixtureStartsEmptyThenReturnsSavedLoop() async throws {
        let repository = UITestDependencies.makeLoopLibraryRepository(
            arguments: [],
            environment: ["LOOPLAB_UI_TEST_MODE": "save-success"]
        )

        let initialLoops = try await repository.loadRecentLoops()
        XCTAssertTrue(initialLoops.isEmpty)

        let record = makeSavedLoopRecord()
        try await repository.save(record)

        let loops = try await repository.loadRecentLoops()
        XCTAssertEqual(loops.map(\.id), [record.id])
        let savedRecord = try await repository.loadSavedLoop(id: record.id)
        XCTAssertEqual(savedRecord, record)
    }

    func testSaveFailOnceFixtureFailsFirstWriteThenSucceeds() async throws {
        let repository = UITestDependencies.makeLoopLibraryRepository(
            arguments: [],
            environment: ["LOOPLAB_UI_TEST_MODE": "save-fail-once"]
        )
        let record = makeSavedLoopRecord()

        do {
            try await repository.save(record)
            XCTFail("The first save should fail.")
        } catch {
            // Expected: Your Loop must remain available and expose Retry.
        }

        try await repository.save(record)
        let savedRecord = try await repository.loadSavedLoop(id: record.id)
        let savedLoops = try await repository.loadRecentLoops()
        XCTAssertEqual(savedRecord, record)
        XCTAssertEqual(savedLoops.map(\.id), [record.id])
    }

    func testRemixSuccessFixturePreservesSourceAndAddsNewRecord() async throws {
        let repository = UITestDependencies.makeLoopLibraryRepository(
            arguments: [],
            environment: ["LOOPLAB_UI_TEST_MODE": "remix-success"]
        )
        let remix = makeSavedLoopRecord()

        let initial = try await repository.loadRecentLoops()
        XCTAssertEqual(initial.map(\.id), [UITestDependencies.populatedLoopID])

        try await repository.save(remix)

        let loops = try await repository.loadRecentLoops()
        XCTAssertEqual(
            Set(loops.map(\.id)),
            Set([UITestDependencies.populatedLoopID, remix.id])
        )
        let sourceRecord = try await repository.loadSavedLoop(
            id: UITestDependencies.populatedLoopID
        )
        let savedRemix = try await repository.loadSavedLoop(id: remix.id)
        XCTAssertNotNil(sourceRecord)
        XCTAssertEqual(savedRemix, remix)
    }

    func testRemixFailOnceFixturePreservesSourceThenAllowsRetry() async throws {
        let repository = UITestDependencies.makeLoopLibraryRepository(
            arguments: [],
            environment: ["LOOPLAB_UI_TEST_MODE": "remix-fail-once"]
        )
        let remix = makeSavedLoopRecord()

        do {
            try await repository.save(remix)
            XCTFail("The first remix save should fail.")
        } catch {
            // Expected: the Remix screen must stay available for retry.
        }

        let afterFailure = try await repository.loadRecentLoops()
        XCTAssertEqual(
            afterFailure.map(\.id),
            [UITestDependencies.populatedLoopID]
        )

        try await repository.save(remix)
        let afterRetry = try await repository.loadRecentLoops()
        XCTAssertEqual(
            Set(afterRetry.map(\.id)),
            Set([UITestDependencies.populatedLoopID, remix.id])
        )
    }

    func testPopulatedFixtureDeleteOneRemovesTheRecord() async throws {
        let repository = UITestDependencies.makeLoopLibraryRepository(
            arguments: [],
            environment: ["LOOPLAB_UI_TEST_MODE": "populated"]
        )

        try await repository.deleteLoop(id: UITestDependencies.populatedLoopID)

        let loops = try await repository.loadRecentLoops()
        let record = try await repository.loadSavedLoop(
            id: UITestDependencies.populatedLoopID
        )
        XCTAssertTrue(loops.isEmpty)
        XCTAssertNil(record)
    }

    func testDeleteFailOnceFixturePreservesRecordThenAllowsRetry() async throws {
        let repository = UITestDependencies.makeLoopLibraryRepository(
            arguments: [],
            environment: ["LOOPLAB_UI_TEST_MODE": "delete-fail-once"]
        )

        do {
            try await repository.deleteLoop(id: UITestDependencies.populatedLoopID)
            XCTFail("The first delete should fail.")
        } catch {
            // Expected: destructive UI must remain on the saved-loop route.
        }

        let preservedRecord = try await repository.loadSavedLoop(
            id: UITestDependencies.populatedLoopID
        )
        XCTAssertNotNil(preservedRecord)

        try await repository.deleteLoop(id: UITestDependencies.populatedLoopID)
        let loopsAfterRetry = try await repository.loadRecentLoops()
        XCTAssertTrue(loopsAfterRetry.isEmpty)
    }

    func testPopulatedFixtureDeleteAllClearsTheLibrary() async throws {
        let repository = UITestDependencies.makeLoopLibraryRepository(
            arguments: [],
            environment: ["LOOPLAB_UI_TEST_MODE": "populated"]
        )

        try await repository.deleteAllLoops()

        let loops = try await repository.loadRecentLoops()
        XCTAssertTrue(loops.isEmpty)
    }

    func testSavedLoopExportFailureFixtureUsesPopulatedRecordAndRetries() async throws {
        let arguments: [String] = []
        let environment = ["LOOPLAB_UI_TEST_MODE": "saved-loop-export-fail-once"]
        let repository = UITestDependencies.makeLoopLibraryRepository(
            arguments: arguments,
            environment: environment
        )
        let loops = try await repository.loadRecentLoops()
        XCTAssertEqual(loops.map(\.id), [UITestDependencies.populatedLoopID])

        let optionalRecord = try await repository.loadSavedLoop(
            id: UITestDependencies.populatedLoopID
        )
        let record = try XCTUnwrap(optionalRecord)
        let optionalExporter = UITestDependencies.makeSavedLoopAudioExporter(
            arguments: arguments,
            environment: environment
        )
        let exporter = try XCTUnwrap(optionalExporter)

        do {
            _ = try await exporter.export(record: record)
            XCTFail("The first export attempt should fail.")
        } catch {
            // Expected: the saved loop remains available and the UI exposes Retry.
        }

        let url = try await exporter.export(record: record)
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path))
        await exporter.removeExport(at: url)
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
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

    private func makeSavedLoopRecord() -> SavedLoopRecord {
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
            title: "Afro Groove Loop",
            selectedKit: .afroGroove,
            composition: composition,
            createdAt: createdAt,
            savedAt: createdAt.addingTimeInterval(2)
        )
    }
}
