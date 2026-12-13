import Foundation
import SwiftUI
import LoopLabCore

struct JamResultView: View {
    @Environment(\.colorScheme) private var colorScheme

    @Bindable var resultStore: JamResultStore
    let resultID: UUID
    let onSave: () async -> Void
    let onDone: () -> Void

    private var result: FinishedJamSnapshot? {
        resultStore.result(id: resultID)
    }

    private var saveState: JamResultSaveState {
        resultStore.saveState(id: resultID) ?? .notSaved
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                if let result {
                    resultContent(result)
                } else {
                    unavailableContent
                }
            }
            .frame(maxWidth: 560, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 28)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .background(AccessibleSemanticColors.background(for: colorScheme))
        .scrollIndicators(.hidden)
        .accessibilityIdentifier("jamResult.scroll")
        .navigationTitle("Your Loop")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            actionFooter
        }
    }

    private func resultContent(_ result: FinishedJamSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 26) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Here’s your loop")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("jamResult.heading")

                Text(result.selectedKit.rawValue)
                    .font(.headline)
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .accessibilityIdentifier("jamResult.kit")

                saveStatusView
            }

            facts(result)
            openingPattern(result)
        }
    }

    @ViewBuilder
    private var saveStatusView: some View {
        HStack(alignment: .top, spacing: 12) {
            Group {
                switch saveState {
                case .saving:
                    ProgressView()
                        .controlSize(.small)
                        .tint(LoopLabTheme.interactiveBlue)
                case .saved:
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(LoopLabTheme.interactiveBlue)
                case .failed:
                    Image(systemName: "exclamationmark.circle")
                        .foregroundStyle(LoopLabTheme.primaryText)
                case .notSaved:
                    Image(systemName: "bookmark")
                        .foregroundStyle(LoopLabTheme.interactiveBlue)
                }
            }
            .font(.system(size: 17, weight: .semibold))
            .frame(width: 34, height: 34)
            .background(
                saveState == .notSaved || saveState == .saving
                    ? LoopLabTheme.brandTint
                    : LoopLabTheme.secondarySurface,
                in: RoundedRectangle(cornerRadius: 10, style: .continuous)
            )
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text(saveStatusTitle)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("jamResult.saveStatus")

                Text(saveStatusMessage)
                    .font(.body)
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("jamResult.saveMessage")
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var saveStatusTitle: String {
        switch saveState {
        case .notSaved:
            return "Not saved yet"
        case .saving:
            return "Saving…"
        case .saved:
            return "Saved to your library"
        case .failed:
            return "Couldn’t save"
        }
    }

    private var saveStatusMessage: String {
        switch saveState {
        case .notSaved:
            return "Save this loop to keep it in your library."
        case .saving:
            return "Keeping the exact loop you just made."
        case .saved:
            return "You’ll find it on Home."
        case .failed:
            return "Your loop is still here. Try again."
        }
    }

    private func facts(_ result: FinishedJamSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel("LOOP DETAILS", identifier: "jamResult.detailsHeading")
            factRow(label: "Duration", value: durationText(result), identifier: "jamResult.duration")
            factRow(label: "Bars", value: "\(result.composition.bars)", identifier: "jamResult.bars")
            factRow(label: "Tempo", value: tempoText(result), identifier: "jamResult.tempo")
            factRow(
                label: "Meter",
                value: "\(result.composition.meterNumerator)/\(result.composition.meterDenominator)",
                identifier: "jamResult.meter"
            )
        }
    }

    private func openingPattern(_ result: FinishedJamSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                sectionLabel("OPENING BAR", identifier: "jamResult.arrangementHeading")
                Text("The opening pattern from the loop you just made.")
                    .font(.subheadline)
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }

            JamResultTrackLane(
                track: .percussion,
                title: "Drums",
                systemImage: "music.note",
                activeSteps: result.steps(for: .percussion, bar: 0)
            )
            JamResultTrackLane(
                track: .bass,
                title: "Bass",
                systemImage: "waveform",
                activeSteps: result.steps(for: .bass, bar: 0)
            )
            JamResultTrackLane(
                track: .keys,
                title: "Keys / melody",
                systemImage: "pianokeys",
                activeSteps: result.steps(for: .keys, bar: 0)
            )
        }
    }

    private func factRow(label: String, value: String, identifier: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 16) {
            Text(label)
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
            Spacer(minLength: 8)
            Text(value)
                .font(.body.weight(.semibold))
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .multilineTextAlignment(.trailing)
                .accessibilityIdentifier(identifier)
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
    }

    private func sectionLabel(_ text: String, identifier: String) -> some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .tracking(1.1)
            .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
            .accessibilityIdentifier(identifier)
            .accessibilityAddTraits(.isHeader)
    }

    private func durationText(_ result: FinishedJamSnapshot) -> String {
        let seconds = max(0, Int(result.durationSeconds.rounded()))
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }

    private func tempoText(_ result: FinishedJamSnapshot) -> String {
        let tempo = result.composition.tempoBPM
        if tempo.rounded() == tempo {
            return "\(Int(tempo)) BPM"
        }
        return String(format: "%.1f BPM", tempo)
    }

    private var unavailableContent: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("This result is no longer available.")
                .font(.title2.weight(.semibold))
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("jamResult.unavailable")

            Text("Return Home and start another jam.")
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
        }
        .frame(maxWidth: .infinity, minHeight: 160, alignment: .topLeading)
    }

    @ViewBuilder
    private var actionFooter: some View {
        VStack(spacing: 8) {
            if result == nil {
                doneButton
            } else {
                switch saveState {
                case .notSaved:
                    saveButton(title: "Save to Library", systemImage: "bookmark")
                    notNowButton
                case .saving:
                    savingButton
                case .saved:
                    doneButton
                case .failed:
                    saveButton(title: "Try again", systemImage: "arrow.clockwise")
                    notNowButton
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .frame(maxWidth: 608)
        .frame(maxWidth: .infinity)
        .background(AccessibleSemanticColors.background(for: colorScheme))
    }

    private func saveButton(title: String, systemImage: String) -> some View {
        Button {
            Task {
                await onSave()
            }
        } label: {
            Label(title, systemImage: systemImage)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 50)
        }
        .buttonStyle(JamResultPrimaryButtonStyle())
        .accessibilityIdentifier("jamResult.save")
        .accessibilityHint("Saves this exact loop to your local library.")
    }

    private var savingButton: some View {
        Button(action: {}) {
            HStack(spacing: 10) {
                ProgressView()
                    .controlSize(.small)
                    .tint(.white)
                    .accessibilityHidden(true)
                Text("Saving…")
                    .font(.headline)
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 50)
        }
        .buttonStyle(JamResultPrimaryButtonStyle())
        .disabled(true)
        .accessibilityIdentifier("jamResult.save")
        .accessibilityLabel("Saving")
        .accessibilityHint("Wait while this loop is saved to your local library.")
    }

    private var doneButton: some View {
        Button(action: onDone) {
            Label("Done", systemImage: "checkmark")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 50)
        }
        .buttonStyle(JamResultPrimaryButtonStyle())
        .accessibilityIdentifier("jamResult.done")
        .accessibilityHint("Returns to Home.")
    }

    private var notNowButton: some View {
        Button("Not now", action: onDone)
            .font(.body.weight(.medium))
            .foregroundStyle(LoopLabTheme.interactiveBlue)
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
            .buttonStyle(.plain)
            .accessibilityIdentifier("jamResult.notNow")
            .accessibilityHint("Returns Home without saving this loop.")
    }
}

private struct JamResultTrackLane: View {
    let track: InstrumentTrack
    let title: String
    let systemImage: String
    let activeSteps: [Int]

    private var activeStepSet: Set<Int> {
        Set(activeSteps)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: systemImage)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .frame(width: 34, height: 34)
                    .background(
                        LoopLabTheme.brandTint,
                        in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                    )
                    .accessibilityHidden(true)

                Text(title)
                    .font(.headline)
                    .foregroundStyle(LoopLabTheme.primaryText)
            }

            HStack(spacing: 7) {
                ForEach(0..<4, id: \.self) { beat in
                    HStack(spacing: 3) {
                        ForEach(0..<4, id: \.self) { localStep in
                            let step = beat * 4 + localStep
                            RoundedRectangle(cornerRadius: 3, style: .continuous)
                                .fill(
                                    activeStepSet.contains(step)
                                        ? LoopLabTheme.interactiveBlue.opacity(0.68)
                                        : LoopLabTheme.secondarySurface
                                )
                                .frame(maxWidth: .infinity)
                                .frame(height: 12)
                                .accessibilityHidden(true)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(title) opening pattern")
            .accessibilityValue("\(activeSteps.count) active steps")
            .accessibilityIdentifier("jamResult.track.\(track.rawValue)")
        }
    }
}

private struct JamResultPrimaryButtonStyle: ButtonStyle {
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
