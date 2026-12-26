import SwiftUI

struct SavedLoopDestinationView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase

    @State private var viewModel: SavedLoopViewModel
    @State private var exportViewModel: SavedLoopExportViewModel
    @State private var isShowingDeleteConfirmation = false
    @State private var isDeleting = false
    @State private var deleteError: String?
    @Bindable var replayController: SavedLoopReplayController

    private let loopID: UUID
    private let onRemix: () -> Void
    private let onDelete: () async -> Bool

    init(
        loopID: UUID,
        repository: any LoopLibraryRepository,
        replayController: SavedLoopReplayController,
        audioExporter: any SavedLoopAudioExporting,
        onRemix: @escaping () -> Void,
        onDelete: @escaping () async -> Bool
    ) {
        self.loopID = loopID
        self.replayController = replayController
        self.onRemix = onRemix
        self.onDelete = onDelete
        _viewModel = State(
            initialValue: SavedLoopViewModel(
                loopID: loopID,
                repository: repository
            )
        )
        _exportViewModel = State(
            initialValue: SavedLoopExportViewModel(exporter: audioExporter)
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
        .accessibilityIdentifier("yourLoop.scroll")
        .navigationTitle("Your Loop")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .task {
            await viewModel.loadIfNeeded()
        }
        .onDisappear {
            viewModel.cancelPendingLoad()
            exportViewModel.cancelPendingExport()
            if replayController.activeLoopID == loopID {
                replayController.stop()
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                exportViewModel.cancelPendingExport()
                if replayController.activeLoopID == loopID {
                    replayController.suspendForBackground()
                }
            }
        }
        .sheet(item: shareFileBinding, onDismiss: {
            exportViewModel.finishSharing()
        }) { file in
            SavedLoopActivitySheet(fileURL: file.url)
                .accessibilityIdentifier("yourLoop.shareSheet")
        }
        .confirmationDialog(
            "Delete this loop?",
            isPresented: $isShowingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete this loop", role: .destructive) {
                Task {
                    guard !isDeleting else { return }
                    isDeleting = true
                    deleteError = nil
                    let deleted = await onDelete()
                    if !deleted {
                        deleteError = "This loop couldn’t be deleted. Try again."
                        isDeleting = false
                    }
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This removes the saved loop from this device. This can’t be undone.")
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
        } else if let record = viewModel.record {
            loopContent(record)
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

    private func loopContent(_ record: SavedLoopRecord) -> some View {
        let summary = record.summary

        return VStack(alignment: .leading, spacing: 28) {
            VStack(alignment: .leading, spacing: 8) {
                Text(record.title)
                    .font(.largeTitle.weight(.semibold))
                    .tracking(-0.5)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("yourLoop.title.\(record.id.uuidString)")

                Text(record.selectedKit.rawValue)
                    .font(.headline)
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .accessibilityIdentifier("yourLoop.kit")
            }

            playbackSection(record)

            Button(action: onRemix) {
                Label("Remix loop", systemImage: "slider.horizontal.3")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("yourLoop.remix")
            .accessibilityHint("Opens safe groove controls and keeps this original loop.")

            VStack(alignment: .leading, spacing: 10) {
                sectionHeading("LOOP DETAILS", identifier: "yourLoop.detailsHeading")
                factRow(
                    label: "Duration",
                    value: summary.formattedDuration,
                    identifier: "yourLoop.duration"
                )
                factRow(
                    label: "Created",
                    value: record.createdAt.formatted(date: .abbreviated, time: .omitted),
                    identifier: "yourLoop.createdAt"
                )
                factRow(
                    label: "Bars",
                    value: "\(record.composition.bars)",
                    identifier: "yourLoop.bars"
                )
                factRow(
                    label: "Tempo",
                    value: tempoText(record),
                    identifier: "yourLoop.tempo"
                )
                factRow(
                    label: "Meter",
                    value: "\(record.composition.meterNumerator)/\(record.composition.meterDenominator)",
                    identifier: "yourLoop.meter"
                )
            }

            exportSection(record)

            VStack(alignment: .leading, spacing: 8) {
                sectionHeading("EDITING", identifier: "yourLoop.editingHeading")
                Text("Step editing and sound swaps aren’t connected yet.")
                    .font(.body)
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("yourLoop.capabilitiesUnavailable")
            }

            VStack(alignment: .leading, spacing: 8) {
                sectionHeading("CAMERA", identifier: "yourLoop.cameraHeading")
                Text("Camera sensing stays off while you replay saved loops.")
                    .font(.body)
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("yourLoop.cameraStatus")
            }

            VStack(alignment: .leading, spacing: 10) {
                if let deleteError {
                    Text(deleteError)
                        .font(.footnote)
                        .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("yourLoop.deleteError")
                }

                Button(role: .destructive) {
                    deleteError = nil
                    isShowingDeleteConfirmation = true
                } label: {
                    Label(
                        isDeleting ? "Deleting…" : "Delete Loop",
                        systemImage: "trash"
                    )
                    .font(.body.weight(.medium))
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(isDeleting)
                .accessibilityIdentifier("yourLoop.delete")
                .accessibilityHint("Deletes this saved loop from this device.")
            }
        }
    }

    private var shareFileBinding: Binding<SavedLoopExportFile?> {
        Binding(
            get: { exportViewModel.shareFile },
            set: { value in
                if value == nil {
                    exportViewModel.finishSharing()
                }
            }
        )
    }

    @ViewBuilder
    private func exportSection(_ record: SavedLoopRecord) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeading("EXPORT & SHARE", identifier: "yourLoop.exportHeading")
            Text("Create a WAV copy of this loop and share it from your device.")
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("yourLoop.exportDescription")

            switch exportViewModel.state {
            case .idle:
                Button {
                    exportViewModel.export(record: record)
                } label: {
                    Label("Export audio", systemImage: "square.and.arrow.up")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(LoopLabTheme.interactiveBlue)
                        .frame(minHeight: 46)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("yourLoop.export")
                .accessibilityHint("Creates a WAV copy and opens the iOS share sheet.")
            case .preparing:
                HStack(spacing: 10) {
                    ProgressView()
                        .controlSize(.small)
                        .accessibilityHidden(true)
                    Text("Preparing audio…")
                        .font(.body)
                        .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                }
                .frame(minHeight: 44, alignment: .leading)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("yourLoop.exportPreparing")
            case .readyToShare:
                Text("Opening share sheet…")
                    .font(.body)
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                    .frame(minHeight: 44, alignment: .leading)
                    .accessibilityIdentifier("yourLoop.exportReady")
            case .failed:
                VStack(alignment: .leading, spacing: 6) {
                    Text(exportViewModel.errorMessage ?? "This loop couldn't be exported. Try again.")
                        .font(.body)
                        .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("yourLoop.exportError")

                    Button("Try again") {
                        exportViewModel.export(record: record)
                    }
                    .font(.body.weight(.semibold))
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .frame(minHeight: 46, alignment: .leading)
                    .contentShape(Rectangle())
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("yourLoop.exportRetry")
                    .accessibilityHint("Tries exporting this saved loop again.")
                }
            }
        }
    }

    private func playbackSection(_ record: SavedLoopRecord) -> some View {
        let state = replayState(for: record)

        return VStack(alignment: .leading, spacing: 14) {
            sectionHeading("PLAYBACK", identifier: "yourLoop.playbackHeading")

            HStack(alignment: .top, spacing: 12) {
                Image(systemName: playbackStatusIcon(for: state))
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .frame(width: 34, height: 34)
                    .background(
                        LoopLabTheme.brandTint,
                        in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                    )
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 3) {
                    Text(playbackStatusTitle(for: state))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                        .accessibilityIdentifier("yourLoop.playbackStatus")

                    Text(playbackStatusMessage(for: state))
                        .font(.body)
                        .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            playbackButton(record, state: state)
        }
    }

    @ViewBuilder
    private func playbackButton(
        _ record: SavedLoopRecord,
        state: SavedLoopReplayController.State
    ) -> some View {
        switch state {
        case .idle:
            playbackAction(
                title: "Play loop",
                systemImage: "play.fill",
                identifier: "yourLoop.play"
            ) {
                Task { await replayController.start(record: record) }
            }
        case .preparing:
            Button(action: {}) {
                HStack(spacing: 10) {
                    ProgressView()
                        .controlSize(.small)
                        .tint(.white)
                        .accessibilityHidden(true)
                    Text("Preparing…")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .frame(minHeight: 50)
            }
            .buttonStyle(SavedLoopPrimaryButtonStyle())
            .disabled(true)
            .accessibilityIdentifier("yourLoop.play")
            .accessibilityLabel("Preparing playback")
        case .playing:
            playbackAction(
                title: "Pause",
                systemImage: "pause.fill",
                identifier: "yourLoop.pause"
            ) {
                replayController.pause()
            }
        case .paused:
            playbackAction(
                title: "Resume",
                systemImage: "play.fill",
                identifier: "yourLoop.resume"
            ) {
                Task { await replayController.resume() }
            }
        case .interrupted:
            playbackAction(
                title: "Play loop",
                systemImage: "play.fill",
                identifier: "yourLoop.play"
            ) {
                Task { await replayController.start(record: record) }
            }
        case .failed:
            playbackAction(
                title: "Try again",
                systemImage: "arrow.clockwise",
                identifier: "yourLoop.retryPlayback"
            ) {
                Task { await replayController.start(record: record) }
            }
        }
    }

    private func playbackAction(
        title: String,
        systemImage: String,
        identifier: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 50)
        }
        .buttonStyle(SavedLoopPrimaryButtonStyle())
        .accessibilityIdentifier(identifier)
    }

    private func replayState(
        for record: SavedLoopRecord
    ) -> SavedLoopReplayController.State {
        guard replayController.activeLoopID == nil
                || replayController.activeLoopID == record.id else {
            return .idle
        }
        return replayController.state
    }

    private func playbackStatusTitle(
        for state: SavedLoopReplayController.State
    ) -> String {
        switch state {
        case .idle:
            return "Ready to play"
        case .preparing:
            return "Preparing…"
        case .playing:
            return "Playing"
        case .paused:
            return "Paused"
        case .interrupted:
            return "Playback stopped"
        case .failed:
            return "Couldn’t play"
        }
    }

    private func playbackStatusMessage(
        for state: SavedLoopReplayController.State
    ) -> String {
        switch state {
        case .idle:
            return "Replay the exact loop saved in your library."
        case .preparing:
            return "Preparing the saved composition."
        case .playing:
            return "The saved loop repeats until you pause or leave this screen."
        case .paused:
            return "Resume when you’re ready."
        case .interrupted, .failed:
            return replayController.lastFailureMessage
                ?? "Playback stopped. Try again."
        }
    }

    private func playbackStatusIcon(
        for state: SavedLoopReplayController.State
    ) -> String {
        switch state {
        case .idle, .preparing:
            return "play.circle"
        case .playing:
            return "speaker.wave.2.fill"
        case .paused:
            return "pause.circle"
        case .interrupted, .failed:
            return "exclamationmark.circle"
        }
    }

    private func factRow(
        label: String,
        value: String,
        identifier: String
    ) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 16) {
            Text(label)
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
            Spacer(minLength: 8)
            Text(value)
                .font(.body.weight(.semibold))
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .multilineTextAlignment(.trailing)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier(identifier)
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
    }

    private func tempoText(_ record: SavedLoopRecord) -> String {
        let tempo = record.composition.tempoBPM
        if tempo.rounded() == tempo {
            return "\(Int(tempo)) BPM"
        }
        return String(format: "%.1f BPM", tempo)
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

private struct SavedLoopPrimaryButtonStyle: ButtonStyle {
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
