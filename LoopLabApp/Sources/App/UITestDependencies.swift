#if DEBUG
import Foundation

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
        case "populated":
            print("[LoopLab UI Test] Library fixture mode: populated")
            return UITestLoopLibraryRepository(mode: .populated)
        case "saved-loop-retry":
            print("[LoopLab UI Test] Saved-loop detail fixture mode: fail once")
            return UITestLoopLibraryRepository(mode: .savedLoopFailOnce)
        default:
            print("[LoopLab UI Test] Library fixture mode: empty")
            return EmptyLoopLibraryRepository()
        }
    }
}

@MainActor
private final class UITestLoopLibraryRepository: LoopLibraryRepository {
    enum Mode: Equatable {
        case populated
        case failOnce
        case savedLoopFailOnce
    }

    private enum FixtureError: Error {
        case unavailable
    }

    private let mode: Mode
    private var hasFailed = false

    init(mode: Mode) {
        self.mode = mode
    }

    func loadRecentLoops() async throws -> [LoopSummary] {
        if mode == .failOnce && !hasFailed {
            hasFailed = true
            throw FixtureError.unavailable
        }

        return [
            LoopSummary(
                id: UITestDependencies.populatedLoopID,
                title: "First Loop",
                kitName: "Afro Groove",
                duration: 20,
                createdAt: Date(timeIntervalSince1970: 1_796_000_000)
            )
        ]
    }

    func loadLoop(id: UUID) async throws -> LoopSummary? {
        if mode == .savedLoopFailOnce && !hasFailed {
            hasFailed = true
            throw FixtureError.unavailable
        }

        let loops = try await loadRecentLoops()
        return loops.first { $0.id == id }
    }
}
#endif
