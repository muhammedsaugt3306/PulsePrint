/// Read-only access to lightweight local loop metadata.
/// Implementations must not require Presage authentication or network access.
public protocol LoopLibraryRepository: Sendable {
    func loadSummaries() async throws -> [SavedLoopSummary]
}

/// Honest M02 implementation while persistence is scheduled for M07.
/// It returns an empty local library; it does not invent demo recordings.
public struct EmptyLoopLibraryRepository: LoopLibraryRepository {
    public init() {}

    public func loadSummaries() async throws -> [SavedLoopSummary] {
        []
    }
}

public enum LoopLibraryError: Error, Equatable, Sendable {
    case unavailable
}
