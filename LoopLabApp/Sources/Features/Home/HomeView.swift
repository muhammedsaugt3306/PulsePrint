import SwiftUI
import UIKit

private enum HomeTextStyle {
    // Keep secondary hierarchy while maintaining strong contrast at body and caption sizes.
    static var secondary: Color {
        Color(uiColor: .label).opacity(0.72)
    }
}

struct HomeView: View {
    @Bindable var viewModel: HomeViewModel

    let onNewJam: () -> Void
    let onOpenLoop: (UUID) -> Void
    let onOpenSettings: () -> Void
    let onOpenControlGuide: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 30) {
                header
                introduction
                loopLibrary
                controlGuideLink
            }
            .frame(maxWidth: 560, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 14)
            .padding(.bottom, 32)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .background(Color(uiColor: .systemBackground))
        .scrollIndicators(.hidden)
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await viewModel.loadIfNeeded()
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            Text("LOOP LAB")
                .font(.headline.weight(.semibold))
                .tracking(1.4)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Button(action: onOpenSettings) {
                Image(systemName: "gearshape")
                    .font(.system(size: 18, weight: .medium))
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
        VStack(alignment: .leading, spacing: 12) {
            Text("Make a new loop")
                .font(.largeTitle.weight(.semibold))
                .tracking(-0.5)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text("Start with a sound kit, then shape the groove as it plays.")
                .font(.body)
                .foregroundStyle(HomeTextStyle.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: onNewJam) {
                Label("New Jam", systemImage: "plus")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 4)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .tint(.primary)
            .accessibilityIdentifier("home.newJam")
            .accessibilityHint("Opens the Sound Kit to start a new jam.")
        }
    }

    private var loopLibrary: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("YOUR LOOPS")
                    .font(.caption.weight(.semibold))
                    .tracking(1.1)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                if viewModel.isLoading && !viewModel.loops.isEmpty {
                    ProgressView()
                        .controlSize(.small)
                        .accessibilityLabel("Refreshing loops")
                }
            }

            if viewModel.isLoading && viewModel.loops.isEmpty {
                HStack(spacing: 10) {
                    ProgressView()
                    Text("Loading your loops")
                        .font(.subheadline)
                        .foregroundStyle(HomeTextStyle.secondary)
                }
                .frame(minHeight: 44, alignment: .leading)
            } else if viewModel.loops.isEmpty {
                if let errorMessage = viewModel.errorMessage {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(errorMessage)
                            .font(.body)
                            .foregroundStyle(HomeTextStyle.secondary)
                        retryButton(title: "Try again", controlSize: .regular)
                    }
                } else {
                    Text("Your first loop will live here.")
                        .font(.body)
                        .foregroundStyle(HomeTextStyle.secondary)
                        .frame(minHeight: 44, alignment: .leading)
                }
            } else {
                VStack(spacing: 0) {
                    ForEach(viewModel.loops) { loop in
                        Button {
                            onOpenLoop(loop.id)
                        } label: {
                            LoopRow(loop: loop)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(loop.accessibilityDescription)
                        .accessibilityIdentifier("home.loop.\(loop.id.uuidString)")
                        Divider()
                    }
                }
                if let errorMessage = viewModel.errorMessage {
                    HStack(alignment: .center, spacing: 12) {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(HomeTextStyle.secondary)
                        Spacer(minLength: 4)
                        retryButton(title: "Retry", controlSize: .small)
                    }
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
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        .accessibilityIdentifier("home.retryLibrary")
        .accessibilityHint("Retries loading your saved loops.")
    }

    private var controlGuideLink: some View {
        Button(action: onOpenControlGuide) {
            HStack {
                Text("Learn the controls")
                    .font(.subheadline.weight(.medium))
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.footnote.weight(.medium))
                    .accessibilityHidden(true)
            }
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
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(loop.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
                Text("\(loop.kitName) · \(loop.formattedDuration)")
                    .font(.subheadline)
                    .foregroundStyle(HomeTextStyle.secondary)
                Text(loop.createdAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(HomeTextStyle.secondary)
            }
            Spacer(minLength: 8)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
    }
}
