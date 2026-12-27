import SwiftUI

/// The approved compact readout. Numeric labels and traces use accepted SDK
/// values only: no interpolated sensor values, placeholder waves or animations.
struct LiveJamSignalStrip: View, Equatable {
    nonisolated static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.pulseValue == rhs.pulseValue && lhs.breathValue == rhs.breathValue
            && lhs.chestValue == rhs.chestValue && lhs.abdomenValue == rhs.abdomenValue
            && lhs.expressionValue == rhs.expressionValue && lhs.chestTrace == rhs.chestTrace
            && lhs.abdomenTrace == rhs.abdomenTrace && Int(lhs.now) == Int(rhs.now)
    }
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    let pulseValue: String
    let breathValue: String
    let chestValue: String
    let abdomenValue: String
    let expressionValue: String
    let chestTrace: [SensingSampleRecord<Double>]
    let abdomenTrace: [SensingSampleRecord<Double>]
    let now: TimeInterval

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 7) {
                    pulse
                    breath
                }
            } else {
                HStack(alignment: .top, spacing: 8) {
                    pulse.frame(maxWidth: .infinity, alignment: .leading)
                    Rectangle()
                        .fill(LoopLabTheme.secondaryText.opacity(0.22))
                        .frame(width: 1, height: 30)
                        .accessibilityHidden(true)
                    breath.frame(maxWidth: .infinity, alignment: .leading)
                }
            }

            movement("Chest", value: chestValue, trace: chestTrace,
                     target: "Keys tone", id: "liveJam.chestSignal")
            movement("Abdomen", value: abdomenValue, trace: abdomenTrace,
                     target: "Bass", id: "liveJam.abdomenSignal")
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                label("Expression")
                Spacer(minLength: 0)
                Text(expressionValue)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(LoopLabTheme.primaryText)
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                    .minimumScaleFactor(0.8)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Expression. \(expressionValue). Signal target: Keys / drums")
            .accessibilityIdentifier("liveJam.expressionSignal")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var pulse: some View {
        measurement("Pulse", value: pulseValue, visibleValue: pulseValue.hasSuffix("BPM")
                    ? pulseValue.replacingOccurrences(of: "BPM", with: "bpm") : displayStatus(pulseValue),
                    target: "Drums", id: "liveJam.pulseSignal")
    }

    private var breath: some View {
        measurement("Breath", value: breathValue, visibleValue: breathValue.hasSuffix("/ min")
                    ? breathValue.replacingOccurrences(of: "/ min", with: "/min") : displayStatus(breathValue),
                    target: "Keys phrase", id: "liveJam.breathSignal")
    }

    private func measurement(_ name: String, value: String, visibleValue: String,
                             target: String, id: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            label(name)
            Text(visibleValue)
                .font(.headline.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(LoopLabTheme.primaryText)
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                .minimumScaleFactor(0.72)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(name). \(value). Signal target: \(target)")
        .accessibilityIdentifier(id)
    }

    private func movement(_ name: String, value: String, trace: [SensingSampleRecord<Double>],
                          target: String, id: String) -> some View {
        let points = value == "Live" ? LiveJamTraceProjection.points(from: trace, now: now) : []
        return HStack(alignment: .center, spacing: 7) {
            label(name)
            Spacer(minLength: 4)
            ZStack(alignment: .trailing) {
                Text("Waiting")
                    .font(.caption.weight(.semibold))
                    .hidden()
                    .accessibilityHidden(true)
                if points.count >= 2 {
                    LiveJamTraceWaveform(points: points)
                        .frame(width: 60, height: 16)
                        .accessibilityHidden(true)
                } else {
                    Text(value == "Live" ? "Live" : displayStatus(value))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(LoopLabTheme.primaryText)
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                }
            }

        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(name). \(value). Signal target: \(target)")
        .accessibilityIdentifier(id)
    }

    private func displayStatus(_ value: String) -> String {
        if value == "Not connected" || value == "Unavailable" || value == "Movement unavailable" {
            return "Offline"
        }
        return "Waiting"
    }

    private func label(_ name: String) -> some View {
        Text(name)
            .font(.caption.weight(.medium))
            .foregroundStyle(LoopLabTheme.secondaryText)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Time-positioned, normalized visual samples, not a medical amplitude or
/// a generated waveform. Invalid/stale/flat data has no rendered path.
enum LiveJamTraceProjection {
    static func points(from records: [SensingSampleRecord<Double>], now: TimeInterval) -> [CGPoint] {
        guard now.isFinite else { return [] }
        let accepted = records.filter {
            $0.stable && $0.value.isFinite && $0.timestamp.isFinite
                && $0.timestamp <= now && now - $0.timestamp <= 6
        }.sorted { $0.timestamp < $1.timestamp }
        guard accepted.count >= 6, let first = accepted.first, let last = accepted.last,
              now - last.timestamp <= 1.5, last.timestamp > first.timestamp,
              let minimum = accepted.map(\.value).min(), let maximum = accepted.map(\.value).max(),
              (maximum - minimum).isFinite, maximum - minimum > 1e-9 else { return [] }
        let span = last.timestamp - first.timestamp
        let range = maximum - minimum
        return accepted.map { sample in
            CGPoint(x: CGFloat((sample.timestamp - first.timestamp) / span),
                    y: CGFloat(1 - (sample.value - minimum) / range))
        }
    }
}

private struct LiveJamTraceWaveform: View {
    let points: [CGPoint]

    var body: some View {
        GeometryReader { proxy in
            Path { path in
                let width = max(proxy.size.width - 3, 0)
                let height = max(proxy.size.height - 3, 0)
                for (index, point) in points.enumerated() {
                    let p = CGPoint(x: 1.5 + point.x * width, y: 1.5 + point.y * height)
                    if index == 0 { path.move(to: p) }
                    else { path.addLine(to: p) }
                }
            }
            .stroke(LoopLabTheme.interactiveBlue, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
        }
    }
}
