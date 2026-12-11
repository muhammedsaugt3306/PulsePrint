import SwiftUI
import UIKit

struct SavedLoopDestinationView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var viewModel: SavedLoopViewModel

    init(loopID: UUID, repository: any LoopLibraryRepository) {
        _viewModel = State(
            initialValue: SavedLoopViewModel(
                loopID: loopID,
                repository: repository
            )
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                content
            }
            .frame(maxWidth: 560, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 32)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .background(AccessibleSemanticColors.background(for: colorScheme))
        }
        .background(AccessibleSemanticColors.background(for: colorScheme))
        .scrollIndicators(.hidden)
        .accessibilityIdentifier("yourLoop.scroll")
        .navigationTitle("Your Loop")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .task {
            await viewModel.loadIfNeeded()
        }
        .onDisappear {
            viewModel.cancelPendingLoad()
        }
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading {
            loadingContent
        } else if viewModel.errorMessage != nil {
            errorContent
        } else if viewModel.isUnavailable {
            unavailableContent
        } else if let loop = viewModel.loop {
            loopContent(loop)
        } else {
            unavailableContent
        }
    }

    private var loadingContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            ProgressView()
                .accessibilityLabel("Loading loop details")
            Text("Loading loop details")
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
        }
        .frame(minHeight: 144, alignment: .topLeading)
        .accessibilityIdentifier("yourLoop.loading")
    }

    private var errorContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("This loop couldn't be loaded. Try again.")
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("yourLoop.error")

            Button("Try again") {
                Task { await viewModel.retry() }
            }
            .buttonStyle(.bordered)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .accessibilityIdentifier("yourLoop.retry")
            .accessibilityHint("Retries loading this saved loop.")
        }
        .frame(maxWidth: .infinity, minHeight: 144, alignment: .topLeading)
    }

    private var unavailableContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This loop isn't in your library.")
                .font(.title2.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("yourLoop.notFound")

            Text("Return to Home and choose another saved loop.")
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: 144, alignment: .topLeading)
    }

    private func loopContent(_ loop: LoopSummary) -> some View {
        VStack(alignment: .leading, spacing: 26) {
            VStack(alignment: .leading, spacing: 10) {
                Text(loop.title)
                    .font(.largeTitle.weight(.semibold))
                    .tracking(-0.5)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("yourLoop.title.\(loop.id.uuidString)")

                Text(loop.kitName)
                    .font(.headline)
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                    .background(AccessibleSemanticColors.background(for: colorScheme))
                    .accessibilityIdentifier("yourLoop.kit")
            }

            VStack(alignment: .leading, spacing: 12) {
                metadataRow(label: "DURATION", value: loop.formattedDuration, identifier: "yourLoop.duration")
                Divider()
                metadataRow(
                    label: "CREATED",
                    value: loop.createdAt.formatted(date: .abbreviated, time: .omitted),
                    identifier: "yourLoop.createdAt"
                )
            }

            Divider()

            VStack(alignment: .leading, spacing: 10) {
                sectionHeading("ARRANGEMENT", identifier: "yourLoop.arrangementHeading")
                Text("Arrangement details aren't available in this build.")
                    .font(.body)
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .background(AccessibleSemanticColors.background(for: colorScheme))
                    .accessibilityIdentifier("yourLoop.arrangementUnavailable")
            }

            Divider()

            VStack(alignment: .leading, spacing: 10) {
                sectionHeading("PLAYBACK & SHARING", identifier: "yourLoop.playbackHeading")
                Text("Replay, editing, remix and sharing aren't connected in this build.")
                    .font(.body)
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .background(AccessibleSemanticColors.background(for: colorScheme))
                    .accessibilityIdentifier("yourLoop.capabilitiesUnavailable")
            }

            Divider()

            VStack(alignment: .leading, spacing: 10) {
                sectionHeading("CAMERA", identifier: "yourLoop.cameraHeading")
                Text("Viewing a saved loop does not start camera sensing.")
                    .font(.body)
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .background(AccessibleSemanticColors.background(for: colorScheme))
                    .accessibilityIdentifier("yourLoop.cameraStatus")
            }
        }
    }

    private func metadataRow(label: String, value: String, identifier: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 16) {
            Text(label)
                .font(.caption.weight(.semibold))
                .tracking(1.0)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
            Spacer(minLength: 12)
            Text(value)
                .font(.body.weight(.medium))
                .multilineTextAlignment(.trailing)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier(identifier)
        }
        .frame(minHeight: 32)
    }

    private func sectionHeading(_ title: String, identifier: String) -> some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .tracking(1.1)
            .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
            .background(AccessibleSemanticColors.background(for: colorScheme))
            .accessibilityIdentifier(identifier)
            .accessibilityAddTraits(.isHeader)
    }
}
