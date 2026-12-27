import Foundation
import SwiftUI

@main
@MainActor
struct LoopLabApp: App {
    @State private var coordinator: AppCoordinator
    @AppStorage(AppAppearance.storageKey)
    private var appearanceRawValue = AppAppearance.light.rawValue
    private let followsSystemAppearanceForUITests: Bool

    init() {
        let repository: any LoopLibraryRepository
        let readinessState: ReadinessPresentationState
        let savedLoopAudioExporter: (any SavedLoopAudioExporting)?
        let credentialStore: any LocalPresageCredentialStoring
        let arguments = ProcessInfo.processInfo.arguments
        let environment = ProcessInfo.processInfo.environment

        #if DEBUG
        followsSystemAppearanceForUITests = UITestDependencies.isUITesting(
            arguments: arguments,
            environment: environment
        )
        #else
        followsSystemAppearanceForUITests = false
        #endif

        #if DEBUG
        if UITestDependencies.isUITesting(
            arguments: arguments,
            environment: environment
        ) {
            repository = UITestDependencies.makeLoopLibraryRepository(
                arguments: arguments,
                environment: environment
            )
            credentialStore = TestOnlyPresageCredentialStore()
            readinessState = UITestDependencies.makeReadinessState(
                arguments: arguments,
                environment: environment
            )
            savedLoopAudioExporter = UITestDependencies.makeSavedLoopAudioExporter(
                arguments: arguments,
                environment: environment
            )
        } else {
            credentialStore = PresageKeychainStore()
            repository = LocalLoopLibraryRepository.applicationSupport()
            readinessState = .integrationPending
            savedLoopAudioExporter = nil
        }
        #else
        credentialStore = PresageKeychainStore()
        repository = LocalLoopLibraryRepository.applicationSupport()
        readinessState = .integrationPending
        savedLoopAudioExporter = nil
        #endif

        _coordinator = State(
            initialValue: AppCoordinator(
                repository: repository,
                readinessState: readinessState,
                savedLoopAudioExporter: savedLoopAudioExporter,
                localPresageCredentials: credentialStore
            )
        )
    }

    var body: some Scene {
        WindowGroup {
            AppRootView(coordinator: coordinator)
                .preferredColorScheme(
                    followsSystemAppearanceForUITests
                        ? nil
                        : (AppAppearance(rawValue: appearanceRawValue) ?? .light).colorScheme
                )
        }
    }
}
