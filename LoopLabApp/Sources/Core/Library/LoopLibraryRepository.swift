import Foundation

@MainActor
protocol LoopLibraryRepository {
    func loadRecentLoops() async throws -> [LoopSummary]
}

/// M07 will replace this with the versioned local persistence implementation.
/// Until then, an empty library is honest and does not fabricate demo content.
@MainActor
struct EmptyLoopLibraryRepository: LoopLibraryRepository {
    func loadRecentLoops() async throws -> [LoopSummary] {
        []
    }
}
