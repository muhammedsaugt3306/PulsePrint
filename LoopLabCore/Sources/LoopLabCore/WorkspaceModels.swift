import Foundation

/// Identity and creation time for one in-progress creative session.
public struct JamSession: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let createdAt: Date

    public init(id: UUID = UUID(), createdAt: Date = .now) {
        self.id = id
        self.createdAt = createdAt
    }
}

/// Lightweight metadata used by Home to display a locally saved loop.
/// Audio and artwork remain owned by the persistence/export layer.
public struct SavedLoopSummary: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let title: String
    public let kitName: String
    public let durationSeconds: Int
    public let createdAt: Date

    public init(
        id: UUID = UUID(),
        title: String,
        kitName: String,
        durationSeconds: Int,
        createdAt: Date
    ) {
        self.id = id
        self.title = title
        self.kitName = kitName
        self.durationSeconds = max(durationSeconds, 0)
        self.createdAt = createdAt
    }

    public var formattedDuration: String {
        let minutes = durationSeconds / 60
        let seconds = durationSeconds % 60
        return "\(minutes):" + String(format: "%02d", seconds)
    }
}
