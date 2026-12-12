import Foundation

@MainActor
protocol LoopLibraryRepository {
    func loadRecentLoops() async throws -> [LoopSummary]
    func loadLoop(id: UUID) async throws -> LoopSummary?
    func loadSavedLoop(id: UUID) async throws -> SavedLoopRecord?
    func save(_ loop: SavedLoopRecord) async throws
}

enum LoopLibraryRepositoryError: Error, Equatable {
    case readOnly
}

@MainActor
extension LoopLibraryRepository {
    /// Default lookup keeps the route ID-based; persistent repositories can override this with an indexed lookup.
    func loadLoop(id: UUID) async throws -> LoopSummary? {
        let loops = try await loadRecentLoops()
        return loops.first { $0.id == id }
    }

    func loadSavedLoop(id: UUID) async throws -> SavedLoopRecord? {
        nil
    }

    func save(_ loop: SavedLoopRecord) async throws {
        throw LoopLibraryRepositoryError.readOnly
    }
}

/// Honest empty/read-only repository retained for deterministic fixtures and bounded tests.
/// Normal app wiring can switch to LocalLoopLibraryRepository only after its M07.1 gate passes.
@MainActor
struct EmptyLoopLibraryRepository: LoopLibraryRepository {
    func loadRecentLoops() async throws -> [LoopSummary] {
        []
    }
}
