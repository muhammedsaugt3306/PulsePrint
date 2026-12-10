import XCTest
@testable import LoopLab

@MainActor
final class SavedLoopViewModelTests: XCTestCase {
    func testLoadsOnlyTheRequestedLoopID() async {
        let loop = makeLoop(title: "First Loop")
        let repository = StubSavedLoopRepository(results: [.success(loop)])
        let model = SavedLoopViewModel(loopID: loop.id, repository: repository)

        await model.loadIfNeeded()

        XCTAssertEqual(repository.requestedIDs, [loop.id])
        XCTAssertEqual(model.loop, loop)
        XCTAssertFalse(model.isLoading)
        XCTAssertFalse(model.isUnavailable)
        XCTAssertNil(model.errorMessage)
    }

    func testMissingLoopShowsUnavailableStateWithoutFabricatingMetadata() async {
        let requestedID = UUID()
        let repository = StubSavedLoopRepository(results: [.success(nil)])
        let model = SavedLoopViewModel(loopID: requestedID, repository: repository)

        await model.loadIfNeeded()

        XCTAssertNil(model.loop)
        XCTAssertTrue(model.isUnavailable)
        XCTAssertFalse(model.isLoading)
        XCTAssertNil(model.errorMessage)
    }

    func testDetailLoadFailureCanBeRetried() async {
        let loop = makeLoop(title: "Recovered Loop")
        let repository = StubSavedLoopRepository(results: [
            .failure(.unavailable),
            .success(loop)
        ])
        let model = SavedLoopViewModel(loopID: loop.id, repository: repository)

        await model.loadIfNeeded()

        XCTAssertNil(model.loop)
        XCTAssertFalse(model.isLoading)
        XCTAssertNotNil(model.errorMessage)

        await model.retry()

        XCTAssertEqual(model.loop, loop)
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

        let newerLoop = makeLoop(title: "Newer result", id: loopID)
        repository.resolve(1, with: .success(newerLoop))
        await retry.value

        let olderLoop = makeLoop(title: "Older result", id: loopID)
        repository.resolve(0, with: .success(olderLoop))
        await firstLoad.value

        XCTAssertEqual(model.loop, newerLoop)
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

        let currentLoop = makeLoop(title: "Current result", id: loopID)
        repository.resolve(1, with: .success(currentLoop))
        await retry.value

        let staleLoop = makeLoop(title: "Stale result", id: loopID)
        repository.resolve(0, with: .success(staleLoop))
        await load.value

        XCTAssertEqual(model.loop, currentLoop)
        XCTAssertFalse(model.isLoading)
        XCTAssertNil(model.errorMessage)
    }

    private func makeLoop(title: String, id: UUID = UUID()) -> LoopSummary {
        LoopSummary(
            id: id,
            title: title,
            kitName: "Afro Groove",
            duration: 20,
            createdAt: Date(timeIntervalSince1970: 1_796_000_000)
        )
    }
}

@MainActor
private final class StubSavedLoopRepository: LoopLibraryRepository {
    enum Failure: Error {
        case unavailable
    }

    private let results: [Result<LoopSummary?, Failure>]
    private(set) var requestedIDs: [UUID] = []

    init(results: [Result<LoopSummary?, Failure>]) {
        precondition(!results.isEmpty)
        self.results = results
    }

    func loadRecentLoops() async throws -> [LoopSummary] {
        []
    }

    func loadLoop(id: UUID) async throws -> LoopSummary? {
        requestedIDs.append(id)
        let index = min(requestedIDs.count - 1, results.count - 1)
        return try results[index].get()
    }
}

@MainActor
private final class DeferredSavedLoopRepository: LoopLibraryRepository {
    private var continuations: [CheckedContinuation<LoopSummary?, any Error>] = []

    func loadRecentLoops() async throws -> [LoopSummary] {
        []
    }

    func loadLoop(id: UUID) async throws -> LoopSummary? {
        try await withCheckedThrowingContinuation { continuation in
            continuations.append(continuation)
        }
    }

    func resolve(_ index: Int, with result: Result<LoopSummary?, any Error>) {
        continuations[index].resume(with: result)
    }

    func waitForPendingCount(_ count: Int) async {
        for _ in 0..<100 {
            if continuations.count >= count { return }
            await Task.yield()
        }
    }
}
