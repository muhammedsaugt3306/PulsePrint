import Foundation
import SwiftUI

@main
@MainActor
struct LoopLabApp: App {
    @State private var coordinator: AppCoordinator

    init() {
        let repository: any LoopLibraryRepository
        #if DEBUG
        repository = UITestDependencies.makeLoopLibraryRepository(
            arguments: ProcessInfo.processInfo.arguments,
            environment: ProcessInfo.processInfo.environment
        )
        #else
        repository = EmptyLoopLibraryRepository()
        #endif

        _coordinator = State(
            initialValue: AppCoordinator(repository: repository)
        )
    }

    var body: some Scene {
        WindowGroup {
            AppRootView(coordinator: coordinator)
        }
    }
}
