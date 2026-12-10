import Foundation
import Observation

enum SoundKit: String, Equatable, Sendable {
    case afroGroove = "Afro Groove"
}

struct JamSession: Identifiable, Equatable, Sendable {
    let id: UUID
    let createdAt: Date
    var selectedKit: SoundKit?
}

@MainActor
@Observable
final class JamSessionStore {
    private(set) var currentSession: JamSession?

    @discardableResult
    func beginNewJam() -> JamSession {
        let session = JamSession(
            id: UUID(),
            createdAt: Date(),
            selectedKit: nil
        )
        currentSession = session
        return session
    }
}
