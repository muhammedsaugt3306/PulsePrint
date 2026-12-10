import Foundation

@MainActor
protocol LoopLibraryRepository {
    func loadRecentLoops() async throws -> [LoopSummary]
    func loadLoop(id: UUID) async throws -> LoopSummary?
}

@MainActor
extension LoopLibraryRepository {
    /// Default lookup keeps the route ID-based; persistent repositories can override this with an indexed lookup.
    func loadLoop(id: UUID) async throws -> LoopSummary? {
        let loops = try await loadRecentLoops()
        return loops.first { $0.id == id }
    }
}

/// M07 will replace this with the versioned local persistence implementation.
/// Until then, an empty library is honest and does not fabricate demo content.
@MainActor
struct EmptyLoopLibraryRepository: LoopLibraryRepository {
    func loadRecentLoops() async throws -> [LoopSummary] {
        []
    }
}
