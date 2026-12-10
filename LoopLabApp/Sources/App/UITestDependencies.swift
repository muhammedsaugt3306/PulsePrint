#if DEBUG
import Foundation

/// Deterministic local repositories used only by XCUITest launch arguments.
/// This entire file is excluded from Release builds.
@MainActor
enum UITestDependencies {
    static let populatedLoopID = UUID(
        uuidString: "A17E2B8C-3D41-4E67-9A12-6C5D4F3B2A10"
    )!

    static func makeLoopLibraryRepository(
        arguments: [String]
    ) -> any LoopLibraryRepository {
        if arguments.contains("-ui-testing-retry") {
            return UITestLoopLibraryRepository(mode: .failOnce)
        }

        if arguments.contains("-ui-testing-populated") {
            return UITestLoopLibraryRepository(mode: .populated)
        }

        return EmptyLoopLibraryRepository()
    }
}

@MainActor
private final class UITestLoopLibraryRepository: LoopLibraryRepository {
    enum Mode {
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
