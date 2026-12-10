import SwiftUI

struct AppRootView: View {
    let dependencies: AppDependencies

    var body: some View {
        @Bindable var coordinator = dependencies.coordinator

        NavigationStack(path: $coordinator.path) {
            HomeView(
                viewModel: dependencies.homeViewModel,
                coordinator: dependencies.coordinator
            )
            .navigationDestination(for: AppRoute.self) { route in
                destination(for: route)
            }
        }
    }

    @ViewBuilder
    private func destination(for route: AppRoute) -> some View {
        switch route {
        case .soundKit:
            PlaceholderDestinationView(
                title: "Sound Kit",
                message: "Sound kit selection is the next screen to be built."
            )
        case .savedLoop:
            PlaceholderDestinationView(
                title: "Your Loop",
                message: "Saved-loop playback and editing will be added in a later milestone. Opening a saved loop does not start the camera."
            )
        case .settings:
            PlaceholderDestinationView(
                title: "Settings & Privacy",
                message: "Settings and privacy controls will be added in a later step."
            )
        case .controlGuide:
            PlaceholderDestinationView(
                title: "Control Guide",
                message: "The interactive control guide will be added in a later step."
            )
        }
    }
}
