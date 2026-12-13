import AVFoundation
import XCTest
import LoopLabCore
@testable import LoopLab

@MainActor
final class SavedLoopAudioExportServiceTests: XCTestCase {
    func testExportsStereoPCM16WaveWithExactCompositionDurationAndAudibleSamples() async throws {
        let record = makeRecord(bars: 1)
        let rendered = try CompositionAudioRenderer().render(record.composition)
        let exporter = CompositionAudioExportService()
        let url = try await exporter.export(record: record)
        defer { try? FileManager.default.removeItem(at: url) }

        let data = try Data(contentsOf: url)
        XCTAssertEqual(String(data: data.prefix(4), encoding: .ascii), "RIFF")
        XCTAssertEqual(String(data: data.subdata(in: 8..<12), encoding: .ascii), "WAVE")

        let file = try AVAudioFile(forReading: url)
        XCTAssertEqual(file.fileFormat.sampleRate, 44_100, accuracy: 0.01)
        XCTAssertEqual(file.fileFormat.channelCount, 2)
        XCTAssertEqual(file.fileFormat.commonFormat, .pcmFormatInt16)
        XCTAssertEqual(file.length, AVAudioFramePosition(rendered.frameCount))

        let buffer = try XCTUnwrap(
            AVAudioPCMBuffer(
                pcmFormat: file.processingFormat,
                frameCapacity: AVAudioFrameCount(file.length)
            )
        )
        try file.read(into: buffer)
        let channels = try XCTUnwrap(buffer.floatChannelData)
        var peak: Float = 0
        var energy = 0.0

        for frame in 0..<Int(buffer.frameLength) {
            let left = channels[0][frame]
            let right = channels[1][frame]
            XCTAssertTrue(left.isFinite)
            XCTAssertTrue(right.isFinite)
            XCTAssertEqual(Double(left), Double(right), accuracy: 0.00001)
            peak = max(peak, abs(left))
            energy += Double(left * left)
        }

        let rms = sqrt(energy / Double(buffer.frameLength))
        XCTAssertGreaterThan(peak, 0.02)
        XCTAssertLessThanOrEqual(peak, 1)
        XCTAssertGreaterThan(rms, 0.01)
    }

    func testSameCompositionProducesIdenticalPCMAndUniqueFileURLs() async throws {
        let record = makeRecord(bars: 1)
        let exporter = CompositionAudioExportService()
        let firstURL = try await exporter.export(record: record)
        let secondURL = try await exporter.export(record: record)
        defer {
            try? FileManager.default.removeItem(at: firstURL)
            try? FileManager.default.removeItem(at: secondURL)
        }

        XCTAssertNotEqual(firstURL, secondURL)
        XCTAssertEqual(
            try Data(contentsOf: firstURL),
            try Data(contentsOf: secondURL)
        )
    }

    func testInvalidCompositionFailsWithoutLeavingAnExportFile() async throws {
        let invalidComposition = Composition(
            seed: 42,
            bars: 0,
            tempoBPM: 96,
            meterNumerator: 4,
            meterDenominator: 4,
            events: [],
            automation: []
        )
        let record = makeRecord(composition: invalidComposition)
        let exporter = CompositionAudioExportService()
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("LoopLabExports", isDirectory: true)
        let before = Set(
            (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []
        )

        do {
            _ = try await exporter.export(record: record)
            XCTFail("An invalid composition must not produce a WAV file.")
        } catch {
            // Expected: renderer validation owns invalid duration/structure.
        }

        let after = Set(
            (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []
        )
        XCTAssertEqual(after, before)
    }

    func testCleanupDeletesOnlyFilesInsideTheOwnedExportDirectory() async throws {
        let exporter = CompositionAudioExportService()
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("LoopLabExports", isDirectory: true)
        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )
        let ownedURL = directory.appendingPathComponent("owned-\(UUID().uuidString).wav")
        let outsideURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("outside-\(UUID().uuidString).wav")
        try Data([1, 2, 3]).write(to: ownedURL)
        try Data([4, 5, 6]).write(to: outsideURL)
        defer { try? FileManager.default.removeItem(at: outsideURL) }

        await exporter.removeExport(at: ownedURL)
        await exporter.removeExport(at: outsideURL)

        XCTAssertFalse(FileManager.default.fileExists(atPath: ownedURL.path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: outsideURL.path))
    }

    private func makeRecord(
        bars: Int = 1,
        composition: Composition? = nil
    ) -> SavedLoopRecord {
        let source = composition ?? AfroGrooveComposer().compose(
            CompositionRequest(
                seed: 42,
                bars: bars,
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
            title: "First Loop / Safe Export",
            selectedKit: .afroGroove,
            composition: source,
            createdAt: createdAt,
            savedAt: createdAt.addingTimeInterval(2)
        )
    }
}
