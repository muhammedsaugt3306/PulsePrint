import Foundation
import Observation

@MainActor
@Observable
final class HomeViewModel {
    private let repository: any LoopLibraryRepository

    #if DEBUG
    var debugRepositoryType: String {
        String(describing: type(of: repository))
    }
    #endif

    private(set) var loops: [LoopSummary] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    private var hasAttemptedInitialLoad = false
    private var loadGeneration = 0

    init(repository: any LoopLibraryRepository) {
        self.repository = repository
    }

    func loadIfNeeded() async {
        guard !hasAttemptedInitialLoad else { return }
        await load()
    }

    func retry() async {
        await load()
    }

    private func load() async {
        loadGeneration += 1
        let requestGeneration = loadGeneration
        hasAttemptedInitialLoad = true
        isLoading = true
        errorMessage = nil

        do {
            let loadedLoops = try await repository.loadRecentLoops()
            guard requestGeneration == loadGeneration else { return }
            loops = loadedLoops.sorted { $0.createdAt > $1.createdAt }
        } catch is CancellationError {
            guard requestGeneration == loadGeneration else { return }
            hasAttemptedInitialLoad = false
            isLoading = false
            return
        } catch {
            guard requestGeneration == loadGeneration else { return }
            // Keep the last successful snapshot visible if a refresh fails.
            errorMessage = "Your loops couldn't be loaded. Try again."
        }

        guard requestGeneration == loadGeneration else { return }
        isLoading = false
    }
}
