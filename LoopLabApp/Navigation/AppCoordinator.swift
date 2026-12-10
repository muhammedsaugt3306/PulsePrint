import Foundation
import Observation
import LoopLabCore

@MainActor
@Observable
final class AppCoordinator {
    var path: [AppRoute] = []
    private(set) var isStartingJam = false

    private let sessionStore: JamSessionStore
    private var startTask: Task<Void, Never>?

    init(sessionStore: JamSessionStore) {
        self.sessionStore = sessionStore
    }

    func startNewJam() {
        guard !isStartingJam else { return }
        guard !path.contains(where: \.isJamSetupRoute) else { return }

        isStartingJam = true
        startTask = Task { [weak self] in
            guard let self else { return }
            let session = await sessionStore.startNewSession()
            guard !Task.isCancelled else {
                await sessionStore.clearCurrentSession(matching: session.id)
                isStartingJam = false
                startTask = nil
                return
            }
            path.append(.soundKit(sessionID: session.id))
            isStartingJam = false
            startTask = nil
        }
    }

    func openSavedLoop(_ loopID: UUID) {
        path.append(.savedLoop(loopID: loopID))
    }

    func openSettings() {
        path.append(.settings)
    }

    func openControlGuide() {
        path.append(.controlGuide)
    }

    func cancelPendingNavigation() {
        startTask?.cancel()
        startTask = nil
        isStartingJam = false
    }
}
