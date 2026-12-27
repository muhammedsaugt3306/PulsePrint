import Foundation
import LoopLabCore

@MainActor
final class LocalLoopLibraryRepository: LoopLibraryRepository {
    private let store: LoopLibraryDiskStore

    init(directoryURL: URL) {
        store = LoopLibraryDiskStore(directoryURL: directoryURL)
    }

    static func applicationSupport(fileManager: FileManager = .default) -> LocalLoopLibraryRepository {
        let baseURL = fileManager.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first ?? fileManager.temporaryDirectory

        return LocalLoopLibraryRepository(
            directoryURL: baseURL
                .appendingPathComponent("LoopLab", isDirectory: true)
                .appendingPathComponent("Library", isDirectory: true)
        )
    }

    func loadRecentLoops() async throws -> [LoopSummary] {
        let records = try await store.loadRecords()
        return records
            .map(\.summary)
            .sorted { $0.createdAt > $1.createdAt }
    }

    func loadLoop(id: UUID) async throws -> LoopSummary? {
        let record = try await store.loadRecord(id: id)
        return record?.summary
    }

    func loadSavedLoop(id: UUID) async throws -> SavedLoopRecord? {
        try await store.loadRecord(id: id)
    }

    func save(_ loop: SavedLoopRecord) async throws {
        try await store.save(loop)
    }

    func deleteLoop(id: UUID) async throws {
        try await store.deleteLoop(id: id)
    }

    func deleteAllLoops() async throws {
        try await store.deleteAllLoops()
    }
}

private actor LoopLibraryDiskStore {
    private static let schemaVersion = 1

    private let directoryURL: URL
    private let fileURL: URL
    private let fileManager: FileManager

    init(directoryURL: URL) {
        self.directoryURL = directoryURL
        self.fileURL = directoryURL.appendingPathComponent("library-v1.json")
        self.fileManager = .default
    }

    func loadRecords() throws -> [SavedLoopRecord] {
        try readEnvelope().loops.map { try $0.domainRecord() }
    }

    func loadRecord(id: UUID) throws -> SavedLoopRecord? {
        guard let record = try readEnvelope().loops.first(where: { $0.id == id }) else {
            return nil
        }
        return try record.domainRecord()
    }

    func save(_ loop: SavedLoopRecord) throws {
        var envelope = try readEnvelope()
        let encoded = PersistedLoopV1(loop)

        if let index = envelope.loops.firstIndex(where: { $0.id == loop.id }) {
            envelope.loops[index] = encoded
        } else {
            envelope.loops.append(encoded)
        }

        envelope.loops.sort { $0.createdAt > $1.createdAt }
        try writeEnvelope(envelope)
    }

    func deleteLoop(id: UUID) throws {
        var envelope = try readEnvelope()
        envelope.loops.removeAll { $0.id == id }
        try writeEnvelope(envelope)
    }

    func deleteAllLoops() throws {
        let envelope = PersistedLoopLibraryEnvelope(
            schemaVersion: Self.schemaVersion,
            loops: []
        )
        try writeEnvelope(envelope)
    }

    private func readEnvelope() throws -> PersistedLoopLibraryEnvelope {
        guard fileManager.fileExists(atPath: fileURL.path) else {
            return PersistedLoopLibraryEnvelope(
                schemaVersion: Self.schemaVersion,
                loops: []
            )
        }

        let data = try Data(contentsOf: fileURL)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .millisecondsSince1970
        let envelope = try decoder.decode(PersistedLoopLibraryEnvelope.self, from: data)

        guard envelope.schemaVersion == Self.schemaVersion else {
            throw LocalLoopLibraryError.unsupportedSchemaVersion(
                envelope.schemaVersion
            )
        }

        return envelope
    }

    private func writeEnvelope(_ envelope: PersistedLoopLibraryEnvelope) throws {
        try fileManager.createDirectory(
            at: directoryURL,
            withIntermediateDirectories: true
        )

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .millisecondsSince1970
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(envelope)
        try data.write(to: fileURL, options: [.atomic])
    }
}

enum LocalLoopLibraryError: Error, Equatable {
    case unsupportedSchemaVersion(Int)
    case unsupportedSoundKit(String)
    case invalidComposition
}

private struct PersistedLoopLibraryEnvelope: Codable {
    let schemaVersion: Int
    var loops: [PersistedLoopV1]
}

private struct PersistedLoopV1: Codable {
    let id: UUID
    let title: String
    let soundKitID: String
    let composition: PersistedCompositionV1
    let createdAt: Date
    let savedAt: Date

    init(_ loop: SavedLoopRecord) {
        id = loop.id
        title = loop.title
        soundKitID = loop.selectedKit.persistenceID
        composition = PersistedCompositionV1(loop.composition)
        createdAt = loop.createdAt
        savedAt = loop.savedAt
    }

    func domainRecord() throws -> SavedLoopRecord {
        guard let selectedKit = SoundKit(persistenceID: soundKitID) else {
            throw LocalLoopLibraryError.unsupportedSoundKit(soundKitID)
        }

        return SavedLoopRecord(
            id: id,
            title: title == "\(selectedKit.rawValue) Loop"
                ? SavedLoopRecord.generatedTitle(for: id)
                : title,
            selectedKit: selectedKit,
            composition: try composition.domainComposition(),
            createdAt: createdAt,
            savedAt: savedAt
        )
    }
}

private struct PersistedCompositionV1: Codable {
    let seed: UInt64
    let bars: Int
    let tempoBPM: Double
    let meterNumerator: Int
    let meterDenominator: Int
    let events: [MusicalEvent]
    let automation: [MusicalAutomationEvent]

    init(_ composition: Composition) {
        seed = composition.seed
        bars = composition.bars
        tempoBPM = composition.tempoBPM
        meterNumerator = composition.meterNumerator
        meterDenominator = composition.meterDenominator
        events = composition.events
        automation = composition.automation
    }

    func domainComposition() throws -> Composition {
        guard bars > 0,
              tempoBPM.isFinite,
              tempoBPM > 0,
              meterNumerator > 0,
              meterDenominator > 0,
              events.allSatisfy({ event in
                  event.bar >= 0
                      && event.bar < bars
                      && event.step >= 0
                      && event.step < Composition.stepsPerBar
                      && event.midiNote >= 0
                      && event.midiNote <= 127
                      && event.velocity >= 0
                      && event.velocity <= 127
                      && event.durationSteps > 0
                      && (event.voice == nil || event.voice?.track == event.track)
              }),
              automation.allSatisfy({ event in
                  event.bar >= 0
                      && event.bar < bars
                      && event.step >= 0
                      && event.step < Composition.stepsPerBar
                      && event.value.isFinite
                      && event.value >= 0
                      && event.value <= 1
              }) else {
            throw LocalLoopLibraryError.invalidComposition
        }

        return Composition(
            seed: seed,
            bars: bars,
            tempoBPM: tempoBPM,
            meterNumerator: meterNumerator,
            meterDenominator: meterDenominator,
            events: events,
            automation: automation
        )
    }
}

private extension SoundKit {
    var persistenceID: String {
        switch self {
        case .afroGroove:
            return "afroGroove"
        }
    }

    init?(persistenceID: String) {
        switch persistenceID {
        case "afroGroove":
            self = .afroGroove
        default:
            return nil
        }
    }
}
