import XCTest
import LoopLabCore
@testable import LoopLab

@MainActor
final class SavedLoopExportViewModelTests: XCTestCase {
    func testExportMovesThroughPreparingToShareAndCleansAfterDismissal() async throws {
        let fileURL = makeTemporaryURL()
        let exporter = DeferredSavedLoopAudioExporter()
        let model = SavedLoopExportViewModel(exporter: exporter)

        model.export(record: makeRecord())
        XCTAssertEqual(model.state, .preparing)
        await exporter.waitForExportCount(1)
        await exporter.resolve(0, with: fileURL)
        await waitForState(.readyToShare, model: model)

        XCTAssertEqual(model.shareFile?.url, fileURL)
        XCTAssertTrue(FileManager.default.fileExists(atPath: fileURL.path))

        model.finishSharing()
        await exporter.waitForCleanupCount(1)

        XCTAssertNil(model.shareFile)
        XCTAssertEqual(model.state, .idle)
        XCTAssertFalse(FileManager.default.fileExists(atPath: fileURL.path))
    }

    func testExportFailureCanBeRetriedWithoutLosingTheSavedRecord() async throws {
        let fileURL = makeTemporaryURL()
        let exporter = FailOnceSavedLoopAudioExporter(fileURL: fileURL)
        let model = SavedLoopExportViewModel(exporter: exporter)
        let record = makeRecord()

        model.export(record: record)
        await waitForState(.failed, model: model)

        XCTAssertEqual(
            model.errorMessage,
            "This loop couldn't be exported. Try again."
        )
        XCTAssertNil(model.shareFile)

        model.export(record: record)
        await waitForState(.readyToShare, model: model)

        XCTAssertEqual(model.shareFile?.url, fileURL)
        let exportCount = await exporter.exportCount()
        XCTAssertEqual(exportCount, 2)

        model.finishSharing()
        await exporter.waitForCleanupCount(1)
        XCTAssertFalse(FileManager.default.fileExists(atPath: fileURL.path))
    }

    func testRepeatedActivationWhilePreparingStartsOnlyOneExport() async throws {
        let fileURL = makeTemporaryURL()
        let exporter = DeferredSavedLoopAudioExporter()
        let model = SavedLoopExportViewModel(exporter: exporter)
        let record = makeRecord()

        model.export(record: record)
        model.export(record: record)
        await exporter.waitForExportCount(1)

        let exportCount = await exporter.exportCount()
        XCTAssertEqual(exportCount, 1)
        XCTAssertEqual(model.state, .preparing)

        await exporter.resolve(0, with: fileURL)
        await waitForState(.readyToShare, model: model)
        model.finishSharing()
        await exporter.waitForCleanupCount(1)
    }

    func testCancelledExportCannotPublishAStaleShareFile() async throws {
        let staleURL = makeTemporaryURL()
        let currentURL = makeTemporaryURL()
        let exporter = DeferredSavedLoopAudioExporter()
        let model = SavedLoopExportViewModel(exporter: exporter)
        let record = makeRecord()

        model.export(record: record)
        await exporter.waitForExportCount(1)
        model.cancelPendingExport()

        XCTAssertEqual(model.state, .idle)
        model.export(record: record)
        await exporter.waitForExportCount(2)

        await exporter.resolve(1, with: currentURL)
        await waitForState(.readyToShare, model: model)
        XCTAssertEqual(model.shareFile?.url, currentURL)

        await exporter.resolve(0, with: staleURL)
        await exporter.waitForCleanupCount(1)
        XCTAssertEqual(model.shareFile?.url, currentURL)
        XCTAssertFalse(FileManager.default.fileExists(atPath: staleURL.path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: currentURL.path))

        model.finishSharing()
        await exporter.waitForCleanupCount(2)
        XCTAssertFalse(FileManager.default.fileExists(atPath: currentURL.path))
    }

    private func waitForState(
        _ expected: SavedLoopExportViewModel.State,
        model: SavedLoopExportViewModel
    ) async {
        for _ in 0..<200 {
            if model.state == expected { return }
            try? await Task.sleep(for: .milliseconds(10))
        }
        XCTFail("Expected export state \(expected), received \(model.state).")
    }

    private func makeTemporaryURL() -> URL {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("LoopLabExportViewModelTests", isDirectory: true)
        try? FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )
        return directory.appendingPathComponent("\(UUID().uuidString).wav")
    }

    private func makeRecord() -> SavedLoopRecord {
        let composition = AfroGrooveComposer().compose(
            CompositionRequest(
                seed: 42,
                bars: 1,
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
            title: "Export Fixture",
            selectedKit: .afroGroove,
            composition: composition,
            createdAt: createdAt,
            savedAt: createdAt.addingTimeInterval(2)
        )
    }
}

private actor DeferredSavedLoopAudioExporter: SavedLoopAudioExporting {
    private var continuations: [Int: CheckedContinuation<URL, any Error>] = [:]
    private var currentExportCount = 0
    private var cleanupURLs: [URL] = []

    func export(record: SavedLoopRecord) async throws -> URL {
        let requestIndex = currentExportCount
        currentExportCount += 1
        return try await withCheckedThrowingContinuation { continuation in
            continuations[requestIndex] = continuation
        }
    }

    func resolve(_ index: Int, with url: URL) {
        try? Data([1, 2, 3, 4]).write(to: url)
        continuations.removeValue(forKey: index)?.resume(returning: url)
    }

    func removeExport(at url: URL) async {
        cleanupURLs.append(url)
        try? FileManager.default.removeItem(at: url)
    }

    func exportCount() -> Int {
        currentExportCount
    }

    func waitForExportCount(_ count: Int) async {
        for _ in 0..<200 {
            if currentExportCount >= count { return }
            try? await Task.sleep(for: .milliseconds(10))
        }
    }

    func waitForCleanupCount(_ count: Int) async {
        for _ in 0..<200 {
            if cleanupURLs.count >= count { return }
            try? await Task.sleep(for: .milliseconds(10))
        }
    }
}

private actor FailOnceSavedLoopAudioExporter: SavedLoopAudioExporting {
    private let fileURL: URL
    private var hasFailed = false
    private var currentExportCount = 0
    private var cleanupURLs: [URL] = []

    init(fileURL: URL) {
        self.fileURL = fileURL
    }

    func export(record: SavedLoopRecord) async throws -> URL {
        currentExportCount += 1
        if !hasFailed {
            hasFailed = true
            throw Failure.unavailable
        }
        try Data([1, 2, 3, 4]).write(to: fileURL)
        return fileURL
    }

    func removeExport(at url: URL) async {
        cleanupURLs.append(url)
        try? FileManager.default.removeItem(at: url)
    }

    func exportCount() -> Int {
        currentExportCount
    }

    func waitForCleanupCount(_ count: Int) async {
        for _ in 0..<200 {
            if cleanupURLs.count >= count { return }
            try? await Task.sleep(for: .milliseconds(10))
        }
    }

    private enum Failure: Error {
        case unavailable
    }
}
