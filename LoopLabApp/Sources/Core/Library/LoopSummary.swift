import Foundation

struct LoopSummary: Identifiable, Equatable, Sendable {
    let id: UUID
    let title: String
    let kitName: String
    let duration: TimeInterval
    let createdAt: Date

    var formattedDuration: String {
        let totalSeconds = max(Int(duration.rounded()), 0)
        return String(format: "%d:%02d", totalSeconds / 60, totalSeconds % 60)
    }

    var accessibilityDescription: String {
        let date = createdAt.formatted(date: .abbreviated, time: .omitted)
        return "\(title), \(kitName), \(formattedDuration), created \(date)"
    }
}
