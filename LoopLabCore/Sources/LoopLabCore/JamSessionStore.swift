import Foundation

/// The single owner of the current in-progress jam session.
public actor JamSessionStore {
    private var current: JamSession?

    public init() {}

    @discardableResult
    public func startNewSession(at date: Date = .now) -> JamSession {
        let session = JamSession(createdAt: date)
        current = session
        return session
    }

    public func currentSession() -> JamSession? {
        current
    }

    /// A stale route may only clear the session it originally owned.
    public func clearCurrentSession(matching sessionID: UUID) {
        guard current?.id == sessionID else { return }
        current = nil
    }
}
