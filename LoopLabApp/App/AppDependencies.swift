import Foundation
import LoopLabCore

/// Composition root for app-owned services and presentation models.
/// Hardware owners will be added here in their dedicated milestones.
@MainActor
final class AppDependencies {
    let coordinator: AppCoordinator
    let homeViewModel: HomeViewModel

    init(libraryRepository: any LoopLibraryRepository) {
        coordinator = AppCoordinator(sessionStore: JamSessionStore())
        homeViewModel = HomeViewModel(repository: libraryRepository)
    }

    static func make() -> AppDependencies {
        #if DEBUG
        let arguments = Set(ProcessInfo.processInfo.arguments)
        if arguments.contains("--ui-testing") {
            let scenario: DebugLoopLibraryRepository.Scenario
            if arguments.contains("--library-fail-once") {
                scenario = .failOnce
            } else if arguments.contains("--library-fail-after-first-load") {
                scenario = .failAfterFirstLoad
            } else if arguments.contains("--library-populated") {
                scenario = .populated
            } else {
                scenario = .empty
            }
            return AppDependencies(libraryRepository: DebugLoopLibraryRepository(scenario: scenario))
        }
        #endif

        return AppDependencies(libraryRepository: EmptyLoopLibraryRepository())
    }
}

#if DEBUG
/// Test-only data source. It is excluded from Release builds and activated
/// only by explicit UI-test launch arguments.
private actor DebugLoopLibraryRepository: LoopLibraryRepository {
    enum Scenario: Sendable {
        case empty
        case populated
        case failOnce
        case failAfterFirstLoad
    }

    private let scenario: Scenario
    private var loadCount = 0

    init(scenario: Scenario) {
        self.scenario = scenario
    }

    func loadSummaries() async throws -> [SavedLoopSummary] {
        loadCount += 1

        switch scenario {
        case .empty:
            return []
        case .populated:
            return Self.fixtureLoops
        case .failOnce where loadCount == 1:
            throw LoopLibraryError.unavailable
        case .failAfterFirstLoad where loadCount > 1:
            throw LoopLibraryError.unavailable
        case .failOnce, .failAfterFirstLoad:
            return Self.fixtureLoops
        }
    }

    private static let fixtureLoops = [
        SavedLoopSummary(
            id: UUID(uuidString: "7A7F2B14-0F6A-4B2C-9F8A-1C2D3E4F5A60")!,
            title: "Evening Groove",
            kitName: "Afro Groove",
            durationSeconds: 20,
            createdAt: Date(timeIntervalSince1970: 1_765_000_000)
        )
    ]
}
#endif
