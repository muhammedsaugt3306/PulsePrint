import Foundation
import LoopLabCore
import Observation
import SmartSpectra

/// The single Loop Lab owner for SmartSpectra lifecycle and SDK-to-domain translation.
///
/// M03.1 links and configures the SDK but does not wire `start(apiKey:)` to production UI.
/// Camera capture remains physically gated until the device-bootstrap smoke is confirmed.
@MainActor
@Observable
final class SmartSpectraSensingService {
    private let sdk: SmartSpectraSDK

    private(set) var phase: SensingServicePhase = .configured
    private(set) var lastFailure: SensingFailure?

    let configurationSummary = SensingConfigurationSummary(
        telemetryEnabled: false,
        imageOutputEnabled: false,
        requestedMetrics: [
            .chestBreathing,
            .abdomenBreathing,
            .breathingRate,
            .pulseRate,
            .expressions,
        ]
    )

    init(sdk: SmartSpectraSDK = .shared) {
        self.sdk = sdk
        applyPrivacyFirstConfiguration()
    }

    var sdkVersion: String {
        SmartSpectraSDK.version
    }

    var isCaptureActive: Bool {
        switch sdk.processingStatus {
        case .starting, .running, .stopping:
            return true
        case .idle, .error:
            return false
        @unknown default:
            return false
        }
    }

    /// Development-proof entry point only. No production view calls this in M03.1.
    @discardableResult
    func start(apiKey: String) async -> Bool {
        let trimmedKey = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedKey.isEmpty else {
            record(
                SensingFailure(
                    code: .missingCredential,
                    message: "SmartSpectra credential is not configured.",
                    retryable: false
                )
            )
            return false
        }

        guard sdk.processingStatus == .idle else {
            record(
                SensingFailure(
                    code: .invalidState,
                    message: "SmartSpectra can only start from the idle state.",
                    retryable: true
                )
            )
            return false
        }

        applyPrivacyFirstConfiguration()
        sdk.config.apiKey = trimmedKey

        do {
            try sdk.useCamera(.front)
            phase = .starting
            try await sdk.start()
            refreshLifecycleFromSDK()
            return phase == .running
        } catch let error as SmartSpectraError {
            record(error)
            return false
        } catch {
            record(
                SensingFailure(
                    code: .unknown,
                    message: error.localizedDescription,
                    retryable: false
                )
            )
            return false
        }
    }

    func stop() async {
        guard sdk.processingStatus != .idle else {
            phase = .configured
            lastFailure = nil
            return
        }

        phase = .stopping
        do {
            try await sdk.stop()
            phase = .configured
            lastFailure = nil
        } catch let error as SmartSpectraError {
            record(error)
        } catch {
            record(
                SensingFailure(
                    code: .unknown,
                    message: error.localizedDescription,
                    retryable: false
                )
            )
        }
    }

    func refreshLifecycleFromSDK() {
        if let error = sdk.error {
            record(error)
            return
        }

        switch sdk.processingStatus {
        case .idle:
            phase = .configured
        case .starting:
            phase = .starting
        case .running:
            phase = .running
        case .stopping:
            phase = .stopping
        case .error:
            phase = .failed
        @unknown default:
            phase = .failed
        }
    }

    func latestSnapshot() -> SensingSignalSnapshot {
        let validation = validationSnapshot()
        guard let metrics = sdk.metrics else {
            return SensingSignalSnapshot(
                pulseRate: nil,
                breathingRate: nil,
                chestTrace: nil,
                abdomenTrace: nil,
                expression: nil,
                validation: validation
            )
        }

        return SensingSignalSnapshot(
            pulseRate: metrics.cardio.pulseRate.last.map(mapMeasurementWithConfidence),
            breathingRate: metrics.breathing.rate.last.map(mapMeasurementWithConfidence),
            chestTrace: metrics.breathing.upperTrace.last.map(mapMeasurement),
            abdomenTrace: metrics.breathing.lowerTrace.last.map(mapMeasurement),
            expression: metrics.face.expression.last.map(mapExpression),
            validation: validation
        )
    }

    private func applyPrivacyFirstConfiguration() {
        sdk.config.enableTelemetry = false
        sdk.config.imageOutputEnabled = false
        sdk.config.requestedMetrics =
            SmartSpectraConfig.breathingMetrics + [
                .pulseRate,
                .expressions,
            ]
    }

    private func record(_ error: SmartSpectraError) {
        record(
            SensingFailure(
                code: mapErrorCode(error.code),
                message: error.message,
                retryable: error.retryable
            )
        )
    }

    private func record(_ failure: SensingFailure) {
        lastFailure = failure
        phase = .failed
    }

    private func validationSnapshot() -> SensingValidationSnapshot? {
        guard let status = sdk.validationStatus else { return nil }
        return SensingValidationSnapshot(
            code: mapValidationCode(status.code),
            hint: status.hint
        )
    }

    private func mapMeasurementWithConfidence(
        _ sample: SmartSpectra.MeasurementWithConfidence
    ) -> TimedSignalSample<Double> {
        TimedSignalSample(
            value: Double(sample.value),
            timestamp: timestampSeconds(sample.timestamp),
            confidence: Double(sample.confidence),
            stable: sample.stable
        )
    }

    private func mapMeasurement(
        _ sample: SmartSpectra.Measurement
    ) -> TimedSignalSample<Double> {
        TimedSignalSample(
            value: Double(sample.value),
            timestamp: timestampSeconds(sample.timestamp),
            stable: sample.stable
        )
    }

    private func mapExpression(
        _ sample: SmartSpectra.Expression
    ) -> ExpressionObservation {
        ExpressionObservation(
            timestamp: timestampSeconds(sample.timestamp),
            stable: sample.stable,
            scores: sample.scores.map { score in
                LoopLabCore.ExpressionScore(
                    kind: mapExpressionKind(score.type),
                    confidence: Double(score.confidence)
                )
            }
        )
    }

    private func timestampSeconds(_ microseconds: Int64) -> TimeInterval {
        TimeInterval(microseconds) / 1_000_000
    }

    private func mapExpressionKind(_ type: SmartSpectra.ExpressionType) -> ExpressionKind {
        switch type {
        case .angry: return .angry
        case .contempt: return .contempt
        case .disgust: return .disgust
        case .fear: return .fear
        case .happy: return .happy
        case .neutral: return .neutral
        case .sad: return .sad
        case .surprise: return .surprise
        case .unspecified, .UNRECOGNIZED(_): return .unspecified
        @unknown default: return .unspecified
        }
    }

    private func mapValidationCode(_ code: SmartSpectra.ValidationCode) -> SensingValidationCode {
        switch code {
        case .ok: return .ok
        case .noFaceFound: return .noFaceFound
        case .multipleFacesFound: return .multipleFacesFound
        case .faceNotCentered: return .faceNotCentered
        case .faceSizeOutOfRange: return .faceSizeOutOfRange
        case .tooDark: return .tooDark
        case .tooBright: return .tooBright
        case .chestNotVisible: return .chestNotVisible
        case .cameraTuning: return .cameraTuning
        case .frameRateTooLow: return .frameRateTooLow
        case .excessiveMotion: return .excessiveMotion
        case .faceTooClose: return .faceTooClose
        case .faceTooFar: return .faceTooFar
        case .faceTooHigh: return .faceTooHigh
        case .faceTooLow: return .faceTooLow
        case .faceNotForward: return .faceNotForward
        @unknown default: return .unknown
        }
    }

    private func mapErrorCode(_ code: SmartSpectraError.Code) -> SensingFailureCode {
        switch code {
        case .invalidState: return .invalidState
        case .authenticationFailed: return .authenticationFailed
        case .configurationFailed: return .configurationFailed
        case .creditExhausted: return .creditExhausted
        case .networkError: return .networkError
        case .serverError: return .serverError
        case .inputUnavailable: return .inputUnavailable
        case .processingFailed: return .processingFailed
        case .frameConversionFailed: return .frameConversionFailed
        case .nonMonotonicTimestamp: return .nonMonotonicTimestamp
        case .timestampGap: return .timestampGap
        case .metricNotAuthorized: return .metricNotAuthorized
        case .sustainedLowFrameRate: return .sustainedLowFrameRate
        @unknown default: return .unknown
        }
    }
}
