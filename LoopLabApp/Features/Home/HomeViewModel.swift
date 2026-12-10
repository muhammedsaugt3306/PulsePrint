import Foundation
import Observation
import LoopLabCore

@MainActor
@Observable
final class HomeViewModel {
    private(set) var loops: [SavedLoopSummary] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    private let repository: any LoopLibraryRepository
    private var hasAttemptedInitialLoad = false
    private var requestGeneration: UInt64 = 0

    init(repository: any LoopLibraryRepository) {
        self.repository = repository
    }

    func loadIfNeeded() async {
        guard !hasAttemptedInitialLoad, !isLoading else { return }
        hasAttemptedInitialLoad = true
        await load()
    }

    func retry() async {
        await load(force: true)
    }

    private func load(force: Bool = false) async {
        guard force || !isLoading else { return }

        requestGeneration &+= 1
        let generation = requestGeneration
        isLoading = true
        errorMessage = nil

        do {
            let summaries = try await repository.loadSummaries()
            guard generation == requestGeneration else { return }
            guard !Task.isCancelled else {
                isLoading = false
                hasAttemptedInitialLoad = false
                return
            }

            loops = summaries.sorted { $0.createdAt > $1.createdAt }
        } catch is CancellationError {
            guard generation == requestGeneration else { return }
            isLoading = false
            hasAttemptedInitialLoad = false
        } catch {
            guard generation == requestGeneration else { return }
            guard !Task.isCancelled else {
                isLoading = false
                return
            }

            // Preserve any previously visible snapshot when a refresh fails.
            errorMessage = "Your loops couldn't be loaded."
        }

        if generation == requestGeneration {
            isLoading = false
        }
    }
}
