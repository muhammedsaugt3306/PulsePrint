import Foundation
import XCTest
import LoopLabCore
@testable import LoopLab

@MainActor
final class LocalLoopLibraryRepositoryTests: XCTestCase {

    func testMissingLibraryLoadsAsHonestEmptyState() async throws {
        let directoryURL = makeTemporaryDirectoryURL()
        defer { try? FileManager.default.removeItem(at: directoryURL) }
        let repository = makeRepository(directoryURL: directoryURL)

        let recent = try await repository.loadRecentLoops()
        let summary = try await repository.loadLoop(id: UUID())
        let record = try await repository.loadSavedLoop(id: UUID())

        XCTAssertEqual(recent, [])
        XCTAssertNil(summary)
        XCTAssertNil(record)
    }

    func testSaveAndReloadPreserveExactCompositionAcrossRepositoryInstances() async throws {
        let directoryURL = makeTemporaryDirectoryURL()
        defer { try? FileManager.default.removeItem(at: directoryURL) }
        let record = makeRecord()
        let firstRepository = makeRepository(directoryURL: directoryURL)

        try await firstRepository.save(record)

        let secondRepository = makeRepository(directoryURL: directoryURL)
        let reloaded = try await secondRepository.loadSavedLoop(id: record.id)

        let summary = try await secondRepository.loadLoop(id: record.id)
        let recent = try await secondRepository.loadRecentLoops()

        XCTAssertEqual(reloaded, record)
        XCTAssertEqual(summary, record.summary)
        XCTAssertEqual(recent, [record.summary])
    }

    func testLegacyGenericTitlesResolveOnReadWithoutChangingAudioOrDisk() async throws {
        let directoryURL = makeTemporaryDirectoryURL()
        defer { try? FileManager.default.removeItem(at: directoryURL) }
        let repository = makeRepository(directoryURL: directoryURL)
        let record = makeRecord(title: "Afro Groove Loop")
        try await repository.save(record)
        let file = directoryURL.appendingPathComponent("library-v1.json")
        let before = try Data(contentsOf: file)
        let loaded = try await repository.loadSavedLoop(id: record.id)
        XCTAssertEqual(loaded?.title, SavedLoopRecord.generatedTitle(for: record.id))
        XCTAssertEqual(loaded?.composition, record.composition)
        XCTAssertEqual(loaded?.createdAt, record.createdAt)
        XCTAssertEqual(try Data(contentsOf: file), before)
        let id1 = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!
        let id2 = UUID(uuidString: "00000000-0000-0000-0000-000000000002")!
        XCTAssertNotEqual(SavedLoopRecord.generatedTitle(for: id1), SavedLoopRecord.generatedTitle(for: id2))
        let name = SavedLoopRecord.generatedTitle(for: id1)
        XCTAssertEqual(SavedLoopRecord.generatedTitle(for: id1, avoiding: [name]), "\(name) 2")
    }

    func testSavingSameIDReplacesRecordWithoutDuplicatingLibraryRow() async throws {
        let directoryURL = makeTemporaryDirectoryURL()
        defer { try? FileManager.default.removeItem(at: directoryURL) }
        let first = makeRecord(title: "First title")
        let replacement = SavedLoopRecord(
            id: first.id,
            title: "Renamed",
            selectedKit: first.selectedKit,
            composition: first.composition,
            createdAt: first.createdAt,
            savedAt: first.savedAt.addingTimeInterval(5)
        )
        let repository = makeRepository(directoryURL: directoryURL)

        try await repository.save(first)
        try await repository.save(replacement)

        let recent = try await repository.loadRecentLoops()
        let saved = try await repository.loadSavedLoop(id: first.id)

        XCTAssertEqual(recent, [replacement.summary])
        XCTAssertEqual(saved, replacement)
    }

    func testDeleteOneRemovesOnlyRequestedRecordAcrossRepositoryInstances() async throws {
        let directoryURL = makeTemporaryDirectoryURL()
        defer { try? FileManager.default.removeItem(at: directoryURL) }
        let first = makeRecord(title: "First")
        let second = makeRecord(
            title: "Second",
            createdAt: first.createdAt.addingTimeInterval(10)
        )
        let repository = makeRepository(directoryURL: directoryURL)

        try await repository.save(first)
        try await repository.save(second)
        try await repository.deleteLoop(id: first.id)

        let reopened = makeRepository(directoryURL: directoryURL)
        let loops = try await reopened.loadRecentLoops()

        XCTAssertEqual(loops, [second.summary])
        let deletedRecord = try await reopened.loadSavedLoop(id: first.id)
        let remainingRecord = try await reopened.loadSavedLoop(id: second.id)
        XCTAssertNil(deletedRecord)
        XCTAssertEqual(remainingRecord, second)
    }

    func testDeleteUnknownIDIsIdempotentAndPreservesLibrary() async throws {
        let directoryURL = makeTemporaryDirectoryURL()
        defer { try? FileManager.default.removeItem(at: directoryURL) }
        let record = makeRecord()
        let repository = makeRepository(directoryURL: directoryURL)

        try await repository.save(record)
        try await repository.deleteLoop(id: UUID())

        let loops = try await repository.loadRecentLoops()
        XCTAssertEqual(loops, [record.summary])
    }

    func testDeleteAllRemovesEveryRecordAcrossRepositoryInstances() async throws {
        let directoryURL = makeTemporaryDirectoryURL()
        defer { try? FileManager.default.removeItem(at: directoryURL) }
        let repository = makeRepository(directoryURL: directoryURL)

        try await repository.save(makeRecord(title: "First"))
        try await repository.save(
            makeRecord(
                title: "Second",
                createdAt: Date(timeIntervalSince1970: 1_796_000_100)
            )
        )
        try await repository.deleteAllLoops()

        let reopened = makeRepository(directoryURL: directoryURL)
        let loops = try await reopened.loadRecentLoops()
        XCTAssertTrue(loops.isEmpty)
    }

    func testRecentLoopsSortNewestFirstFromPersistedCreatedAt() async throws {
        let directoryURL = makeTemporaryDirectoryURL()
        defer { try? FileManager.default.removeItem(at: directoryURL) }
        let older = makeRecord(
            title: "Older",
            createdAt: Date(timeIntervalSince1970: 100)
        )
        let newer = makeRecord(
            title: "Newer",
            createdAt: Date(timeIntervalSince1970: 200)
        )
        let repository = makeRepository(directoryURL: directoryURL)

        try await repository.save(older)
        try await repository.save(newer)

        let recent = try await repository.loadRecentLoops()
        XCTAssertEqual(recent.map(\.title), ["Newer", "Older"])
    }

    func testFutureSchemaVersionIsRejectedInsteadOfMisread() async throws {
        let directoryURL = makeTemporaryDirectoryURL()
        defer { try? FileManager.default.removeItem(at: directoryURL) }
        try FileManager.default.createDirectory(
            at: directoryURL,
            withIntermediateDirectories: true
        )
        let future = Data(
            #"{"loops":[],"schemaVersion":99}"#.utf8
        )
        try future.write(
            to: directoryURL.appendingPathComponent("library-v1.json"),
            options: [.atomic]
        )

        let repository = makeRepository(directoryURL: directoryURL)

        do {
            _ = try await repository.loadRecentLoops()
            XCTFail("Future schemas must not be silently interpreted as v1.")
        } catch let error as LocalLoopLibraryError {
            XCTAssertEqual(error, .unsupportedSchemaVersion(99))
        }
    }

    func testCorruptLibraryFileFailsTruthfully() async throws {
        let directoryURL = makeTemporaryDirectoryURL()
        defer { try? FileManager.default.removeItem(at: directoryURL) }
        try FileManager.default.createDirectory(
            at: directoryURL,
            withIntermediateDirectories: true
        )
        try Data("not-json".utf8).write(
            to: directoryURL.appendingPathComponent("library-v1.json"),
            options: [.atomic]
        )

        let repository = makeRepository(directoryURL: directoryURL)

        do {
            _ = try await repository.loadRecentLoops()
            XCTFail("Corrupt JSON should surface a load failure.")
        } catch {
            XCTAssertTrue(error is DecodingError)
        }
    }

    func testReadOnlyRepositoryRejectsSaveInsteadOfPretendingPersistenceWorked() async throws {
        let record = makeRecord()
        let repository = EmptyLoopLibraryRepository()

        do {
            try await repository.save(record)
            XCTFail("Read-only repositories must not claim a successful save.")
        } catch let error as LoopLibraryRepositoryError {
            XCTAssertEqual(error, .readOnly)
        }
    }

    func testReadOnlyRepositoryRejectsDeleteMutations() async {
        let repository = EmptyLoopLibraryRepository()

        do {
            try await repository.deleteLoop(id: UUID())
            XCTFail("Read-only repositories must not claim a successful delete.")
        } catch let error as LoopLibraryRepositoryError {
            XCTAssertEqual(error, .readOnly)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }

        do {
            try await repository.deleteAllLoops()
            XCTFail("Read-only repositories must not claim a successful clear.")
        } catch let error as LoopLibraryRepositoryError {
            XCTAssertEqual(error, .readOnly)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testUnknownPersistedSoundKitIsRejected() async throws {
        let directoryURL = makeTemporaryDirectoryURL()
        defer { try? FileManager.default.removeItem(at: directoryURL) }
        let repository = makeRepository(directoryURL: directoryURL)
        try await repository.save(makeRecord())

        try mutateLibraryJSON(at: directoryURL) { root in
            var loops = try XCTUnwrap(root["loops"] as? [[String: Any]])
            loops[0]["soundKitID"] = "futureKit"
            root["loops"] = loops
        }

        do {
            _ = try await repository.loadRecentLoops()
            XCTFail("Unknown sound-kit IDs must not be silently mapped.")
        } catch let error as LocalLoopLibraryError {
            XCTAssertEqual(error, .unsupportedSoundKit("futureKit"))
        }
    }

    func testInvalidPersistedCompositionIsRejected() async throws {
        let directoryURL = makeTemporaryDirectoryURL()
        defer { try? FileManager.default.removeItem(at: directoryURL) }
        let repository = makeRepository(directoryURL: directoryURL)
        let record = makeRecord()
        try await repository.save(record)

        try mutateLibraryJSON(at: directoryURL) { root in
            var loops = try XCTUnwrap(root["loops"] as? [[String: Any]])
            var composition = try XCTUnwrap(
                loops[0]["composition"] as? [String: Any]
            )
            composition["bars"] = 0
            loops[0]["composition"] = composition
            root["loops"] = loops
        }

        do {
            _ = try await repository.loadSavedLoop(id: record.id)
            XCTFail("Invalid persisted composition must be rejected.")
        } catch let error as LocalLoopLibraryError {
            XCTAssertEqual(error, .invalidComposition)
        }
    }

    func testPersistedVoiceMustBelongToItsTopLevelTrack() async throws {
        let directoryURL = makeTemporaryDirectoryURL()
        defer { try? FileManager.default.removeItem(at: directoryURL) }
        let repository = makeRepository(directoryURL: directoryURL)
        let record = makeRecord()
        try await repository.save(record)

        try mutateLibraryJSON(at: directoryURL) { root in
            var loops = try XCTUnwrap(root["loops"] as? [[String: Any]])
            var composition = try XCTUnwrap(loops[0]["composition"] as? [String: Any])
            var events = try XCTUnwrap(composition["events"] as? [[String: Any]])
            let percussionIndex = try XCTUnwrap(
                events.firstIndex { ($0["track"] as? String) == InstrumentTrack.percussion.rawValue }
            )
            events[percussionIndex]["voice"] = "bassFoundation"
            composition["events"] = events
            loops[0]["composition"] = composition
            root["loops"] = loops
        }

        do {
            _ = try await repository.loadSavedLoop(id: record.id)
            XCTFail("A Bass voice must not be accepted on a Drums event.")
        } catch let error as LocalLoopLibraryError {
            XCTAssertEqual(error, .invalidComposition)
        }
    }

    func testPersistedV1PayloadContainsNoRawCameraOrPhysiologicalSeries() async throws {
        let directoryURL = makeTemporaryDirectoryURL()
        defer { try? FileManager.default.removeItem(at: directoryURL) }
        let repository = makeRepository(directoryURL: directoryURL)
        try await repository.save(makeRecord())

        let data = try Data(
            contentsOf: directoryURL.appendingPathComponent("library-v1.json")
        )
        let json = try XCTUnwrap(String(data: data, encoding: .utf8)).lowercased()

        XCTAssertFalse(json.contains("camera"))
        XCTAssertFalse(json.contains("frame"))
        XCTAssertFalse(json.contains("pulse"))
        XCTAssertFalse(json.contains("heartrate"))
        XCTAssertFalse(json.contains("breathingrate"))
        XCTAssertTrue(json.contains("composition"))
        XCTAssertTrue(json.contains("events"))
        XCTAssertTrue(json.contains("automation"))
    }

    private func libraryFileURL(_ directoryURL: URL) -> URL {
        directoryURL.appendingPathComponent("library-v1.json")
    }

    private func mutateLibraryJSON(
        at directoryURL: URL,
        mutation: (inout [String: Any]) throws -> Void
    ) throws {
        let url = libraryFileURL(directoryURL)
        let data = try Data(contentsOf: url)
        var root = try XCTUnwrap(
            JSONSerialization.jsonObject(with: data) as? [String: Any]
        )
        try mutation(&root)
        let mutated = try JSONSerialization.data(
            withJSONObject: root,
            options: [.sortedKeys]
        )
        try mutated.write(to: url, options: [.atomic])
    }

    private func makeRepository(
        directoryURL: URL
    ) -> LocalLoopLibraryRepository {
        LocalLoopLibraryRepository(directoryURL: directoryURL)
    }

    private func makeTemporaryDirectoryURL() -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent(
                "LoopLabLibraryTests-\(UUID().uuidString)",
                isDirectory: true
            )
    }

    private func makeRecord(
        title: String = "My Loop",
        createdAt: Date = Date(timeIntervalSince1970: 1_796_000_000)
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

        return SavedLoopRecord(
            id: UUID(),
            title: title,
            selectedKit: .afroGroove,
            composition: composition,
            createdAt: createdAt,
            savedAt: createdAt.addingTimeInterval(2)
        )
    }
}
