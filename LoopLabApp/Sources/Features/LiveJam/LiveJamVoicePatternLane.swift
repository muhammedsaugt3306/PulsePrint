import SwiftUI
import LoopLabCore

struct LiveJamVoicePatternLane: View {
    let voice: InstrumentVoice
    let events: [MusicalEvent]
    let currentStep: Int?

    private var activeSteps: Set<Int> {
        Set(events.map(\.step))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(voice.displayName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(LoopLabTheme.primaryText)
                Spacer(minLength: 4)
                Text("\(events.count) hits")
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(LoopLabTheme.secondaryText)
            }

            HStack(spacing: 4) {
                ForEach(0..<Composition.stepsPerBar, id: \.self) { step in
                    let isActive = activeSteps.contains(step)
                    let isPlayhead = currentStep == step
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(isActive ? LoopLabTheme.interactiveBlue : LoopLabTheme.secondarySurface)
                        .frame(maxWidth: .infinity)
                        .frame(height: isPlayhead ? 18 : (isActive ? 13 : 7))
                        .overlay {
                            RoundedRectangle(cornerRadius: 3, style: .continuous)
                                .stroke(isPlayhead ? LoopLabTheme.actionBlue : Color.clear, lineWidth: 1.5)
                        }
                        .accessibilityHidden(true)
                }
            }
            .frame(minHeight: 22)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(voice.displayName) pattern")
        .accessibilityValue(accessibilityValue)
        .accessibilityIdentifier("liveJam.voice.\(voice.rawValue)")
    }

    private var accessibilityValue: String {
        var parts = ["\(events.count) hits in current bar"]
        if let currentStep {
            parts.append("Playhead at step \(currentStep + 1) of \(Composition.stepsPerBar)")
        }
        return parts.joined(separator: ". ")
    }
}
