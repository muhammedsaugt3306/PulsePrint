import Foundation
import Observation

@MainActor
@Observable
final class SavedLoopViewModel {
    let loopID: UUID

    private let repository: any LoopLibraryRepository
    private var hasAttemptedLoad = false
    private var loadGeneration = 0

    private(set) var record: SavedLoopRecord?
    private(set) var isLoading = true
    private(set) var isUnavailable = false
    private(set) var errorMessage: String?

    var loop: LoopSummary? {
        record?.summary
    }

    init(loopID: UUID, repository: any LoopLibraryRepository) {
        self.loopID = loopID
        self.repository = repository
    }

    func loadIfNeeded() async {
        guard !hasAttemptedLoad else { return }
        await load()
    }

    func retry() async {
        await load()
    }

    func cancelPendingLoad() {
        guard isLoading else { return }
        loadGeneration += 1
        hasAttemptedLoad = false
        isLoading = false
    }

    private func load() async {
        loadGeneration += 1
        let requestGeneration = loadGeneration
        hasAttemptedLoad = true
        isLoading = true
        isUnavailable = false
        errorMessage = nil
        record = nil

        do {
            let loadedRecord = try await repository.loadSavedLoop(id: loopID)
            guard requestGeneration == loadGeneration else { return }
            guard !Task.isCancelled else {
                hasAttemptedLoad = false
                isLoading = false
                return
            }
            record = loadedRecord
            isUnavailable = loadedRecord == nil
        } catch is CancellationError {
            guard requestGeneration == loadGeneration else { return }
            hasAttemptedLoad = false
        } catch {
            guard requestGeneration == loadGeneration else { return }
            guard !Task.isCancelled else {
                hasAttemptedLoad = false
                isLoading = false
                return
            }
            errorMessage = "This loop couldn't be loaded. Try again."
        }

        guard requestGeneration == loadGeneration else { return }
        isLoading = false
    }
}
