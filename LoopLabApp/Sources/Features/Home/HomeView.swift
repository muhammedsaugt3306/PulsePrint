import SwiftUI

struct HomeView: View {
    @Bindable var viewModel: HomeViewModel

    @State private var isShowingClearLibraryConfirmation = false
    @State private var isClearingLibrary = false
    @State private var clearLibraryError: String?

    let onNewJam: () -> Void
    let onOpenLoop: (UUID) -> Void
    let onDeleteAllLoops: () async -> Bool
    let onOpenSettings: () -> Void
    let onOpenControlGuide: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                header
                introduction
                loopLibrary
                controlGuideLink
            }
            .frame(maxWidth: 560, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 32)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .background(LoopLabTheme.canvas)
        .scrollIndicators(.hidden)
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await viewModel.loadIfNeeded()
        }
        .confirmationDialog(
            "Delete all loops?",
            isPresented: $isShowingClearLibraryConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete all loops", role: .destructive) {
                Task {
                    guard !isClearingLibrary else { return }
                    isClearingLibrary = true
                    clearLibraryError = nil
                    let deleted = await onDeleteAllLoops()
                    if !deleted {
                        clearLibraryError = "Your loops couldn’t be deleted. Try again."
                    }
                    isClearingLibrary = false
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This removes every saved loop from this device. This can’t be undone.")
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            HStack(spacing: 10) {
                Image(systemName: "music.note")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                    .background(
                        LoopLabTheme.actionBlue,
                        in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                    )
                    .accessibilityHidden(true)

                Text("Loop Lab")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(LoopLabTheme.primaryText)
                    .accessibilityAddTraits(.isHeader)
            }

            Spacer()

            Button(action: onOpenSettings) {
                Image(systemName: "gearshape")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Settings & Privacy")
            .accessibilityHint("Opens Settings and Privacy.")
            .accessibilityIdentifier("home.settings")
        }
    }

    private var introduction: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Make a new loop")
                .font(.title2.weight(.semibold))
                .foregroundStyle(LoopLabTheme.primaryText)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            Text("Start with a sound kit, then shape the groove as it plays.")
                .font(.body)
                .foregroundStyle(LoopLabTheme.primaryText)
                .fixedSize(horizontal: false, vertical: true)

            Button(action: onNewJam) {
                Label("New Jam", systemImage: "plus")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 48)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.roundedRectangle(radius: 14))
            .tint(LoopLabTheme.actionBlue)
            .accessibilityIdentifier("home.newJam")
            .accessibilityHint("Opens the Sound Kit to start a new jam.")
        }
    }

    private var loopLibrary: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center) {
                Text("Your loops")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(LoopLabTheme.primaryText)
                    .accessibilityAddTraits(.isHeader)

                Spacer()

                if isClearingLibrary {
                    ProgressView()
                        .controlSize(.small)
                        .tint(LoopLabTheme.interactiveBlue)
                        .accessibilityLabel("Deleting saved loops")
                } else if !viewModel.loops.isEmpty {
                    Button {
                        clearLibraryError = nil
                        isShowingClearLibraryConfirmation = true
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.system(size: 19, weight: .medium))
                            .foregroundStyle(LoopLabTheme.interactiveBlue)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Library options")
                    .accessibilityHint("Shows options for your saved loops.")
                    .accessibilityIdentifier("home.libraryOptions")
                } else if viewModel.isLoading {
                    ProgressView()
                        .controlSize(.small)
                        .tint(LoopLabTheme.interactiveBlue)
                        .accessibilityLabel("Loading loops")
                }
            }

            if viewModel.isLoading && viewModel.loops.isEmpty {
                HStack(spacing: 10) {
                    ProgressView()
                        .tint(LoopLabTheme.interactiveBlue)
                    Text("Loading your loops")
                        .font(.subheadline)
                        .foregroundStyle(LoopLabTheme.primaryText)
                }
                .frame(minHeight: 44, alignment: .leading)
            } else if viewModel.loops.isEmpty {
                if let errorMessage = viewModel.errorMessage {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(errorMessage)
                            .font(.body)
                            .foregroundStyle(LoopLabTheme.primaryText)
                        retryButton(title: "Try again", controlSize: .regular)
                    }
                } else {
                    HStack(alignment: .center, spacing: 12) {
                        Image(systemName: "music.note")
                            .font(.system(size: 19, weight: .medium))
                            .foregroundStyle(LoopLabTheme.interactiveBlue)
                            .frame(width: 42, height: 42)
                            .background(
                                LoopLabTheme.brandTint,
                                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                            )
                            .accessibilityHidden(true)

                        Text("Your first loop will live here.")
                            .font(.body)
                            .foregroundStyle(LoopLabTheme.primaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(minHeight: 48, alignment: .leading)
                }
            } else {
                VStack(spacing: 8) {
                    ForEach(viewModel.loops) { loop in
                        Button {
                            onOpenLoop(loop.id)
                        } label: {
                            LoopRow(loop: loop)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(loop.accessibilityDescription)
                        .accessibilityIdentifier("home.loop.\(loop.id.uuidString)")
                    }
                }

                if let errorMessage = viewModel.errorMessage {
                    HStack(alignment: .center, spacing: 12) {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(LoopLabTheme.primaryText)
                        Spacer(minLength: 4)
                        retryButton(title: "Try again", controlSize: .small)
                    }
                }

                if let clearLibraryError {
                    Text(clearLibraryError)
                        .font(.footnote)
                        .foregroundStyle(LoopLabTheme.primaryText)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("home.clearLibraryError")
                }
            }
        }
    }

    private func retryButton(title: String, controlSize: ControlSize) -> some View {
        Button(title) {
            Task { await viewModel.retry() }
        }
        .buttonStyle(.bordered)
        .controlSize(controlSize)
        .tint(LoopLabTheme.interactiveBlue)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        .accessibilityIdentifier("home.retryLibrary")
        .accessibilityHint("Retries loading your saved loops.")
    }

    private var controlGuideLink: some View {
        Button(action: onOpenControlGuide) {
            HStack(spacing: 10) {
                Image(systemName: "questionmark.circle")
                    .font(.system(size: 17, weight: .medium))
                    .accessibilityHidden(true)

                Text("Learn the controls")
                    .font(.subheadline.weight(.medium))

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .accessibilityHidden(true)
            }
            .foregroundStyle(LoopLabTheme.interactiveBlue)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Learn the controls")
        .accessibilityHint("Opens the Control Guide.")
        .accessibilityIdentifier("home.controlGuide")
    }
}

private struct LoopRow: View {
    let loop: LoopSummary

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: "music.note")
                .font(.system(size: 19, weight: .medium))
                .foregroundStyle(LoopLabTheme.interactiveBlue)
                .frame(width: 48, height: 48)
                .background(
                    LoopLabTheme.brandTint,
                    in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                )
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(loop.title)
                    .font(.headline)
                    .foregroundStyle(LoopLabTheme.primaryText)
                    .fixedSize(horizontal: false, vertical: true)

                Text("\(loop.kitName) · \(loop.formattedDuration)")
                    .font(.subheadline)
                    .foregroundStyle(LoopLabTheme.primaryText)

                Text(loop.createdAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(LoopLabTheme.primaryText)
            }

            Spacer(minLength: 8)

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(LoopLabTheme.primaryText)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }
}
