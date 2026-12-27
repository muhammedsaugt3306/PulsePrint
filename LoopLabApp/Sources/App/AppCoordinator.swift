import Foundation
import LoopLabCore
import Observation

enum AppRoute: Hashable {
    case soundKit(sessionID: UUID)
    case readiness(sessionID: UUID)
    case liveJam(sessionID: UUID, mode: LiveJamMode)
    case jamResult(resultID: UUID)
    case savedLoop(loopID: UUID)
    case remix(sourceLoopID: UUID, remixID: UUID)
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
    let audioEngineOwner: LoopAudioEngineOwner
    let soundKitPreviewController: SoundKitPreviewController
    let liveJamAudioController: LiveJamAudioController
    let savedLoopReplayController: SavedLoopReplayController
    let savedLoopAudioExporter: any SavedLoopAudioExporting
    let jamResultStore: JamResultStore
    let sensingService: SmartSpectraSensingService

    @ObservationIgnored
    private let cameraPermissionService: any CameraPermissionProviding
    @ObservationIgnored
    private let sensingAuthenticationProvider: () -> SmartSpectraAuthentication
    @ObservationIgnored
    private let localPresageCredentials: any LocalPresageCredentialStoring

    init(
        repository: (any LoopLibraryRepository)? = nil,
        readinessState: ReadinessPresentationState = .integrationPending,
        audioEngineOwner: LoopAudioEngineOwner? = nil,
        previewController: SoundKitPreviewController? = nil,
        liveJamAudioController: LiveJamAudioController? = nil,
        savedLoopAudioExporter: (any SavedLoopAudioExporting)? = nil,
        sensingService: SmartSpectraSensingService? = nil,
        cameraPermissionService: (any CameraPermissionProviding)? = nil,
        sensingAuthenticationProvider: (() -> SmartSpectraAuthentication)? = nil,
        localPresageCredentials: (any LocalPresageCredentialStoring)? = nil
    ) {
        let libraryRepository = repository ?? EmptyLoopLibraryRepository()
        self.libraryRepository = libraryRepository
        homeViewModel = HomeViewModel(repository: libraryRepository)
        sessionStore = JamSessionStore()
        readinessStore = ReadinessStore(initialState: readinessState)

        let sharedAudioOwner = audioEngineOwner ?? LoopAudioEngineOwner()
        self.audioEngineOwner = sharedAudioOwner
        soundKitPreviewController = previewController
            ?? SoundKitPreviewController(playback: sharedAudioOwner)
        self.liveJamAudioController = liveJamAudioController
            ?? LiveJamAudioController(playback: sharedAudioOwner)
        savedLoopReplayController = SavedLoopReplayController(
            playback: sharedAudioOwner
        )
        self.savedLoopAudioExporter = savedLoopAudioExporter
            ?? CompositionAudioExportService()
        jamResultStore = JamResultStore()
        self.sensingService = sensingService ?? SmartSpectraSensingService()
        self.cameraPermissionService =
            cameraPermissionService ?? SystemCameraPermissionService()
        let credentialStore = localPresageCredentials ?? PresageKeychainStore()
        self.localPresageCredentials = credentialStore
        self.sensingAuthenticationProvider = sensingAuthenticationProvider ?? {
            SmartSpectraRuntimeConfiguration.resolve(
                localAPIKey: try? credentialStore.load()
            ).authentication
        }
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
    func enableSensing(sessionID: UUID) async -> Bool {
        guard let session = sessionStore.currentSession,
              session.id == sessionID,
              session.selectedKit != nil,
              path.last == .readiness(sessionID: sessionID) else {
            return false
        }

        if readinessStore.state.usesUITestFixture {
            return readinessStore.state.canContinue
        }

        return await startProductionSensing()
    }

    @discardableResult
    func restartSensingInLiveJam(sessionID: UUID) async -> Bool {
        guard let session = sessionStore.currentSession,
              session.id == sessionID,
              session.selectedKit != nil,
              path.last == .liveJam(sessionID: sessionID, mode: .sensing),
              !readinessStore.state.usesUITestFixture else {
            return false
        }

        return await startProductionSensing()
    }

    /// Called only on explicit camera activation, never at launch or for
    /// touch-only sessions. Valid OAuth and developer builds keep their path.
    func shouldPromptForPresageCredential() -> Bool {
        guard !readinessStore.state.usesUITestFixture else { return false }
        switch sensingAuthenticationProvider() {
        case .missingCredential: return true
        case .apiKey:
            return readinessStore.state.sensing == .failed(.authenticationFailed)
        case .oauth, .configurationFailed: return false
        }
    }

    var hasLocalPresageCredential: Bool {
        (try? localPresageCredentials.load()) != nil
    }

    @discardableResult
    func saveLocalPresageCredential(_ value: String) -> Bool {
        guard !sensingService.isCaptureActive else { return false }
        do {
            try localPresageCredentials.save(value)
            return true
        } catch {
            return false
        }
    }

    @discardableResult
    func removeLocalPresageCredential() -> Bool {
        guard !sensingService.isCaptureActive else { return false }
        do {
            try localPresageCredentials.remove()
            sensingService.clearRetainedCredentialIfInactive()
            return true
        } catch {
            return false
        }
    }

    private func startProductionSensing() async -> Bool {
        let authentication = sensingAuthenticationProvider()
        switch authentication {
        case .missingCredential:
            readinessStore.setSensing(.failed(.missingCredential))
            return false
        case .configurationFailed:
            readinessStore.setSensing(.failed(.configurationFailed))
            return false
        case .oauth, .apiKey:
            break
        }

        let cameraState = cameraPermissionService.authorizationState()
        let resolvedCameraState: CameraAuthorizationState
        if cameraState == .notDetermined {
            readinessStore.setCameraAccess(.requesting)
            resolvedCameraState = await cameraPermissionService.requestAuthorization()
        } else {
            resolvedCameraState = cameraState
        }

        switch resolvedCameraState {
        case .authorized:
            readinessStore.setCameraAccess(.authorized)
        case .denied:
            readinessStore.setCameraAccess(.denied)
            readinessStore.setSensing(.notConnected)
            return false
        case .restricted:
            readinessStore.setCameraAccess(.restricted)
            readinessStore.setSensing(.notConnected)
            return false
        case .notDetermined:
            readinessStore.setCameraAccess(.notStarted)
            readinessStore.setSensing(.notConnected)
            return false
        }

        if sensingService.phase == .running, sensingService.isCaptureActive {
            readinessStore.setSensing(.ready)
            return true
        }

        if sensingService.phase == .failed {
            await sensingService.stop()
        }

        readinessStore.setSensing(.starting)
        let started = await sensingService.start(authentication: authentication)

        if started, sensingService.phase == .running {
            readinessStore.setSensing(.ready)
            return true
        }

        // A background/route stop can intentionally cancel an in-flight start.
        // Preserve that clean stopped state instead of inventing an unknown failure
        // when the original async start call eventually returns.
        if sensingService.phase == .configured, sensingService.lastFailure == nil {
            readinessStore.setSensing(.notConnected)
            return false
        }

        readinessStore.setSensing(
            .failed(sensingService.lastFailure?.code ?? .unknown)
        )
        return false
    }

    func stopSensing(resetReadiness: Bool = false) async {
        await sensingService.stop()
        if resetReadiness {
            readinessStore.resetProductionState()
        }
    }

    func markSensingStopped() {
        readinessStore.resetProductionState()
    }

    func refreshCameraAuthorizationState() {
        guard !readinessStore.state.usesUITestFixture else { return }

        switch cameraPermissionService.authorizationState() {
        case .notDetermined:
            if readinessStore.state.cameraAccess != .requesting {
                readinessStore.setCameraAccess(.notStarted)
            }
        case .authorized:
            readinessStore.setCameraAccess(.authorized)
        case .denied:
            readinessStore.setCameraAccess(.denied)
        case .restricted:
            readinessStore.setCameraAccess(.restricted)
        }
    }

    @discardableResult
    func continueToLiveJam(sessionID: UUID) -> Bool {
        let canEnterSensingJam = ReadinessEntryPolicy.canEnterSensingJam(
            state: readinessStore.state,
            sensingPhase: sensingService.phase,
            isCaptureActive: sensingService.isCaptureActive
        )
        guard let session = sessionStore.currentSession,
              session.id == sessionID,
              session.selectedKit != nil,
              path.last == .readiness(sessionID: sessionID),
              canEnterSensingJam else {
            return false
        }

        path.append(.liveJam(sessionID: sessionID, mode: .sensing))
        return true
    }

    @discardableResult
    func continueToTouchOnlyLiveJam(sessionID: UUID) -> Bool {
        guard let session = sessionStore.currentSession,
              session.id == sessionID,
              session.selectedKit != nil,
              path.last == .readiness(sessionID: sessionID) else {
            return false
        }

        Task { [weak self] in
            guard let self else { return }
            await self.stopSensing()
        }
        path.append(.liveJam(sessionID: sessionID, mode: .touchOnly))
        return true
    }

    @discardableResult
    func finishLiveJam(sessionID: UUID, mode: LiveJamMode) -> Bool {
        guard let session = sessionStore.currentSession,
              session.id == sessionID,
              let selectedKit = session.selectedKit,
              path.last == .liveJam(sessionID: sessionID, mode: mode),
              liveJamAudioController.activeSessionID == sessionID,
              let composition = liveJamAudioController.activeComposition,
              liveJamAudioController.state == .playing
                || liveJamAudioController.state == .paused else {
            return false
        }

        let snapshot = FinishedJamSnapshot(
            id: UUID(),
            sessionID: sessionID,
            selectedKit: selectedKit,
            composition: composition,
            mode: mode,
            sessionCreatedAt: session.createdAt,
            finishedAt: Date()
        )

        liveJamAudioController.stop()
        if mode == .sensing {
            Task { [weak self] in
                guard let self else { return }
                await self.stopSensing(resetReadiness: true)
            }
        }
        guard sessionStore.finishSession(id: sessionID) != nil else {
            return false
        }
        jamResultStore.store(snapshot)

        path = [.jamResult(resultID: snapshot.id)]
        return true
    }

    @discardableResult
    func saveJamResult(resultID: UUID) async -> Bool {
        guard path.last == .jamResult(resultID: resultID),
              let result = jamResultStore.result(id: resultID),
              jamResultStore.beginSaving(id: resultID) else {
            return false
        }

        let record = SavedLoopRecord(
            id: result.id,
            title: SavedLoopRecord.generatedTitle(
                for: result.id,
                avoiding: Set(homeViewModel.loops.map(\.title))
            ),
            selectedKit: result.selectedKit,
            composition: result.composition,
            createdAt: result.sessionCreatedAt,
            savedAt: Date()
        )

        do {
            try await libraryRepository.save(record)
        } catch {
            guard path.last == .jamResult(resultID: resultID),
                  jamResultStore.result(id: resultID) == result else {
                return false
            }
            _ = jamResultStore.markSaveFailed(resultID: resultID)
            return false
        }

        guard path.last == .jamResult(resultID: resultID),
              jamResultStore.result(id: resultID) == result else {
            await homeViewModel.refresh()
            return true
        }

        _ = jamResultStore.markSaved(
            resultID: resultID,
            loopID: record.id
        )
        await homeViewModel.refresh()
        return true
    }

    func doneWithJamResult(resultID: UUID) {
        guard path.last == .jamResult(resultID: resultID),
              jamResultStore.saveState(id: resultID) != .saving else {
            return
        }

        jamResultStore.discard(id: resultID)
        path.removeAll()
    }

    func openSavedLoop(id: UUID) {
        path.append(.savedLoop(loopID: id))
    }

    @discardableResult
    func openRemix(sourceLoopID: UUID) -> Bool {
        guard path.last == .savedLoop(loopID: sourceLoopID) else {
            return false
        }

        if savedLoopReplayController.activeLoopID == sourceLoopID {
            savedLoopReplayController.stop()
        }

        path.append(
            .remix(
                sourceLoopID: sourceLoopID,
                remixID: UUID()
            )
        )
        return true
    }

    @discardableResult
    func saveRemix(
        source: SavedLoopRecord,
        remixID: UUID,
        feel: GrooveRemixFeel
    ) async -> Bool {
        guard path.last == .remix(
            sourceLoopID: source.id,
            remixID: remixID
        ) else {
            return false
        }

        if savedLoopReplayController.activeLoopID == remixID {
            savedLoopReplayController.stop()
        }

        let record: SavedLoopRecord
        do {
            record = try SavedLoopRemixBuilder().makeRemix(
                source: source,
                remixID: remixID,
                feel: feel,
                createdAt: Date()
            )
            try await libraryRepository.save(record)
        } catch {
            return false
        }

        await homeViewModel.refresh()

        if path.last == .remix(
            sourceLoopID: source.id,
            remixID: remixID
        ) {
            path[path.count - 1] = .savedLoop(loopID: record.id)
        }
        return true
    }

    @discardableResult
    func deleteSavedLoop(loopID: UUID) async -> Bool {
        guard path.last == .savedLoop(loopID: loopID) else {
            return false
        }

        if savedLoopReplayController.activeLoopID == loopID {
            savedLoopReplayController.stop()
        }

        do {
            try await libraryRepository.deleteLoop(id: loopID)
        } catch {
            return false
        }

        await homeViewModel.refresh()

        if path.last == .savedLoop(loopID: loopID) {
            path.removeLast()
        }
        return true
    }

    @discardableResult
    func deleteAllSavedLoops() async -> Bool {
        guard path == [.settings] else {
            return false
        }

        do {
            try await libraryRepository.deleteAllLoops()
        } catch {
            return false
        }

        await homeViewModel.refresh()
        return true
    }

    func openControlGuide() {
        path.append(.controlGuide)
    }

    func openSettings() {
        path.append(.settings)
    }
}
