#if DEBUG
import Foundation
import LoopLabCore

/// Deterministic local repositories used only by XCUITest launch settings.
/// This entire file is excluded from Release builds.
@MainActor
enum UITestDependencies {
    static let populatedLoopID = UUID(
        uuidString: "A17E2B8C-3D41-4E67-9A12-6C5D4F3B2A10"
    )!

    static var currentMode: String {
        selectedMode(
            arguments: ProcessInfo.processInfo.arguments,
            environment: ProcessInfo.processInfo.environment
        )
    }

    static func isUITesting(
        arguments: [String],
        environment: [String: String]
    ) -> Bool {
        arguments.contains("-LOOPLAB_UI_TEST_MODE")
            || environment["LOOPLAB_UI_TEST_MODE"] != nil
            || arguments.contains("-ui-testing-retry")
            || arguments.contains("-ui-testing-populated")
    }

    static func selectedMode(
        arguments: [String],
        environment: [String: String]
    ) -> String {
        let argumentMode: String? = {
            guard let index = arguments.firstIndex(of: "-LOOPLAB_UI_TEST_MODE"),
                  arguments.indices.contains(index + 1) else {
                return nil
            }
            return arguments[index + 1]
        }()

        if arguments.contains("-ui-testing-retry") {
            return "retry"
        }
        if arguments.contains("-ui-testing-populated") {
            return "populated"
        }

        return environment["LOOPLAB_UI_TEST_MODE"]
            ?? argumentMode
            ?? UserDefaults.standard.string(forKey: "LOOPLAB_UI_TEST_MODE")
            ?? "empty"
    }

    static func makeReadinessState(
        arguments: [String],
        environment: [String: String]
    ) -> ReadinessPresentationState {
        switch selectedMode(arguments: arguments, environment: environment) {
        case "readiness-ready":
            print("[LoopLab UI Test] Readiness fixture mode: ready")
            return .uiTestReady
        default:
            return .integrationPending
        }
    }

    static func makeLoopLibraryRepository(
        arguments: [String],
        environment: [String: String]
    ) -> any LoopLibraryRepository {
        switch selectedMode(arguments: arguments, environment: environment) {
        case "retry":
            print("[LoopLab UI Test] Library fixture mode: retry")
            return UITestLoopLibraryRepository(mode: .failOnce)
        case "populated", "saved-loop-export-fail-once", "saved-loop-export-slow":
            print("[LoopLab UI Test] Library fixture mode: populated")
            return UITestLoopLibraryRepository(mode: .populated)
        case "saved-loop-retry":
            print("[LoopLab UI Test] Saved-loop detail fixture mode: fail once")
            return UITestLoopLibraryRepository(mode: .savedLoopFailOnce)
        case "save-success":
            print("[LoopLab UI Test] Save fixture mode: success")
            return UITestLoopLibraryRepository(mode: .saveSuccess)
        case "save-fail-once":
            print("[LoopLab UI Test] Save fixture mode: fail once")
            return UITestLoopLibraryRepository(mode: .saveFailOnce)
        case "delete-fail-once":
            print("[LoopLab UI Test] Delete fixture mode: fail once")
            return UITestLoopLibraryRepository(mode: .deleteFailOnce)
        case "remix-success":
            print("[LoopLab UI Test] Remix fixture mode: success")
            return UITestLoopLibraryRepository(mode: .remixSuccess)
        case "remix-fail-once":
            print("[LoopLab UI Test] Remix fixture mode: fail once")
            return UITestLoopLibraryRepository(mode: .remixFailOnce)
        default:
            print("[LoopLab UI Test] Library fixture mode: empty")
            return EmptyLoopLibraryRepository()
        }
    }

    static func makeSavedLoopAudioExporter(
        arguments: [String],
        environment: [String: String]
    ) -> (any SavedLoopAudioExporting)? {
        switch selectedMode(arguments: arguments, environment: environment) {
        case "saved-loop-export-fail-once":
            print("[LoopLab UI Test] Audio export fixture mode: fail once")
            return UITestSavedLoopAudioExporter()
        case "saved-loop-export-slow":
            print("[LoopLab UI Test] Audio export fixture mode: slow")
            return UITestSlowSavedLoopAudioExporter()
        default:
            return nil
        }
    }
}

@MainActor
private final class UITestLoopLibraryRepository: LoopLibraryRepository {
    enum Mode: Equatable {
        case populated
        case failOnce
        case savedLoopFailOnce
        case saveSuccess
        case saveFailOnce
        case deleteFailOnce
        case remixSuccess
        case remixFailOnce
    }

    private enum FixtureError: Error {
        case unavailable
    }

    private let mode: Mode
    private var hasFailed = false
    private var hasSaveFailed = false
    private var hasDeleteFailed = false
    private var fixtureDeleted = false
    private var savedRecords: [SavedLoopRecord] = []

    init(mode: Mode) {
        self.mode = mode
    }

    func loadRecentLoops() async throws -> [LoopSummary] {
        if mode == .failOnce && !hasFailed {
            hasFailed = true
            throw FixtureError.unavailable
        }

        switch mode {
        case .saveSuccess, .saveFailOnce:
            return savedRecords
                .map(\.summary)
                .sorted { $0.createdAt > $1.createdAt }
        case .remixSuccess, .remixFailOnce:
            var loops = savedRecords.map(\.summary)
            if !fixtureDeleted {
                loops.append(fixtureSummary)
            }
            return loops.sorted { $0.createdAt > $1.createdAt }
        case .populated, .failOnce, .savedLoopFailOnce, .deleteFailOnce:
            return fixtureDeleted ? [] : [fixtureSummary]
        }
    }

    func loadLoop(id: UUID) async throws -> LoopSummary? {
        if mode == .savedLoopFailOnce && !hasFailed {
            hasFailed = true
            throw FixtureError.unavailable
        }

        let loops = try await loadRecentLoops()
        return loops.first { $0.id == id }
    }

    func loadSavedLoop(id: UUID) async throws -> SavedLoopRecord? {
        if mode == .savedLoopFailOnce && !hasFailed {
            hasFailed = true
            throw FixtureError.unavailable
        }

        switch mode {
        case .saveSuccess, .saveFailOnce:
            return savedRecords.first { $0.id == id }
        case .remixSuccess, .remixFailOnce:
            if !fixtureDeleted,
               id == UITestDependencies.populatedLoopID {
                return fixtureRecord
            }
            return savedRecords.first { $0.id == id }
        case .populated, .failOnce, .savedLoopFailOnce, .deleteFailOnce:
            guard !fixtureDeleted else { return nil }
            return id == UITestDependencies.populatedLoopID
                ? fixtureRecord
                : nil
        }
    }

    func save(_ loop: SavedLoopRecord) async throws {
        guard mode == .saveSuccess
                || mode == .saveFailOnce
                || mode == .remixSuccess
                || mode == .remixFailOnce else {
            throw LoopLibraryRepositoryError.readOnly
        }

        if (mode == .saveFailOnce || mode == .remixFailOnce)
            && !hasSaveFailed {
            hasSaveFailed = true
            throw FixtureError.unavailable
        }

        if let index = savedRecords.firstIndex(where: { $0.id == loop.id }) {
            savedRecords[index] = loop
        } else {
            savedRecords.append(loop)
        }
    }

    func deleteLoop(id: UUID) async throws {
        if mode == .deleteFailOnce && !hasDeleteFailed {
            hasDeleteFailed = true
            throw FixtureError.unavailable
        }

        switch mode {
        case .saveSuccess, .saveFailOnce:
            savedRecords.removeAll { $0.id == id }
        case .remixSuccess, .remixFailOnce:
            if id == UITestDependencies.populatedLoopID {
                fixtureDeleted = true
            }
            savedRecords.removeAll { $0.id == id }
        case .populated, .failOnce, .savedLoopFailOnce, .deleteFailOnce:
            if id == UITestDependencies.populatedLoopID {
                fixtureDeleted = true
            }
        }
    }

    func deleteAllLoops() async throws {
        if mode == .deleteFailOnce && !hasDeleteFailed {
            hasDeleteFailed = true
            throw FixtureError.unavailable
        }

        savedRecords.removeAll()
        fixtureDeleted = true
    }

    private var fixtureSummary: LoopSummary {
        fixtureRecord.summary
    }

    private var fixtureRecord: SavedLoopRecord {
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
        let createdAt = Date(timeIntervalSince1970: 1_796_000_000)

        return SavedLoopRecord(
            id: UITestDependencies.populatedLoopID,
            title: "First Loop",
            selectedKit: .afroGroove,
            composition: composition,
            createdAt: createdAt,
            savedAt: createdAt.addingTimeInterval(2)
        )
    }
}

private struct UITestSavedLoopAudioExporter: SavedLoopAudioExporting {
    private let failureGate = UITestExportFailureGate()

    func export(record: SavedLoopRecord) async throws -> URL {
        if await failureGate.shouldFail() {
            throw UITestAudioExportFixtureError.unavailable
        }
        return try await CompositionAudioExportService().export(record: record)
    }

    func removeExport(at url: URL) async {
        await CompositionAudioExportService().removeExport(at: url)
    }
}

private struct UITestSlowSavedLoopAudioExporter: SavedLoopAudioExporting {
    func export(record: SavedLoopRecord) async throws -> URL {
        try await Task.sleep(nanoseconds: 8_000_000_000)
        try Task.checkCancellation()
        return try await CompositionAudioExportService().export(record: record)
    }

    func removeExport(at url: URL) async {
        await CompositionAudioExportService().removeExport(at: url)
    }
}

private actor UITestExportFailureGate {
    private var hasFailed = false

    func shouldFail() -> Bool {
        guard !hasFailed else { return false }
        hasFailed = true
        return true
    }
}

private enum UITestAudioExportFixtureError: Error {
    case unavailable
}
#endif
