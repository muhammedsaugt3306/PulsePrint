import Foundation
import SwiftUI

@main
@MainActor
struct LoopLabApp: App {
    @State private var coordinator: AppCoordinator

    init() {
        let repository: any LoopLibraryRepository
        let readinessState: ReadinessPresentationState

        #if DEBUG
        repository = UITestDependencies.makeLoopLibraryRepository(
            arguments: ProcessInfo.processInfo.arguments,
            environment: ProcessInfo.processInfo.environment
        )
        readinessState = UITestDependencies.makeReadinessState(
            arguments: ProcessInfo.processInfo.arguments,
            environment: ProcessInfo.processInfo.environment
        )
        #else
        repository = EmptyLoopLibraryRepository()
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
