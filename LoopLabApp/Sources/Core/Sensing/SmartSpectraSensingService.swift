import Foundation
import LoopLabCore
import Observation
import SmartSpectra

/// The single Loop Lab owner for SmartSpectra lifecycle and SDK-to-domain translation.
///
/// Production UI may start this service only after explicit camera consent. Raw camera
/// frames are never persisted by Loop Lab, preview output is disabled, and SDK telemetry
/// remains disabled before every session start.
@MainActor
@Observable
final class SmartSpectraSensingService {
    private let sdk: SmartSpectraSDK
    private var activeCaptureSessionID: UUID?
    private var snapshotAccumulator = SensingSnapshotAccumulator()

    private(set) var phase: SensingServicePhase = .configured
    private(set) var lastFailure: SensingFailure?
    private(set) var signalSnapshot = SensingSignalSnapshot(
        pulseRate: nil,
        breathingRate: nil,
        chestTrace: nil,
        abdomenTrace: nil,
        expression: nil,
        validation: nil
    )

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

    /// Starts one explicit, consented front-camera sensing session.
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

        let sessionID = UUID()
        activeCaptureSessionID = sessionID
        snapshotAccumulator.beginSession(sessionID)
        signalSnapshot = snapshotAccumulator.snapshot(validation: nil)
        lastFailure = nil

        applyPrivacyFirstConfiguration()
        sdk.config.apiKey = trimmedKey

        do {
            // reset() clears any retained SDK output from a previous run while
            // preserving configuration and the selected input source.
            try await sdk.reset()
            guard activeCaptureSessionID == sessionID else { return false }

            try sdk.useCamera(.front)
            observeSDKState(for: sessionID)
            phase = .starting

            try await sdk.start()
            guard activeCaptureSessionID == sessionID else { return false }

            consumeCurrentMetrics(for: sessionID)
            refreshLifecycleFromSDK()
            if phase == .running {
                lastFailure = nil
            }
            return phase == .running
        } catch let error as SmartSpectraError {
            guard activeCaptureSessionID == sessionID else { return false }
            endCaptureSession(sessionID)
            record(error)
            return false
        } catch {
            guard activeCaptureSessionID == sessionID else { return false }
            endCaptureSession(sessionID)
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
        if phase == .stopping {
            return
        }

        let sessionID = activeCaptureSessionID
        guard sdk.processingStatus != .idle else {
            if let sessionID {
                endCaptureSession(sessionID)
            }
            phase = .configured
            lastFailure = nil
            return
        }

        phase = .stopping
        do {
            try await sdk.stop()
            if let sessionID {
                endCaptureSession(sessionID)
            }
            phase = .configured
            lastFailure = nil
        } catch let error as SmartSpectraError {
            refreshLifecycleFromSDK()
            if let sessionID,
               sdk.processingStatus == .idle || sdk.processingStatus == .error {
                endCaptureSession(sessionID)
            }
            record(error)
        } catch {
            refreshLifecycleFromSDK()
            if let sessionID,
               sdk.processingStatus == .idle || sdk.processingStatus == .error {
                endCaptureSession(sessionID)
            }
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

        if activeCaptureSessionID != nil {
            signalSnapshot = snapshotAccumulator.snapshot(
                validation: validationSnapshot()
            )
        }
    }

    func latestSnapshot() -> SensingSignalSnapshot {
        if let sessionID = activeCaptureSessionID {
            consumeCurrentMetrics(for: sessionID)
        }
        signalSnapshot = snapshotAccumulator.snapshot(
            validation: validationSnapshot()
        )
        return signalSnapshot
    }

    private func observeSDKState(for sessionID: UUID) {
        // SmartSpectraSDK is @Observable. Outside a SwiftUI View, observation is
        // one-shot, so re-arm it after every change as Presage documents.
        withObservationTracking {
            _ = sdk.metrics
            _ = sdk.validationStatus
            _ = sdk.processingStatus
            _ = sdk.error
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                guard let self, self.activeCaptureSessionID == sessionID else { return }
                self.consumeCurrentMetrics(for: sessionID)
                self.refreshLifecycleFromSDK()
                self.observeSDKState(for: sessionID)
            }
        }
    }

    private func consumeCurrentMetrics(for sessionID: UUID) {
        guard activeCaptureSessionID == sessionID,
              let metrics = sdk.metrics else {
            return
        }

        // The SDK publishes incremental payloads. Process every sample in each
        // delivered array and retain the latest accepted timestamp per metric.
        for sample in metrics.cardio.pulseRate {
            snapshotAccumulator.consume(
                for: sessionID,
                pulseRate: mapMeasurementWithConfidence(sample)
            )
        }
        for sample in metrics.breathing.rate {
            snapshotAccumulator.consume(
                for: sessionID,
                breathingRate: mapMeasurementWithConfidence(sample)
            )
        }
        for sample in metrics.breathing.upperTrace {
            snapshotAccumulator.consume(
                for: sessionID,
                chestTrace: mapMeasurement(sample)
            )
        }
        for sample in metrics.breathing.lowerTrace {
            snapshotAccumulator.consume(
                for: sessionID,
                abdomenTrace: mapMeasurement(sample)
            )
        }
        for sample in metrics.face.expression {
            snapshotAccumulator.consume(
                for: sessionID,
                expression: mapExpression(sample)
            )
        }

        signalSnapshot = snapshotAccumulator.snapshot(
            validation: validationSnapshot()
        )
    }

    private func endCaptureSession(_ sessionID: UUID) {
        guard activeCaptureSessionID == sessionID else { return }
        snapshotAccumulator.endSession(sessionID)
        activeCaptureSessionID = nil
        signalSnapshot = snapshotAccumulator.snapshot(validation: nil)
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

    /// SmartSpectra v3.5.0 timestamps are microseconds since the Unix epoch.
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
