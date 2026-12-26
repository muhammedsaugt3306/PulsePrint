import SwiftUI
import LoopLabCore

struct RemixView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase

    @State private var viewModel: RemixViewModel
    @State private var isSaving = false
    @State private var saveError: String?
    @Bindable var replayController: SavedLoopReplayController

    private let sourceLoopID: UUID
    private let remixID: UUID
    private let onSave: (SavedLoopRecord, GrooveRemixFeel) async -> Bool

    init(
        sourceLoopID: UUID,
        remixID: UUID,
        repository: any LoopLibraryRepository,
        replayController: SavedLoopReplayController,
        onSave: @escaping (SavedLoopRecord, GrooveRemixFeel) async -> Bool
    ) {
        self.sourceLoopID = sourceLoopID
        self.remixID = remixID
        self.replayController = replayController
        self.onSave = onSave
        _viewModel = State(
            initialValue: RemixViewModel(
                sourceLoopID: sourceLoopID,
                remixID: remixID,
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
        }
        .background(AccessibleSemanticColors.background(for: colorScheme))
        .scrollIndicators(.hidden)
        .accessibilityIdentifier("remix.scroll")
        .navigationTitle("Remix")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(isSaving)
        .toolbar(.visible, for: .navigationBar)
        .task {
            await viewModel.loadIfNeeded()
        }
        .onDisappear {
            viewModel.cancelPendingLoad()
            if replayController.activeLoopID == remixID {
                replayController.stop()
            }
        }
        .onChange(of: scenePhase) { _, phase in
            guard replayController.activeLoopID == remixID else { return }
            if phase != .active {
                replayController.suspendForBackground()
            }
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
        } else if let source = viewModel.sourceRecord {
            remixContent(source)
        } else {
            unavailableContent
        }
    }

    private var loadingContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            ProgressView()
                .accessibilityLabel("Loading remix")
            Text("Preparing your remix")
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
        }
        .frame(minHeight: 144, alignment: .topLeading)
        .accessibilityIdentifier("remix.loading")
    }

    private var errorContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("This loop couldn't be prepared for remixing. Try again.")
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("remix.error")

            Button("Try again") {
                Task { await viewModel.retry() }
            }
            .buttonStyle(.bordered)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .accessibilityIdentifier("remix.retry")
        }
        .frame(maxWidth: .infinity, minHeight: 144, alignment: .topLeading)
    }

    private var unavailableContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This loop isn't available to remix.")
                .font(.title2.weight(.semibold))
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("remix.notFound")

            Text("Return to your library and choose another saved loop.")
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func remixContent(_ source: SavedLoopRecord) -> some View {
        VStack(alignment: .leading, spacing: 28) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Remix this loop")
                    .font(.largeTitle.weight(.semibold))
                    .tracking(-0.5)
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("remix.heading")

                Text(source.title)
                    .font(.headline)
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .accessibilityIdentifier("remix.sourceTitle")

                Label("Your original stays saved.", systemImage: "checkmark.shield")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("remix.originalSafe")
            }

            VStack(alignment: .leading, spacing: 12) {
                sectionHeading("GROOVE FEEL", identifier: "remix.feelHeading")

                Text("Change the rhythm support without changing the melody.")
                    .font(.body)
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)

                feelChoice(
                    .lighter,
                    title: "Lighter",
                    message: "More space between rhythm hits."
                )
                feelChoice(
                    .original,
                    title: "Original",
                    message: "The saved groove exactly as it is."
                )
                feelChoice(
                    .fuller,
                    title: "Fuller",
                    message: "Adds authored hat and bass support."
                )
            }

            previewSection

            VStack(alignment: .leading, spacing: 12) {
                sectionHeading("SAVE", identifier: "remix.saveHeading")

                if viewModel.isModified {
                    if let saveError {
                        Text(saveError)
                            .font(.footnote)
                            .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityIdentifier("remix.saveError")
                    }

                    Button {
                        save(source: source)
                    } label: {
                        HStack(spacing: 10) {
                            if isSaving {
                                ProgressView()
                                    .controlSize(.small)
                                    .tint(.white)
                                    .accessibilityHidden(true)
                            } else {
                                Image(systemName: "square.and.arrow.down")
                                    .accessibilityHidden(true)
                            }

                            Text(isSaving ? "Saving Remix…" : saveError == nil ? "Save Remix" : "Try saving again")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 50)
                    }
                    .buttonStyle(RemixPrimaryButtonStyle())
                    .disabled(isSaving)
                    .accessibilityIdentifier("remix.save")
                    .accessibilityHint("Saves a new loop and keeps the original.")
                } else {
                    Text("Choose Lighter or Fuller to create a new remix.")
                        .font(.body)
                        .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("remix.chooseChange")
                }
            }
        }
    }

    private func feelChoice(
        _ feel: GrooveRemixFeel,
        title: String,
        message: String
    ) -> some View {
        let isSelected = viewModel.selectedFeel == feel

        return Button {
            if replayController.activeLoopID == remixID {
                replayController.stop()
            }
            saveError = nil
            viewModel.select(feel)
        } label: {
            HStack(alignment: .center, spacing: 14) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    Text(message)
                        .font(.subheadline)
                        .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 8)

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(
                        isSelected
                            ? LoopLabTheme.interactiveBlue
                            : AccessibleSemanticColors.secondaryLabel(for: colorScheme)
                    )
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .background(
                isSelected ? LoopLabTheme.brandTint : Color.clear,
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isSaving)
        .accessibilityLabel(title)
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
        .accessibilityHint(message)
        .accessibilityIdentifier("remix.feel.\(feel.rawValue)")
    }

    private var previewSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeading("PREVIEW", identifier: "remix.previewHeading")

            Text("Hear the selected feel before you save it.")
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)

            previewAction
        }
    }

    @ViewBuilder
    private var previewAction: some View {
        let state = previewState

        switch state {
        case .idle, .interrupted:
            secondaryPreviewButton(
                title: "Preview remix",
                systemImage: "play.circle.fill",
                identifier: "remix.preview"
            ) {
                guard let preview = viewModel.previewRecord else { return }
                Task { await replayController.start(record: preview) }
            }

        case .preparing:
            HStack(spacing: 10) {
                ProgressView()
                    .controlSize(.small)
                    .tint(LoopLabTheme.interactiveBlue)
                Text("Preparing preview…")
                    .font(.body.weight(.medium))
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
            }
            .frame(minHeight: 44)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("remix.preview")

        case .playing:
            secondaryPreviewButton(
                title: "Pause preview",
                systemImage: "pause.circle.fill",
                identifier: "remix.pausePreview"
            ) {
                replayController.pause()
            }

        case .paused:
            secondaryPreviewButton(
                title: "Resume preview",
                systemImage: "play.circle.fill",
                identifier: "remix.resumePreview"
            ) {
                Task { await replayController.resume() }
            }

        case .failed:
            secondaryPreviewButton(
                title: "Try preview again",
                systemImage: "arrow.clockwise.circle",
                identifier: "remix.retryPreview"
            ) {
                guard let preview = viewModel.previewRecord else { return }
                Task { await replayController.start(record: preview) }
            }
        }
    }

    private var previewState: SavedLoopReplayController.State {
        guard replayController.activeLoopID == nil
                || replayController.activeLoopID == remixID else {
            return .idle
        }
        return replayController.state
    }

    private func secondaryPreviewButton(
        title: String,
        systemImage: String,
        identifier: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.body.weight(.semibold))
                .foregroundStyle(LoopLabTheme.interactiveBlue)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isSaving)
        .accessibilityIdentifier(identifier)
    }

    private func save(source: SavedLoopRecord) {
        guard viewModel.isModified,
              !isSaving else {
            return
        }

        if replayController.activeLoopID == remixID {
            replayController.stop()
        }

        isSaving = true
        saveError = nil
        let feel = viewModel.selectedFeel

        Task {
            let saved = await onSave(source, feel)
            if !saved {
                saveError = "This remix couldn't be saved. Try again."
                isSaving = false
            }
        }
    }

    private func sectionHeading(_ title: String, identifier: String) -> some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .tracking(1.1)
            .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
            .accessibilityIdentifier(identifier)
            .accessibilityAddTraits(.isHeader)
    }
}

private struct RemixPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(Color.white)
            .background(
                configuration.isPressed && isEnabled
                    ? LoopLabTheme.pressedBlue
                    : LoopLabTheme.actionBlue,
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
    }
}
