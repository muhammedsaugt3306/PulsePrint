import SwiftUI

struct LiveJamSignalStrip: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let pulseValue: String
    let breathValue: String
    let chestValue: String

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(spacing: 0) {
                    signalCell(name: "Pulse", value: pulseValue, target: "DRUMS", symbol: "heart.fill", id: "liveJam.pulseSignal")
                    horizontalSeparator
                    signalCell(name: "Breath", value: breathValue, target: "KEYS PHRASE", symbol: "wind", id: "liveJam.breathSignal")
                    horizontalSeparator
                    signalCell(name: "Chest", value: chestValue, target: "KEYS TONE", symbol: "waveform.path", id: "liveJam.chestSignal")
                }
            } else {
                HStack(spacing: 0) {
                    signalCell(name: "Pulse", value: pulseValue, target: "DRUMS", symbol: "heart.fill", id: "liveJam.pulseSignal")
                    verticalSeparator
                    signalCell(name: "Breath", value: breathValue, target: "KEYS PHRASE", symbol: "wind", id: "liveJam.breathSignal")
                    verticalSeparator
                    signalCell(name: "Chest", value: chestValue, target: "KEYS TONE", symbol: "waveform.path", id: "liveJam.chestSignal")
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
                    .accessibilityHidden(true)
                Text(name.uppercased())
                    .font(.caption2.weight(.bold))
                    .lineLimit(1)
            }
            .foregroundStyle(LoopLabTheme.interactiveBlue)

            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(LoopLabTheme.primaryText)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Text(target)
                .font(.caption2.weight(.medium))
                .foregroundStyle(LoopLabTheme.secondaryText)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, minHeight: 66, alignment: .leading)
        .padding(.horizontal, 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(name). \(value). Signal target: \(target == "DRUMS" ? "Drums" : target == "KEYS PHRASE" ? "Keys phrase" : "Keys tone")")
        .accessibilityIdentifier(id)
    }
}
