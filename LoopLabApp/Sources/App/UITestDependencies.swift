#if DEBUG
import Foundation

/// Deterministic local repositories used only by XCUITest launch settings.
/// This entire file is excluded from Release builds.
@MainActor
enum UITestDependencies {
    static let populatedLoopID = UUID(
        uuidString: "A17E2B8C-3D41-4E67-9A12-6C5D4F3B2A10"
    )!

    static func makeLoopLibraryRepository(
        arguments: [String],
        environment: [String: String]
    ) -> any LoopLibraryRepository {
        let argumentMode: String? = {
            guard let index = arguments.firstIndex(of: "-LOOPLAB_UI_TEST_MODE"),
                  arguments.indices.contains(index + 1) else {
                return nil
            }
            return arguments[index + 1]
        }()

        let requestedMode = environment["LOOPLAB_UI_TEST_MODE"]
            ?? argumentMode
            ?? UserDefaults.standard.string(forKey: "LOOPLAB_UI_TEST_MODE")

        if requestedMode == "retry" || arguments.contains("-ui-testing-retry") {
            print("[LoopLab UI Test] Library fixture mode: retry")
            return UITestLoopLibraryRepository(mode: .failOnce)
        }

        if requestedMode == "populated" || arguments.contains("-ui-testing-populated") {
            print("[LoopLab UI Test] Library fixture mode: populated")
            return UITestLoopLibraryRepository(mode: .populated)
        }

        print("[LoopLab UI Test] Library fixture mode: empty")
        return EmptyLoopLibraryRepository()
    }
}

@MainActor
private final class UITestLoopLibraryRepository: LoopLibraryRepository {
    enum Mode: Equatable {
        case populated
        case failOnce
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
}
#endif
