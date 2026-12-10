import SwiftUI

struct AppRootView: View {
    @Bindable var coordinator: AppCoordinator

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
                case .soundKit:
                    PlaceholderDestinationView(
                        title: "Sound Kit",
                        message: "Choose the sound palette for your next jam."
                    )
                case .savedLoop:
                    PlaceholderDestinationView(
                        title: "Your Loop",
                        message: "Saved-loop playback and editing will be implemented in a later milestone."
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
