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

    @discardableResult
    func finishSession(id sessionID: UUID) -> JamSession? {
        guard let session = currentSession, session.id == sessionID else {
            return nil
        }

        currentSession = nil
        return session
    }

    @discardableResult
    func selectKit(_ kit: SoundKit, for sessionID: UUID) -> Bool {
        guard var session = currentSession, session.id == sessionID else {
            return false
        }
        guard session.selectedKit != kit else {
            return false
        }

        session.selectedKit = kit
        currentSession = session
        return true
    }
}
