#if DEBUG
import Foundation
import LoopLabCore
import SwiftUI

/// Local-only developer surface. It exposes real SDK samples and bounded
/// in-memory diagnostics; it is excluded from Release builds.
@MainActor
struct SignalInspectorView: View {
    @Environment(\.dismiss) private var dismiss

    let sensingService: SmartSpectraSensingService

    @State private var now = Date().timeIntervalSince1970

    private var diagnostics: SensingDiagnosticsSnapshot {
        sensingService.diagnosticsSnapshot(at: now)
    }

    private var history: SensingSignalHistorySnapshot {
        sensingService.signalHistorySnapshot()
    }

    var body: some View {
        List {
            Section {
                LabeledContent("Service phase", value: phaseTitle)
                LabeledContent(
                    "Capture session",
                    value: diagnostics.isSessionActive ? "Active" : "Inactive"
                )
                LabeledContent("Session elapsed", value: formattedAge(diagnostics.sessionElapsedSeconds))
                LabeledContent(
                    "Requested channels",
                    value: "\(sensingService.configurationSummary.requestedMetrics.count)"
                )

                if let validation = diagnostics.validation {
                    LabeledContent("SDK validation", value: validation.code.title)
                    if !validation.hint.isEmpty {
                        Text(validation.hint)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text("Waiting for the SDK validation status.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                if history.pulseRate.isEmpty,
                   history.breathingRate.isEmpty,
                   history.chestTrace.isEmpty,
                   history.abdomenTrace.isEmpty,
                   history.expression.isEmpty {
                    Text("No sensor samples received yet.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("signalInspector.noSamples")
                }
            } header: {
                Text("Capture")
            }

            metricSection(
                "Pulse rate",
                identifier: "signalInspector.metric.pulseRate",
                diagnostic: diagnostics.diagnostics(for: .pulseRate),
                latestValue: formattedValue(
                    diagnostics.diagnostics(for: .pulseRate)?.latestValue,
                    suffix: " BPM"
                ),
                audioRoute: "Pulse → Drums",
                records: history.pulseRate
            )

            metricSection(
                "Breathing rate",
                identifier: "signalInspector.metric.breathingRate",
                diagnostic: diagnostics.diagnostics(for: .breathingRate),
                latestValue: formattedValue(
                    diagnostics.diagnostics(for: .breathingRate)?.latestValue,
                    suffix: " breaths/min"
                ),
                audioRoute: "Breathing rate → Keys",
                records: history.breathingRate
            )

            metricSection(
                "Chest breathing trace",
                identifier: "signalInspector.metric.chestTrace",
                diagnostic: diagnostics.diagnostics(for: .chestBreathing),
                latestValue: formattedValue(
                    diagnostics.diagnostics(for: .chestBreathing)?.latestValue,
                    suffix: ""
                ),
                audioRoute: "Quality-gated chest trace → Keys filter",
                records: history.chestTrace
            )

            metricSection(
                "Abdominal breathing trace",
                identifier: "signalInspector.metric.abdomenTrace",
                diagnostic: diagnostics.diagnostics(for: .abdomenBreathing),
                latestValue: formattedValue(
                    diagnostics.diagnostics(for: .abdomenBreathing)?.latestValue,
                    suffix: ""
                ),
                audioRoute: "Quality-gated abdominal trace → Bass phrase and expression",
                records: history.abdomenTrace
            )

            expressionSection

            Section("Interpretation") {
                Text("SDK sample rate is calculated from sample timestamps. App receive rate records when Loop Lab consumed a new sample. A batch containing several samples counts as one delivery.")
                Text("Stale thresholds are diagnostic heuristics based on observed cadence, not Presage guarantees or production music gates.")
                Text("Passing signal diagnostics does not prove that the audio engine applied a musical change; current music wiring is shown separately.")
                Text("Expression scores are SDK classifications, not a determination of how someone feels.")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)

            Section("Data handling") {
                Text("These diagnostics remain on this device in bounded memory for the active capture session. They are cleared when sensing stops. Loop Lab does not save raw camera frames or write these signal histories to disk.")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
        .listStyle(.insetGrouped)
        .accessibilityIdentifier("signalInspector.list")
        .navigationTitle("Signal Inspector")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") {
                    dismiss()
                }
                .accessibilityIdentifier("signalInspector.done")
            }
        }
        .task {
            while !Task.isCancelled {
                now = Date().timeIntervalSince1970
                do {
                    try await Task.sleep(for: .seconds(1))
                } catch {
                    return
                }
            }
        }
    }

    private var phaseTitle: String {
        switch sensingService.phase {
        case .configured: "Configured"
        case .starting: "Starting"
        case .retrying: "Retrying"
        case .running: "Running"
        case .stopping: "Stopping"
        case .failed: "Failed"
        }
    }

    private func metricSection(
        _ title: String,
        identifier: String,
        diagnostic: SensingMetricDiagnostics?,
        latestValue: String,
        audioRoute: String,
        records: [SensingSampleRecord<Double>]
    ) -> some View {
        Section {
            if let diagnostic {
                commonMetricRows(diagnostic)
                LabeledContent("Latest value", value: latestValue)
                LabeledContent("Current music wiring", value: audioRoute)
                if !records.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Recent SDK values")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(
                            records.suffix(8)
                                .map { formattedRawValue($0.value) }
                                .joined(separator: " · ")
                        )
                        .font(.footnote.monospacedDigit())
                        .fixedSize(horizontal: false, vertical: true)
                    }
                }
            } else {
                Text("No diagnostics available.")
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text(title)
                .accessibilityIdentifier(identifier)
        }
    }

    private var expressionSection: some View {
        Section {
            if let diagnostic = diagnostics.diagnostics(for: .expressions) {
                commonMetricRows(diagnostic)
                LabeledContent("Current music wiring", value: "Stable Happy → LIFT · Stable Surprise → SPARK")
                LabeledContent(
                    "Top SDK class",
                    value: diagnostic.latestExpressionKind?.rawValue.capitalized ?? "No class"
                )
                LabeledContent("Top score", value: formattedConfidence(diagnostic.confidence))
            }

            if let latest = history.expression.last {
                ForEach(
                    latest.value.sorted { $0.confidence > $1.confidence },
                    id: \.kind.rawValue
                ) { score in
                    LabeledContent(
                        score.kind.rawValue.capitalized,
                        value: formattedConfidence(score.confidence)
                    )
                }
            } else {
                Text("No expression scores received.")
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text("Facial expression scores")
                .accessibilityIdentifier("signalInspector.metric.expressions")
        }
    }

    @ViewBuilder
    private func commonMetricRows(_ diagnostic: SensingMetricDiagnostics) -> some View {
        LabeledContent("Signal status", value: diagnostic.status.title)
        LabeledContent("SDK sample rate", value: formattedRate(diagnostic.sampleRateHz))
        LabeledContent("App receive rate", value: formattedRate(diagnostic.deliveryRateHz))
        LabeledContent("Sample age", value: formattedAge(diagnostic.latestSampleAgeSeconds))
        LabeledContent("Delivery age", value: formattedAge(diagnostic.latestDeliveryAgeSeconds))
        LabeledContent("Confidence", value: formattedConfidence(diagnostic.confidence))
        LabeledContent(
            "App confidence gate",
            value: formattedConfidenceGate(diagnostic.minimumConfidenceRequired)
        )
        LabeledContent(
            "Stable",
            value: diagnostic.stable.map { $0 ? "Yes" : "No" } ?? "No sample"
        )
        LabeledContent(
            "History buffer",
            value: "\(diagnostic.bufferedSampleCount) / \(diagnostic.historyCapacity)"
        )
        LabeledContent("Total samples", value: "\(diagnostic.totalAcceptedSampleCount)")
        LabeledContent(
            "Diagnostic stale after",
            value: formattedAge(diagnostic.staleAfterSeconds)
        )
    }

    private func formattedRate(_ value: Double?) -> String {
        guard let value, value.isFinite else { return "Not measured yet" }
        return String(format: "%.2f Hz", value)
    }

    private func formattedAge(_ value: TimeInterval?) -> String {
        guard let value, value.isFinite else { return "Not available" }
        if value < 1 {
            return String(format: "%.0f ms", value * 1_000)
        }
        return String(format: "%.2f s", value)
    }

    private func formattedConfidenceGate(_ value: Double?) -> String {
        guard let value else { return "Not applicable" }
        return formattedConfidence(value)
    }

    private func formattedConfidence(_ value: Double?) -> String {
        guard let value else { return "Not supplied" }
        guard value.isFinite, (0...100).contains(value) else { return "Invalid" }
        return String(format: "%.0f%%", value)
    }

    private func formattedValue(_ value: Double?, suffix: String) -> String {
        guard let value else { return "No sample" }
        guard value.isFinite else { return "Invalid value" }
        if suffix.isEmpty {
            return String(format: "%.5f", value)
        }
        return String(format: "%.1f%@", value, suffix)
    }

    private func formattedRawValue(_ value: Double) -> String {
        guard value.isFinite else { return "invalid" }
        return String(format: "%.4f", value)
    }
}

private extension SensingMetricStatus {
    var title: String {
        switch self {
        case .inactive: "Inactive"
        case .awaitingValidation: "Waiting for SDK validation"
        case .waitingForSample: "Waiting for first sample"
        case .blockedByValidation: "Blocked by camera validation"
        case .unstable: "Unstable sample"
        case .invalidValue: "Invalid value"
        case .invalidConfidence: "Invalid confidence"
        case .lowConfidence: "Below confidence threshold"
        case .futureTimestamp: "Timestamp ahead of device clock"
        case .stale: "Stale sample"
        case .ready: "Passes signal diagnostics"
        }
    }
}

private extension SensingValidationCode {
    var title: String {
        switch self {
        case .ok: "OK"
        case .noFaceFound: "No face found"
        case .multipleFacesFound: "Multiple faces found"
        case .faceNotCentered: "Face not centered"
        case .faceSizeOutOfRange: "Face size out of range"
        case .tooDark: "Too dark"
        case .tooBright: "Too bright"
        case .chestNotVisible: "Chest not visible"
        case .cameraTuning: "Camera tuning"
        case .frameRateTooLow: "Frame rate too low"
        case .excessiveMotion: "Excessive motion"
        case .faceTooClose: "Face too close"
        case .faceTooFar: "Face too far"
        case .faceTooHigh: "Face too high"
        case .faceTooLow: "Face too low"
        case .faceNotForward: "Face not forward"
        case .unknown: "Unknown"
        }
    }
}
#endif
