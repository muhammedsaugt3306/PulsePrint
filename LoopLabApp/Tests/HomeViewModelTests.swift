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
