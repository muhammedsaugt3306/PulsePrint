import XCTest
import LoopLabCore
@testable import LoopLab

@MainActor
final class SavedLoopViewModelTests: XCTestCase {
    func testLoadsOnlyTheRequestedSavedRecordID() async {
        let record = makeRecord(title: "First Loop")
        let repository = StubSavedLoopRepository(results: [.success(record)])
        let model = SavedLoopViewModel(loopID: record.id, repository: repository)

        await model.loadIfNeeded()

        XCTAssertEqual(repository.requestedIDs, [record.id])
        XCTAssertEqual(model.record, record)
        XCTAssertEqual(model.loop, record.summary)
        XCTAssertFalse(model.isLoading)
        XCTAssertFalse(model.isUnavailable)
        XCTAssertNil(model.errorMessage)
    }

    func testMissingLoopShowsUnavailableStateWithoutFabricatingMetadata() async {
        let requestedID = UUID()
        let repository = StubSavedLoopRepository(results: [.success(nil)])
        let model = SavedLoopViewModel(loopID: requestedID, repository: repository)

        await model.loadIfNeeded()

        XCTAssertNil(model.record)
        XCTAssertNil(model.loop)
        XCTAssertTrue(model.isUnavailable)
        XCTAssertFalse(model.isLoading)
        XCTAssertNil(model.errorMessage)
    }

    func testDetailLoadFailureCanBeRetried() async {
        let record = makeRecord(title: "Recovered Loop")
        let repository = StubSavedLoopRepository(results: [
            .failure(.unavailable),
            .success(record)
        ])
        let model = SavedLoopViewModel(loopID: record.id, repository: repository)

        await model.loadIfNeeded()

        XCTAssertNil(model.record)
        XCTAssertFalse(model.isLoading)
        XCTAssertNotNil(model.errorMessage)

        await model.retry()

        XCTAssertEqual(model.record, record)
        XCTAssertFalse(model.isLoading)
        XCTAssertNil(model.errorMessage)
    }

    func testOlderDetailRequestCannotOverwriteANewerRetry() async {
        let loopID = UUID()
        let repository = DeferredSavedLoopRepository()
        let model = SavedLoopViewModel(loopID: loopID, repository: repository)

        let firstLoad = Task { await model.loadIfNeeded() }
        await repository.waitForPendingCount(1)
        let retry = Task { await model.retry() }
        await repository.waitForPendingCount(2)

        let newerRecord = makeRecord(title: "Newer result", id: loopID)
        repository.resolve(1, with: .success(newerRecord))
        await retry.value

        let olderRecord = makeRecord(title: "Older result", id: loopID)
        repository.resolve(0, with: .success(olderRecord))
        await firstLoad.value

        XCTAssertEqual(model.record, newerRecord)
        XCTAssertFalse(model.isLoading)
    }

    func testCancelledDetailRequestCannotPublishLateResult() async {
        let loopID = UUID()
        let repository = DeferredSavedLoopRepository()
        let model = SavedLoopViewModel(loopID: loopID, repository: repository)

        let load = Task { await model.loadIfNeeded() }
        await repository.waitForPendingCount(1)
        model.cancelPendingLoad()

        let retry = Task { await model.loadIfNeeded() }
        await repository.waitForPendingCount(2)

        let currentRecord = makeRecord(title: "Current result", id: loopID)
        repository.resolve(1, with: .success(currentRecord))
        await retry.value

        let staleRecord = makeRecord(title: "Stale result", id: loopID)
        repository.resolve(0, with: .success(staleRecord))
        await load.value

        XCTAssertEqual(model.record, currentRecord)
        XCTAssertFalse(model.isLoading)
        XCTAssertNil(model.errorMessage)
    }

    private func makeRecord(
        title: String,
        id: UUID = UUID()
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
            id: id,
            title: title,
            selectedKit: .afroGroove,
            composition: composition,
            createdAt: createdAt,
            savedAt: createdAt.addingTimeInterval(2)
        )
    }
}

@MainActor
private final class StubSavedLoopRepository: LoopLibraryRepository {
    enum Failure: Error {
        case unavailable
    }

    private let results: [Result<SavedLoopRecord?, Failure>]
    private(set) var requestedIDs: [UUID] = []

    init(results: [Result<SavedLoopRecord?, Failure>]) {
        precondition(!results.isEmpty)
        self.results = results
    }

    func loadRecentLoops() async throws -> [LoopSummary] {
        []
    }

    func loadSavedLoop(id: UUID) async throws -> SavedLoopRecord? {
        requestedIDs.append(id)
        let index = min(requestedIDs.count - 1, results.count - 1)
        return try results[index].get()
    }
}

@MainActor
private final class DeferredSavedLoopRepository: LoopLibraryRepository {
    private var continuations: [
        CheckedContinuation<SavedLoopRecord?, any Error>
    ] = []

    func loadRecentLoops() async throws -> [LoopSummary] {
        []
    }

    func loadSavedLoop(id: UUID) async throws -> SavedLoopRecord? {
        try await withCheckedThrowingContinuation { continuation in
            continuations.append(continuation)
        }
    }

    func resolve(
        _ index: Int,
        with result: Result<SavedLoopRecord?, any Error>
    ) {
        continuations[index].resume(with: result)
    }

    func waitForPendingCount(_ count: Int) async {
        for _ in 0..<100 {
            if continuations.count >= count { return }
            await Task.yield()
        }
    }
}
