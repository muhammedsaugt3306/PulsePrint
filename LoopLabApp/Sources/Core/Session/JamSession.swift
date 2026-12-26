import Foundation
import LoopLabCore
import Observation

enum SoundKit: String, Equatable, Sendable {
    case afroGroove = "Afro Groove"

    var paletteID: SoundPaletteID {
        switch self {
        case .afroGroove: return .afroGroove
        }
    }
}

struct JamSession: Identifiable, Equatable, Sendable {
    let id: UUID
    let createdAt: Date
    var selectedKit: SoundKit?
    var selectedProfile: AfroGrooveProfile?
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
            selectedKit: nil,
            selectedProfile: nil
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
        session.selectedProfile = .bounce
        currentSession = session
        return true
    }

    @discardableResult
    func selectProfile(_ profile: AfroGrooveProfile, for sessionID: UUID) -> Bool {
        guard var session = currentSession,
              session.id == sessionID,
              session.selectedKit == .afroGroove else {
            return false
        }
        guard session.selectedProfile != profile else {
            return false
        }

        session.selectedProfile = profile
        currentSession = session
        return true
    }
}
