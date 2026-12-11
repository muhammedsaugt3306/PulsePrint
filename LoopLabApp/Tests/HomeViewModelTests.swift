import XCTest
@testable import LoopLab

@MainActor
final class HomeViewModelTests: XCTestCase {
    func testInitialLoadShowsAnHonestEmptyLibrary() async {
        let repository = StubLoopLibraryRepository(results: [.success([])])
        let model = HomeViewModel(repository: repository)

        await model.loadIfNeeded()

        XCTAssertTrue(model.loops.isEmpty)
        XCTAssertNil(model.errorMessage)
        XCTAssertFalse(model.isLoading)
    }

    func testInitialLoadSortsLoopsNewestFirst() async {
        let older = makeLoop(title: "Older", createdAt: Date(timeIntervalSince1970: 100))
        let newer = makeLoop(title: "Newer", createdAt: Date(timeIntervalSince1970: 200))
        let repository = StubLoopLibraryRepository(results: [.success([older, newer])])
        let model = HomeViewModel(repository: repository)

        await model.loadIfNeeded()

        XCTAssertEqual(model.loops.map(\.title), ["Newer", "Older"])
    }

    func testInitialLoadRunsOnlyOnceWhenHomeReappears() async {
        let repository = StubLoopLibraryRepository(results: [.success([])])
        let model = HomeViewModel(repository: repository)

        await model.loadIfNeeded()
        await model.loadIfNeeded()

        XCTAssertEqual(repository.loadCount, 1)
    }

    func testInitialLoadFailureCanBeRetriedSuccessfully() async {
        let savedLoop = makeLoop(title: "Recovered Loop", createdAt: Date(timeIntervalSince1970: 150))
        let repository = StubLoopLibraryRepository(results: [
            .failure(.unavailable),
            .success([savedLoop])
        ])
        let model = HomeViewModel(repository: repository)

        await model.loadIfNeeded()

        XCTAssertTrue(model.loops.isEmpty)
        XCTAssertNotNil(model.errorMessage)
        XCTAssertFalse(model.isLoading)

        await model.retry()

        XCTAssertEqual(model.loops, [savedLoop])
        XCTAssertNil(model.errorMessage)
        XCTAssertFalse(model.isLoading)
    }

    func testFailedRefreshPreservesLastSuccessfulLibrarySnapshot() async {
        let savedLoop = makeLoop(title: "First Loop", createdAt: Date(timeIntervalSince1970: 100))
        let repository = StubLoopLibraryRepository(results: [
            .success([savedLoop]),
            .failure(.unavailable)
        ])
        let model = HomeViewModel(repository: repository)

        await model.loadIfNeeded()
        await model.retry()

        XCTAssertEqual(model.loops, [savedLoop])
        XCTAssertNotNil(model.errorMessage)
        XCTAssertFalse(model.isLoading)
    }

    func testOlderRequestCannotOverwriteANewerRetry() async {
        let repository = DeferredLoopLibraryRepository()
        let model = HomeViewModel(repository: repository)

        let firstLoad = Task { await model.loadIfNeeded() }
        await repository.waitForPendingCount(1)

        let retry = Task { await model.retry() }
        await repository.waitForPendingCount(2)
        XCTAssertEqual(repository.pendingCount, 2)

        let newerLoop = makeLoop(title: "Newer result", createdAt: Date(timeIntervalSince1970: 200))
        repository.resolve(1, with: .success([newerLoop]))
        await retry.value

        let olderLoop = makeLoop(title: "Older result", createdAt: Date(timeIntervalSince1970: 100))
        repository.resolve(0, with: .success([olderLoop]))
        await firstLoad.value

        XCTAssertEqual(model.loops, [newerLoop])
        XCTAssertFalse(model.isLoading)
    }

    private func makeLoop(title: String, createdAt: Date) -> LoopSummary {
        LoopSummary(
            id: UUID(),
            title: title,
            kitName: "Afro Groove",
            duration: 20,
            createdAt: createdAt
        )
    }
}

@MainActor
private final class StubLoopLibraryRepository: LoopLibraryRepository {
    enum Failure: Error {
        case unavailable
    }

    private let results: [Result<[LoopSummary], Failure>]
    private(set) var loadCount = 0

    init(results: [Result<[LoopSummary], Failure>]) {
        precondition(!results.isEmpty)
        self.results = results
    }

    func loadRecentLoops() async throws -> [LoopSummary] {
        let resultIndex = min(loadCount, results.count - 1)
        loadCount += 1
        return try results[resultIndex].get()
    }
}


@MainActor
private final class DeferredLoopLibraryRepository: LoopLibraryRepository {
    private var continuations: [CheckedContinuation<[LoopSummary], any Error>] = []

    var pendingCount: Int {
        continuations.count
    }

    func loadRecentLoops() async throws -> [LoopSummary] {
        try await withCheckedThrowingContinuation { continuation in
            continuations.append(continuation)
        }
    }

    func resolve(_ index: Int, with result: Result<[LoopSummary], any Error>) {
        continuations[index].resume(with: result)
    }

    func waitForPendingCount(_ count: Int) async {
        for _ in 0..<100 {
            if pendingCount >= count { return }
            await Task.yield()
        }
    }
}
