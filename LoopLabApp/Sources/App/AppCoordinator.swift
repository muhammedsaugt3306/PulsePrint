import Foundation
import Observation

enum AppRoute: Hashable {
    case soundKit(sessionID: UUID)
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

    func openSavedLoop(id: UUID) {
        // Opening a saved loop is a local viewing route. It must not start sensing.
        path.append(.savedLoop(loopID: id))
    }

    func openControlGuide() {
        path.append(.controlGuide)
    }

    func openSettings() {
        path.append(.settings)
    }
}
