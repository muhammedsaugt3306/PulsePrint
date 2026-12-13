import XCTest
import LoopLabCore
@testable import LoopLab

@MainActor
final class RemixViewModelTests: XCTestCase {
    func testLoadsExactSourceAndStartsUnmodified() async throws {
        let source = makeSourceRecord()
        let repository = RemixStubRepository(result: .success(source))
        let remixID = UUID()
        let model = RemixViewModel(
            sourceLoopID: source.id,
            remixID: remixID,
            repository: repository
        )

        await model.loadIfNeeded()

        XCTAssertEqual(repository.requestedIDs, [source.id])
        XCTAssertEqual(model.sourceRecord, source)
        XCTAssertEqual(model.selectedFeel, .original)
        XCTAssertFalse(model.isModified)
        XCTAssertEqual(model.draftComposition, source.composition)
        XCTAssertEqual(model.previewRecord?.id, remixID)
        XCTAssertEqual(model.previewRecord?.composition, source.composition)
    }

    func testSelectingFullerBuildsDeterministicDraftWithoutMutatingSource() async throws {
        let source = makeSourceRecord()
        let sourceCopy = source
        let repository = RemixStubRepository(result: .success(source))
        let remixID = UUID()
        let model = RemixViewModel(
            sourceLoopID: source.id,
            remixID: remixID,
            repository: repository
        )
        await model.loadIfNeeded()

        model.select(.fuller)

        XCTAssertTrue(model.isModified)
        XCTAssertEqual(model.sourceRecord, sourceCopy)
        XCTAssertEqual(
            model.draftComposition,
            CompositionRemixer().remix(source.composition, feel: .fuller)
        )
        XCTAssertEqual(model.previewRecord?.id, remixID)
        XCTAssertEqual(model.previewRecord?.selectedKit, source.selectedKit)
    }

    func testMissingSourceIsUnavailableWithoutInventingDraft() async {
        let repository = RemixStubRepository(result: .success(nil))
        let model = RemixViewModel(
            sourceLoopID: UUID(),
            remixID: UUID(),
            repository: repository
        )

        await model.loadIfNeeded()

        XCTAssertTrue(model.isUnavailable)
        XCTAssertNil(model.sourceRecord)
        XCTAssertNil(model.draftComposition)
        XCTAssertNil(model.previewRecord)
    }

    func testLoadFailureCanRetry() async {
        let source = makeSourceRecord()
        let repository = RemixSequenceRepository(results: [
            .failure(.unavailable),
            .success(source)
        ])
        let model = RemixViewModel(
            sourceLoopID: source.id,
            remixID: UUID(),
            repository: repository
        )

        await model.loadIfNeeded()
        XCTAssertNotNil(model.errorMessage)
        XCTAssertNil(model.sourceRecord)

        await model.retry()
        XCTAssertNil(model.errorMessage)
        XCTAssertEqual(model.sourceRecord, source)
    }

    private func makeSourceRecord() -> SavedLoopRecord {
        let createdAt = Date(timeIntervalSince1970: 1_796_000_000)
        return SavedLoopRecord(
            id: UUID(),
            title: "First Loop",
            selectedKit: .afroGroove,
            composition: AfroGrooveComposer().compose(
                CompositionRequest(
                    seed: 43,
                    bars: 8,
                    tempoBPM: 96,
                    influence: MusicalInfluence(
                        grooveDensity: .steady,
                        breathingExpression: 0.72
                    )
                )
            ),
            createdAt: createdAt,
            savedAt: createdAt.addingTimeInterval(2)
        )
    }
}

@MainActor
private final class RemixStubRepository: LoopLibraryRepository {
    private let result: Result<SavedLoopRecord?, RemixSequenceRepository.Failure>
    private(set) var requestedIDs: [UUID] = []

    init(result: Result<SavedLoopRecord?, RemixSequenceRepository.Failure>) {
        self.result = result
    }

    func loadRecentLoops() async throws -> [LoopSummary] {
        []
    }

    func loadSavedLoop(id: UUID) async throws -> SavedLoopRecord? {
        requestedIDs.append(id)
        return try result.get()
    }
}

@MainActor
private final class RemixSequenceRepository: LoopLibraryRepository {
    enum Failure: Error {
        case unavailable
    }

    private let results: [Result<SavedLoopRecord?, Failure>]
    private var index = 0

    init(results: [Result<SavedLoopRecord?, Failure>]) {
        self.results = results
    }

    func loadRecentLoops() async throws -> [LoopSummary] {
        []
    }

    func loadSavedLoop(id: UUID) async throws -> SavedLoopRecord? {
        let result = results[min(index, results.count - 1)]
        index += 1
        return try result.get()
    }
}
