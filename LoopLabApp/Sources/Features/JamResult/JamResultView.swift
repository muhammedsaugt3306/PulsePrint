import Foundation
import SwiftUI
import LoopLabCore

struct JamResultView: View {
    @Environment(\.colorScheme) private var colorScheme

    @Bindable var resultStore: JamResultStore
    let resultID: UUID
    let onDone: () -> Void

    private var result: FinishedJamSnapshot? {
        resultStore.result(id: resultID)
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
            doneFooter
        }
    }

    private func resultContent(_ result: FinishedJamSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 26) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Your loop is ready to review")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("jamResult.heading")

                Text(result.selectedKit.rawValue)
                    .font(.headline)
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .accessibilityIdentifier("jamResult.kit")

                Text("Not saved yet")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .accessibilityIdentifier("jamResult.saveStatus")

                Text("This result is temporary until saving is connected.")
                    .font(.body)
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }

            facts(result)
            openingPattern(result)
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
                Text("The first bar of the composition you just finished.")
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

    private var doneFooter: some View {
        Button(action: onDone) {
            Text("Done")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 50)
        }
        .buttonStyle(JamResultDoneButtonStyle())
        .accessibilityIdentifier("jamResult.done")
        .accessibilityHint("Returns to Home and clears this temporary result.")
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .frame(maxWidth: 608)
        .frame(maxWidth: .infinity)
        .background(AccessibleSemanticColors.background(for: colorScheme))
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

private struct JamResultDoneButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(Color.white)
            .background(
                configuration.isPressed ? LoopLabTheme.pressedBlue : LoopLabTheme.actionBlue,
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
    }
}
