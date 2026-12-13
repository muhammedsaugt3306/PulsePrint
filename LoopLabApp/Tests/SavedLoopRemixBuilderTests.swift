import XCTest
import LoopLabCore
@testable import LoopLab

final class SavedLoopRemixBuilderTests: XCTestCase {
    func testChangedFeelCreatesNewRecordAndPreservesSource() throws {
        let source = makeSourceRecord()
        let sourceCopy = source
        let remixID = UUID()
        let createdAt = Date(timeIntervalSince1970: 1_796_000_500)

        let remix = try SavedLoopRemixBuilder().makeRemix(
            source: source,
            remixID: remixID,
            feel: .fuller,
            createdAt: createdAt
        )

        XCTAssertEqual(source, sourceCopy)
        XCTAssertNotEqual(remix.id, source.id)
        XCTAssertEqual(remix.id, remixID)
        XCTAssertEqual(remix.title, "First Loop Remix")
        XCTAssertEqual(remix.selectedKit, source.selectedKit)
        XCTAssertEqual(remix.createdAt, createdAt)
        XCTAssertEqual(remix.savedAt, createdAt)
        XCTAssertEqual(
            remix.composition,
            CompositionRemixer().remix(source.composition, feel: .fuller)
        )
        XCTAssertNotEqual(remix.composition, source.composition)
    }

    func testOriginalFeelCannotCreateNoOpRemix() {
        let source = makeSourceRecord()

        XCTAssertThrowsError(
            try SavedLoopRemixBuilder().makeRemix(
                source: source,
                remixID: UUID(),
                feel: .original,
                createdAt: Date()
            )
        ) { error in
            XCTAssertEqual(
                error as? SavedLoopRemixBuilderError,
                .unchanged
            )
        }
    }

    func testRemixCannotReuseSourceIdentity() {
        let source = makeSourceRecord()

        XCTAssertThrowsError(
            try SavedLoopRemixBuilder().makeRemix(
                source: source,
                remixID: source.id,
                feel: .lighter,
                createdAt: Date()
            )
        ) { error in
            XCTAssertEqual(
                error as? SavedLoopRemixBuilderError,
                .sourceIdentityCollision
            )
        }
    }

    func testRemixingARemixDoesNotStackTitleSuffixes() throws {
        let source = makeSourceRecord(title: "First Loop Remix")

        let remix = try SavedLoopRemixBuilder().makeRemix(
            source: source,
            remixID: UUID(),
            feel: .lighter,
            createdAt: Date()
        )

        XCTAssertEqual(remix.title, "First Loop Remix")
    }

    private func makeSourceRecord(
        title: String = "First Loop"
    ) -> SavedLoopRecord {
        let createdAt = Date(timeIntervalSince1970: 1_796_000_000)
        return SavedLoopRecord(
            id: UUID(),
            title: title,
            selectedKit: .afroGroove,
            composition: AfroGrooveComposer().compose(
                CompositionRequest(
                    seed: 43,
                    bars: 8,
                    tempoBPM: 96,
                    influence: MusicalInfluence(
                        grooveDensity: .steady,
                        breathingExpression: 0.72
                    ),
                    commands: [
                        JamCommandEvent(command: .lift, bar: 2),
                        JamCommandEvent(command: .spark, bar: 5)
                    ]
                )
            ),
            createdAt: createdAt,
            savedAt: createdAt.addingTimeInterval(2)
        )
    }
}
