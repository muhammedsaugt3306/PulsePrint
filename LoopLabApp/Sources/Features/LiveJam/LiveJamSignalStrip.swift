import SwiftUI

struct LiveJamSignalStrip: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let pulseValue: String
    let breathValue: String
    let chestValue: String
    let abdomenValue: String

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(spacing: 0) {
                    signalCell(name: "Pulse", value: pulseValue, target: "DRUMS", symbol: "heart.fill", id: "liveJam.pulseSignal")
                    horizontalSeparator
                    signalCell(name: "Breath", value: breathValue, target: "KEYS PHRASE", symbol: "wind", id: "liveJam.breathSignal")
                    horizontalSeparator
                    signalCell(name: "Chest", value: chestValue, target: "KEYS TONE", symbol: "waveform.path", id: "liveJam.chestSignal")
                    horizontalSeparator
                    signalCell(name: "Abdomen", value: abdomenValue, target: "BASS", symbol: "waveform.path", id: "liveJam.abdomenSignal")
                }
            } else {
                VStack(spacing: 5) {
                    HStack(spacing: 0) {
                        signalCell(name: "Pulse", value: pulseValue, target: "DRUMS", symbol: "heart.fill", id: "liveJam.pulseSignal")
                        verticalSeparator
                        signalCell(name: "Breath", value: breathValue, target: "KEYS PHRASE", symbol: "wind", id: "liveJam.breathSignal")
                    }
                    horizontalSeparator
                    HStack(spacing: 0) {
                        signalCell(name: "Chest", value: chestValue, target: "KEYS TONE", symbol: "waveform.path", id: "liveJam.chestSignal")
                        verticalSeparator
                        signalCell(name: "Abdomen", value: abdomenValue, target: "BASS", symbol: "waveform.path", id: "liveJam.abdomenSignal")
                    }
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            LoopLabTheme.secondarySurface,
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
    }

    private var verticalSeparator: some View {
        Rectangle()
            .fill(Color(uiColor: .separator))
            .frame(width: 1, height: 34)
            .padding(.horizontal, 6)
    }

    private var horizontalSeparator: some View {
        Rectangle()
            .fill(Color(uiColor: .separator))
            .frame(height: 1)
            .padding(.vertical, 5)
    }

    private func accessibleTargetName(_ target: String) -> String {
        switch target {
        case "DRUMS": return "Drums"
        case "KEYS PHRASE": return "Keys phrase"
        case "KEYS TONE": return "Keys tone"
        case "BASS": return "Bass"
        default: return target.capitalized
        }
    }

    private func signalCell(
        name: String,
        value: String,
        target: String,
        symbol: String,
        id: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 5) {
                Image(systemName: symbol)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .accessibilityHidden(true)
                Text(name.uppercased())
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(LoopLabTheme.primaryText)
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? 2 : 1)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(LoopLabTheme.primaryText)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Text(target)
                .font(.caption2.weight(.medium))
                .foregroundStyle(LoopLabTheme.secondaryText)
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? 2 : 1)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: 66, alignment: .leading)
        .padding(.horizontal, 4)
        .background(LoopLabTheme.secondarySurface)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(name). \(value). Signal target: \(accessibleTargetName(target))")
        .accessibilityIdentifier(id)
    }
}
