import SwiftUI
import UIKit
import LoopLabCore

struct HomeView: View {
    @Bindable private var viewModel: HomeViewModel
    @Bindable private var coordinator: AppCoordinator

    init(viewModel: HomeViewModel, coordinator: AppCoordinator) {
        self.viewModel = viewModel
        self.coordinator = coordinator
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 30) {
                header

                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Make a new loop")
                            .font(.largeTitle.weight(.semibold))
                            .accessibilityAddTraits(.isHeader)

                        Text("Start with a sound kit, then shape the groove as it plays.")
                            .font(.body)
                            .foregroundStyle(HomeTextContrast.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Button(action: coordinator.startNewJam) {
                        HStack(spacing: 10) {
                            Image(systemName: "plus")
                                .font(.headline.weight(.semibold))
                            Text("New Jam")
                                .font(.headline)
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 18)
                        .frame(maxWidth: .infinity, minHeight: 54)
                        .background(.primary, in: RoundedRectangle(cornerRadius: 12))
                        .foregroundStyle(.background)
                        .contentShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    .disabled(coordinator.isStartingJam)
                    .accessibilityIdentifier("home.newJam")
                }

                librarySection

                Button(action: coordinator.openControlGuide) {
                    HStack(spacing: 10) {
                        Text("Learn the controls")
                            .font(.body.weight(.medium))
                        Spacer()
                        Image(systemName: "arrow.right")
                            .font(.subheadline.weight(.medium))
                    }
                    .foregroundStyle(.primary)
                    .contentShape(Rectangle())
                    .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("home.controlGuide")
            }
            .padding(.horizontal, 24)
            .padding(.top, 18)
            .padding(.bottom, 28)
            .frame(maxWidth: 620, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .background(Color(uiColor: .systemBackground))
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await viewModel.loadIfNeeded()
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            Text("LOOP LAB")
                .font(.headline.weight(.bold))
                .tracking(1.5)
                .accessibilityAddTraits(.isHeader)

            Spacer()

            Button(action: coordinator.openSettings) {
                Image(systemName: "gearshape")
                    .font(.body.weight(.medium))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Settings & Privacy")
            .accessibilityIdentifier("home.settings")
        }
    }

    private var librarySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("YOUR LOOPS")
                .font(.caption.weight(.semibold))
                .tracking(1.1)
                .foregroundStyle(HomeTextContrast.secondary)
                .accessibilityAddTraits(.isHeader)

            if viewModel.isLoading && viewModel.loops.isEmpty {
                HStack(spacing: 10) {
                    ProgressView()
                    Text("Loading your loops…")
                        .font(.subheadline)
                        .foregroundStyle(HomeTextContrast.secondary)
                }
                .frame(minHeight: 52, alignment: .leading)
                .accessibilityElement(children: .combine)
            } else if viewModel.loops.isEmpty {
                if let errorMessage = viewModel.errorMessage {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(errorMessage)
                            .font(.subheadline)
                            .foregroundStyle(HomeTextContrast.secondary)

                        Button {
                            Task { await viewModel.retry() }
                        } label: {
                            Text("Try again")
                                .font(.subheadline.weight(.semibold))
                                .frame(minWidth: 44, minHeight: 44, alignment: .leading)
                                .contentShape(Rectangle())
                        }
                        .accessibilityHint("Retries loading your saved loops.")
                        .accessibilityIdentifier("home.retryLibrary")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    Text("Your first loop will live here.")
                        .font(.subheadline)
                        .foregroundStyle(HomeTextContrast.secondary)
                        .frame(minHeight: 44, alignment: .leading)
                }
            } else {
                if viewModel.isLoading {
                    ProgressView("Refreshing your loops")
                        .font(.footnote)
                }

                if let refreshError = viewModel.errorMessage {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(refreshError)
                            .font(.footnote)
                            .foregroundStyle(HomeTextContrast.secondary)
                        Button {
                            Task { await viewModel.retry() }
                        } label: {
                            Text("Try again")
                                .font(.footnote.weight(.semibold))
                                .frame(minWidth: 44, minHeight: 44, alignment: .leading)
                                .contentShape(Rectangle())
                        }
                        .accessibilityHint("Retries loading your saved loops.")
                        .accessibilityIdentifier("home.retryLibrary")
                    }
                }

                VStack(spacing: 0) {
                    ForEach(viewModel.loops) { loop in
                        SavedLoopRow(loop: loop) {
                            coordinator.openSavedLoop(loop.id)
                        }

                        if loop.id != viewModel.loops.last?.id {
                            Divider()
                        }
                    }
                }
            }
        }
    }
}

private struct SavedLoopRow: View {
    let loop: SavedLoopSummary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: 14) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(loop.title)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.primary)

                    Text("\(loop.kitName) · \(loop.formattedDuration)")
                        .font(.subheadline)
                        .foregroundStyle(HomeTextContrast.secondary)

                    Text("Created \(loop.createdAt.formatted(date: .abbreviated, time: .omitted))")
                        .font(.caption)
                        .foregroundStyle(HomeTextContrast.tertiary)
                }

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(HomeTextContrast.tertiary)
            }
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(loop.title)
        .accessibilityHint("Opens this saved loop without starting camera capture.")
        .accessibilityIdentifier("home.savedLoop.\(loop.id.uuidString)")
    }
}


/// Semantic grayscale text levels with enough contrast in both appearances.
/// This is an accessibility correction, not the final visual palette.
private enum HomeTextContrast {
    static let secondary = Color.primary.opacity(0.68)
    static let tertiary = Color.primary.opacity(0.58)
}
