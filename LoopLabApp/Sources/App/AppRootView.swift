import SwiftUI

struct AppRootView: View {
    @Bindable var coordinator: AppCoordinator
    @State private var credentialRequest: CredentialRequest?
    @State private var pendingActivation: CredentialRequest?

    private enum CredentialRequest: Identifiable {
        case readiness(UUID)
        case liveJam(UUID)
        var id: String {
            switch self {
            case .readiness(let id): return "readiness-\(id)"
            case .liveJam(let id): return "jam-\(id)"
            }
        }
    }

    private func requestSensing(_ request: CredentialRequest) async -> Bool {
        if coordinator.shouldPromptForPresageCredential() {
            credentialRequest = request
            return false
        }
        return await activateSensing(request)
    }

    private func activateSensing(_ request: CredentialRequest) async -> Bool {
        switch request {
        case .readiness(let id):
            return await coordinator.enableSensing(sessionID: id)
        case .liveJam(let id):
            return await coordinator.restartSensingInLiveJam(sessionID: id)
        }
    }

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            HomeView(
                viewModel: coordinator.homeViewModel,
                onNewJam: coordinator.beginNewJam,
                onOpenLoop: coordinator.openSavedLoop,
                onOpenSettings: coordinator.openSettings,
                onOpenControlGuide: coordinator.openControlGuide
            )
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case .soundKit(let sessionID):
                    SoundKitView(
                        sessionStore: coordinator.sessionStore,
                        previewController: coordinator.soundKitPreviewController,
                        sessionID: sessionID,
                        onContinue: {
                            _ = coordinator.continueToReadiness(sessionID: sessionID)
                        }
                    )
                case .readiness(let sessionID):
                    ReadinessView(
                        sessionStore: coordinator.sessionStore,
                        readinessStore: coordinator.readinessStore,
                        sensingService: coordinator.sensingService,
                        sessionID: sessionID,
                        onEnableSensing: {
                            await requestSensing(.readiness(sessionID))
                        },
                        onRefreshCameraAuthorization: {
                            coordinator.refreshCameraAuthorizationState()
                        },
                        onStopSensing: {
                            await coordinator.stopSensing(resetReadiness: true)
                        },
                        onContinue: {
                            _ = coordinator.continueToLiveJam(sessionID: sessionID)
                        },
                        onContinueWithoutSensing: {
                            _ = coordinator.continueToTouchOnlyLiveJam(sessionID: sessionID)
                        }
                    )
                case .liveJam(let sessionID, let mode):
                    LiveJamView(
                        sessionStore: coordinator.sessionStore,
                        audioController: coordinator.liveJamAudioController,
                        sensingService: coordinator.sensingService,
                        sessionID: sessionID,
                        mode: mode,
                        allowsSensingRestart: !coordinator.readinessStore.state.usesUITestFixture,
                        onSensingStopped: coordinator.markSensingStopped,
                        onRestartSensing: {
                            await requestSensing(.liveJam(sessionID))
                        },
                        onFinish: {
                            _ = coordinator.finishLiveJam(
                                sessionID: sessionID,
                                mode: mode
                            )
                        }
                    )
                case .jamResult(let resultID):
                    JamResultView(
                        resultStore: coordinator.jamResultStore,
                        resultID: resultID,
                        onSave: {
                            _ = await coordinator.saveJamResult(
                                resultID: resultID
                            )
                        },
                        onDone: {
                            coordinator.doneWithJamResult(resultID: resultID)
                        }
                    )
                case .savedLoop(let loopID):
                    SavedLoopDestinationView(
                        loopID: loopID,
                        repository: coordinator.libraryRepository,
                        replayController: coordinator.savedLoopReplayController,
                        audioExporter: coordinator.savedLoopAudioExporter,
                        onRemix: {
                            _ = coordinator.openRemix(sourceLoopID: loopID)
                        },
                        onDelete: {
                            await coordinator.deleteSavedLoop(loopID: loopID)
                        }
                    )
                case .remix(let sourceLoopID, let remixID):
                    RemixView(
                        sourceLoopID: sourceLoopID,
                        remixID: remixID,
                        repository: coordinator.libraryRepository,
                        replayController: coordinator.savedLoopReplayController,
                        onSave: { source, feel in
                            await coordinator.saveRemix(
                                source: source,
                                remixID: remixID,
                                feel: feel
                            )
                        }
                    )
                case .controlGuide:
                    ControlGuideView()
                case .settings:
                    SettingsPrivacyView(
                        hasSavedLoops: !coordinator.homeViewModel.loops.isEmpty,
                        onDeleteAllLoops: { await coordinator.deleteAllSavedLoops() },
                        hasLocalCredential: { coordinator.hasLocalPresageCredential },
                        onSaveCredential: coordinator.saveLocalPresageCredential,
                        onRemoveCredential: coordinator.removeLocalPresageCredential
                    )
                }
            }
        }
        .sheet(item: $credentialRequest, onDismiss: {
            guard let request = pendingActivation else { return }
            pendingActivation = nil
            Task { _ = await activateSensing(request) }
        }) { request in
            PresageCredentialEntryView(actionTitle: "Save and enable camera") { key in
                guard coordinator.saveLocalPresageCredential(key) else { return false }
                pendingActivation = request
                return true
            }
        }
    }
}
