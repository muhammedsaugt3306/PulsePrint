import SwiftUI

@main
@MainActor
struct LoopLabApp: App {
    private let dependencies: AppDependencies

    init() {
        dependencies = AppDependencies.make()
    }

    var body: some Scene {
        WindowGroup {
            AppRootView(dependencies: dependencies)
        }
    }
}
