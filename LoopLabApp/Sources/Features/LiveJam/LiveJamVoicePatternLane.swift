import SwiftUI
import LoopLabCore

struct LiveJamVoicePatternLane: View {
    let voice: InstrumentVoice
    let events: [MusicalEvent]
    let currentStep: Int?
    let isAudible: Bool

    private var activeSteps: Set<Int> { Set(events.map(\.step)) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(voice.displayName)
                .font(.headline)
                .foregroundStyle(LoopLabTheme.primaryText)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 7) {
                ForEach(0..<4, id: \.self) { beat in
                    HStack(spacing: 4) {
                        ForEach(0..<4, id: \.self) { localStep in
                            let step = beat * 4 + localStep
                            let hit = activeSteps.contains(step) && isAudible
                            let sounding = currentStep == step && hit
                            Capsule()
                                .fill(hit ? LoopLabTheme.interactiveBlue : LoopLabTheme.secondaryText.opacity(0.17))
                                .frame(maxWidth: .infinity)
                                .frame(height: sounding ? 24 : (hit ? 20 : 17))
                                .opacity(sounding ? 1 : (hit ? 0.8 : 1))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    if beat != 3 {
                        Rectangle()
                            .fill(LoopLabTheme.secondaryText.opacity(0.20))
                            .frame(width: 1, height: 25)
                    }
                }
            }
            .frame(height: 26)
            .accessibilityHidden(true)
        }
        .padding(.vertical, 3)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(voice.displayName) pattern")
        .accessibilityValue("\(activeSteps.count) hits in current bar" + (isAudible ? "" : ", muted"))
        .accessibilityIdentifier("liveJam.voice.\(voice.rawValue)")
    }
}
