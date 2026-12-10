import Foundation
import Observation

enum AppRoute: Hashable {
    case soundKit(sessionID: UUID)
    case readiness(sessionID: UUID)
    case savedLoop(loopID: UUID)
    case controlGuide
    case settings
}

@MainActor
@Observable
final class AppCoordinator {
    var path: [AppRoute] = []

    let homeViewModel: HomeViewModel
    let sessionStore: JamSessionStore

    init(repository: (any LoopLibraryRepository)? = nil) {
        let libraryRepository = repository ?? EmptyLoopLibraryRepository()
        homeViewModel = HomeViewModel(repository: libraryRepository)
        sessionStore = JamSessionStore()
    }

    func beginNewJam() {
        if let currentSession = sessionStore.currentSession,
           path.last == .soundKit(sessionID: currentSession.id) {
            return
        }

        let session = sessionStore.beginNewJam()
        path.append(.soundKit(sessionID: session.id))
    }

    @discardableResult
    func continueToReadiness(sessionID: UUID) -> Bool {
        guard let session = sessionStore.currentSession,
              session.id == sessionID,
              session.selectedKit != nil,
              path.last == .soundKit(sessionID: sessionID) else {
            return false
        }

        path.append(.readiness(sessionID: sessionID))
        return true
    }

    func openSavedLoop(id: UUID) {
        path.append(.savedLoop(loopID: id))
    }

    func openControlGuide() {
        path.append(.controlGuide)
    }

    func openSettings() {
        path.append(.settings)
    }
}
