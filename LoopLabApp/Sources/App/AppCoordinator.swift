import Foundation
import Observation

enum AppRoute: Hashable {
    case soundKit(sessionID: UUID)
    case readiness(sessionID: UUID)
    case liveJam(sessionID: UUID)
    case savedLoop(loopID: UUID)
    case controlGuide
    case settings
}

@MainActor
@Observable
final class AppCoordinator {
    var path: [AppRoute] = []

    let libraryRepository: any LoopLibraryRepository
    let homeViewModel: HomeViewModel
    let sessionStore: JamSessionStore
    let readinessStore: ReadinessStore
    let soundKitPreviewController: SoundKitPreviewController

    init(
        repository: (any LoopLibraryRepository)? = nil,
        readinessState: ReadinessPresentationState = .integrationPending,
        previewController: SoundKitPreviewController? = nil
    ) {
        let libraryRepository = repository ?? EmptyLoopLibraryRepository()
        self.libraryRepository = libraryRepository
        homeViewModel = HomeViewModel(repository: libraryRepository)
        sessionStore = JamSessionStore()
        readinessStore = ReadinessStore(initialState: readinessState)
        soundKitPreviewController = previewController ?? SoundKitPreviewController()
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

    @discardableResult
    func continueToLiveJam(sessionID: UUID) -> Bool {
        guard let session = sessionStore.currentSession,
              session.id == sessionID,
              session.selectedKit != nil,
              path.last == .readiness(sessionID: sessionID),
              readinessStore.state.canContinue else {
            return false
        }

        path.append(.liveJam(sessionID: sessionID))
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
