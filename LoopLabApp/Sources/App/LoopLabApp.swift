import Foundation
import SwiftUI

@main
@MainActor
struct LoopLabApp: App {
    @State private var coordinator: AppCoordinator

    init() {
        let repository: any LoopLibraryRepository
        let readinessState: ReadinessPresentationState
        let arguments = ProcessInfo.processInfo.arguments
        let environment = ProcessInfo.processInfo.environment

        #if DEBUG
        if UITestDependencies.isUITesting(
            arguments: arguments,
            environment: environment
        ) {
            repository = UITestDependencies.makeLoopLibraryRepository(
                arguments: arguments,
                environment: environment
            )
            readinessState = UITestDependencies.makeReadinessState(
                arguments: arguments,
                environment: environment
            )
        } else {
            repository = LocalLoopLibraryRepository.applicationSupport()
            readinessState = .integrationPending
        }
        #else
        repository = LocalLoopLibraryRepository.applicationSupport()
        readinessState = .integrationPending
        #endif

        _coordinator = State(
            initialValue: AppCoordinator(
                repository: repository,
                readinessState: readinessState
            )
        )
    }

    var body: some Scene {
        WindowGroup {
            AppRootView(coordinator: coordinator)
        }
    }
}
