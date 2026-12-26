import AVFoundation
import Foundation
import LoopLabCore

enum SavedLoopAudioExportError: Error, Equatable {
    case missingTrackAudio
    case invalidProcessingFormat
    case bufferAllocationFailed
    case nonFiniteSample
    case invalidOutput
}

protocol SavedLoopAudioExporting: Sendable {
    func export(record: SavedLoopRecord) async throws -> URL
    func removeExport(at url: URL) async
}

struct CompositionAudioExportService: SavedLoopAudioExporting, Sendable {
    private static let exportFolderName = "LoopLabExports"
    private static let framesPerWrite = 4_096
    private static let outputChannels: AVAudioChannelCount = 2
    private static let masterLimiterAmount: Float = 0.35

    func export(record: SavedLoopRecord) async throws -> URL {
        let directory = Self.exportDirectory
        let filename = "LoopLab-\(Self.safeFilename(record.title))-\(record.id.uuidString.prefix(8))-\(UUID().uuidString.prefix(8)).wav"
        let destination = directory.appendingPathComponent(filename)

        let worker = Task.detached(priority: .userInitiated) {
            do {
                try Task.checkCancellation()
                try FileManager.default.createDirectory(
                    at: directory,
                    withIntermediateDirectories: true
                )

                let rendered = try CompositionAudioRenderer().render(record.composition)
                try Task.checkCancellation()

                try Self.writeWave(rendered, to: destination)
                try Task.checkCancellation()
                try Self.validateWave(
                    at: destination,
                    expectedFrameCount: rendered.frameCount,
                    sampleRate: rendered.sampleRate
                )
                return destination
            } catch {
                try? FileManager.default.removeItem(at: destination)
                throw error
            }
        }

        return try await withTaskCancellationHandler {
            try await worker.value
        } onCancel: {
            worker.cancel()
        }
    }

    func removeExport(at url: URL) async {
        let directory = Self.exportDirectory.standardizedFileURL
        await Task.detached(priority: .utility) {
            guard url.deletingLastPathComponent().standardizedFileURL == directory else {
                return
            }
            try? FileManager.default.removeItem(at: url)
        }.value
    }

    private static var exportDirectory: URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent(exportFolderName, isDirectory: true)
    }

    private static func safeFilename(_ title: String) -> String {
        let pieces = title.components(separatedBy: CharacterSet.alphanumerics.inverted)
        let joined = pieces.filter { !$0.isEmpty }.joined(separator: "-")
        return String((joined.isEmpty ? "Loop" : joined).prefix(48))
    }

    private static func writeWave(
        _ rendered: RenderedCompositionAudio,
        to url: URL
    ) throws {
        guard rendered.frameCount > 0,
              rendered.tracks.count == InstrumentTrack.allCases.count else {
            throw SavedLoopAudioExportError.missingTrackAudio
        }

        let trackSamples = Dictionary(
            uniqueKeysWithValues: rendered.tracks.map { ($0.track, $0.samples) }
        )
        guard let percussion = trackSamples[.percussion],
              let bass = trackSamples[.bass],
              let keys = trackSamples[.keys],
              percussion.count == rendered.frameCount,
              bass.count == rendered.frameCount,
              keys.count == rendered.frameCount else {
            throw SavedLoopAudioExportError.missingTrackAudio
        }

        let settings: [String: Any] = [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVSampleRateKey: rendered.sampleRate,
            AVNumberOfChannelsKey: outputChannels,
            AVLinearPCMBitDepthKey: 16,
            AVLinearPCMIsFloatKey: false,
            AVLinearPCMIsBigEndianKey: false,
            AVLinearPCMIsNonInterleaved: false
        ]

        let file = try AVAudioFile(
            forWriting: url,
            settings: settings,
            commonFormat: .pcmFormatFloat32,
            interleaved: false
        )
        let format = file.processingFormat
        guard format.commonFormat == .pcmFormatFloat32,
              format.channelCount == outputChannels,
              let channelData = AVAudioPCMBuffer(
                pcmFormat: format,
                frameCapacity: AVAudioFrameCount(framesPerWrite)
              ) else {
            throw SavedLoopAudioExportError.invalidProcessingFormat
        }
        guard let channels = channelData.floatChannelData else {
            throw SavedLoopAudioExportError.bufferAllocationFailed
        }

        var frameOffset = 0
        while frameOffset < rendered.frameCount {
            try Task.checkCancellation()
            let framesToWrite = min(framesPerWrite, rendered.frameCount - frameOffset)
            channelData.frameLength = AVAudioFrameCount(framesToWrite)

            for frame in 0..<framesToWrite {
                let sourceIndex = frameOffset + frame
                let mixed = percussion[sourceIndex] + bass[sourceIndex] + keys[sourceIndex]
                guard mixed.isFinite else {
                    throw SavedLoopAudioExportError.nonFiniteSample
                }

                let limited = mixed / (1 + abs(mixed) * masterLimiterAmount)
                let safeSample = min(max(limited, -1), 0.999969)
                channels[0][frame] = safeSample
                channels[1][frame] = safeSample
            }

            try file.write(from: channelData)
            frameOffset += framesToWrite
        }
    }

    private static func validateWave(
        at url: URL,
        expectedFrameCount: Int,
        sampleRate: Double
    ) throws {
        let file = try AVAudioFile(forReading: url)
        let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
        let fileSize = (attributes[.size] as? NSNumber)?.intValue ?? 0

        guard fileSize > 44,
              file.fileFormat.sampleRate == sampleRate,
              file.fileFormat.channelCount == outputChannels,
              file.fileFormat.commonFormat == .pcmFormatInt16,
              file.length == AVAudioFramePosition(expectedFrameCount) else {
            throw SavedLoopAudioExportError.invalidOutput
        }
    }
}
