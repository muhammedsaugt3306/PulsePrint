import Foundation
import LoopLabCore
import Observation

@MainActor
@Observable
final class RemixViewModel {
    let sourceLoopID: UUID
    let remixID: UUID

    private let repository: any LoopLibraryRepository
    private let remixer = CompositionRemixer()
    private var hasAttemptedLoad = false
    private var loadGeneration = 0

    private(set) var sourceRecord: SavedLoopRecord?
    private(set) var isLoading = true
    private(set) var isUnavailable = false
    private(set) var errorMessage: String?
    private(set) var selectedFeel: GrooveRemixFeel = .original

    init(
        sourceLoopID: UUID,
        remixID: UUID,
        repository: any LoopLibraryRepository
    ) {
        self.sourceLoopID = sourceLoopID
        self.remixID = remixID
        self.repository = repository
    }

    var isModified: Bool {
        selectedFeel != .original
    }

    var draftComposition: Composition? {
        guard let sourceRecord else { return nil }
        return remixer.remix(
            sourceRecord.composition,
            feel: selectedFeel
        )
    }

    var previewRecord: SavedLoopRecord? {
        guard let sourceRecord,
              let draftComposition else {
            return nil
        }

        return SavedLoopRecord(
            id: remixID,
            title: sourceRecord.title,
            selectedKit: sourceRecord.selectedKit,
            composition: draftComposition,
            createdAt: sourceRecord.createdAt,
            savedAt: sourceRecord.savedAt
        )
    }

    func select(_ feel: GrooveRemixFeel) {
        selectedFeel = feel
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
        sourceRecord = nil

        do {
            let loaded = try await repository.loadSavedLoop(id: sourceLoopID)
            guard requestGeneration == loadGeneration else { return }
            guard !Task.isCancelled else {
                hasAttemptedLoad = false
                isLoading = false
                return
            }
            sourceRecord = loaded
            isUnavailable = loaded == nil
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
            errorMessage = "This loop couldn't be prepared for remixing. Try again."
        }

        guard requestGeneration == loadGeneration else { return }
        isLoading = false
    }
}
