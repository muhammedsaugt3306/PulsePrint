import SwiftUI

struct AppRootView: View {
    @Bindable var coordinator: AppCoordinator

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            HomeView(
                viewModel: coordinator.homeViewModel,
                onNewJam: coordinator.beginNewJam,
                onOpenLoop: coordinator.openSavedLoop,
                onDeleteAllLoops: {
                    await coordinator.deleteAllSavedLoops()
                },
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
                        sessionID: sessionID,
                        onEnableSensing: {
                            await coordinator.enableSensing(sessionID: sessionID)
                        },
                        onRefreshCameraAuthorization: {
                            coordinator.refreshCameraAuthorizationState()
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
                            await coordinator.restartSensingInLiveJam(
                                sessionID: sessionID
                            )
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
                    PlaceholderDestinationView(
                        title: "Control Guide",
                        message: "Learn how pulse, breathing, LIFT, SPARK and touch can shape a loop."
                    )
                case .settings:
                    PlaceholderDestinationView(
                        title: "Settings & Privacy",
                        message: "Camera consent, privacy information and app preferences will be added in their own implementation slice."
                    )
                }
            }
        }
    }
}
