import Foundation
import LoopLabCore
import Observation
import SmartSpectra
import UIKit

/// The single Loop Lab owner for SmartSpectra lifecycle and SDK-to-domain translation.
///
/// Production UI may start this service only after explicit camera consent. Raw camera
/// frames are never persisted by Loop Lab, the preview is visible only in a consented session, and SDK telemetry
/// remains disabled before every session start.
@MainActor
@Observable
final class SmartSpectraSensingService {
    private let sdk: SmartSpectraSDK
    private let reliabilityPolicy: SensingReliabilityPolicy
    private var activeCaptureSessionID: UUID?
    private var startSequenceID: UUID?
    @ObservationIgnored private var thermalMonitor: Task<Void, Never>?
    @ObservationIgnored private var snapshotAccumulator = SensingSnapshotAccumulator()
    @ObservationIgnored private var latestSignalSnapshot = SensingSignalSnapshot(
        pulseRate: nil,
        breathingRate: nil,
        chestTrace: nil,
        abdomenTrace: nil,
        expression: nil,
        validation: nil
    )

    private(set) var phase: SensingServicePhase = .configured
    private(set) var lastFailure: SensingFailure?
    private(set) var connectionAttempt = 0
    private(set) var runningSince: TimeInterval?
    private(set) var signalSnapshot = SensingSignalSnapshot(
        pulseRate: nil,
        breathingRate: nil,
        chestTrace: nil,
        abdomenTrace: nil,
        expression: nil,
        validation: nil
    )

    var configurationSummary: SensingConfigurationSummary { SensingConfigurationSummary(
        telemetryEnabled: false,
        imageOutputEnabled: phase == .running && activeCaptureSessionID != nil,
        requestedMetrics: [
            .chestBreathing,
            .abdomenBreathing,
            .breathingRate,
            .pulseRate,
            .expressions,
        ]
    ) }

    /// Read directly from the existing SDK capture; never start another camera.
    var livePreviewImage: UIImage? {
        guard phase == .running, activeCaptureSessionID != nil else { return nil }
        return sdk.imageOutput
    }

    init(
        sdk: SmartSpectraSDK = .shared,
        reliabilityPolicy: SensingReliabilityPolicy = .production
    ) {
        self.sdk = sdk
        self.reliabilityPolicy = reliabilityPolicy
        applyPrivacyFirstConfiguration()
    }

    var maximumConnectionAttempts: Int {
        reliabilityPolicy.maximumStartAttempts
    }

    func signalWarmupAge(at now: TimeInterval) -> TimeInterval? {
        reliabilityPolicy.warmupLabelAge(at: now, since: runningSince)
    }

    func shouldShowWarmupNotice(at now: TimeInterval) -> Bool {
        guard let age = signalWarmupAge(at: now) else { return false }
        return age >= reliabilityPolicy.warmupNoticeAfter
    }

    func shouldShowSlowSignalNotice(at now: TimeInterval) -> Bool {
        guard let age = signalWarmupAge(at: now) else { return false }
        return age >= reliabilityPolicy.slowSignalNoticeAfter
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
    ///
    /// Transient network/server/startup failures are retried with short bounded
    /// backoff. Fatal credential/configuration errors fail immediately. Every
    /// individual SDK reset/start attempt has a hard deadline so the UI never
    /// waits forever on an online authentication or startup call.
    @discardableResult
    func start(apiKey: String) async -> Bool {
        await start(authentication: .apiKey(apiKey))
    }

    @discardableResult
    func start(authentication: SmartSpectraAuthentication) async -> Bool {
        guard ProcessInfo.processInfo.thermalState != .critical else {
            record(thermalFailure)
            return false
        }
        switch authentication {
        case .oauth:
            // The SDK loads PresageService-Info.plist from the app bundle.
            // Clear any previous API key so OAuth remains the sole auth path.
            sdk.config.apiKey = ""

        case .apiKey(let apiKey):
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
            sdk.config.apiKey = trimmedKey

        case .missingCredential:
            record(
                SensingFailure(
                    code: .missingCredential,
                    message: "SmartSpectra credential is not configured.",
                    retryable: false
                )
            )
            return false

        case .configurationFailed:
            record(
                SensingFailure(
                    code: .configurationFailed,
                    message: "SmartSpectra OAuth configuration is invalid.",
                    retryable: false
                )
            )
            return false
        }

        guard sdk.processingStatus == .idle else {
            record(
                SensingFailure(
                    code: .invalidState,
                    message: "Camera sensing is still closing. Try again in a moment.",
                    retryable: false
                )
            )
            return false
        }

        let sequenceID = UUID()
        startSequenceID = sequenceID
        defer {
            if startSequenceID == sequenceID {
                startSequenceID = nil
            }
        }

        lastFailure = nil
        runningSince = nil
        connectionAttempt = 0
        applyPrivacyFirstConfiguration()

        for attempt in 1...reliabilityPolicy.maximumStartAttempts {
            guard startSequenceID == sequenceID else { return false }
            connectionAttempt = attempt
            phase = attempt == 1 ? .starting : .retrying

            let sessionID = UUID()
            activeCaptureSessionID = sessionID
            snapshotAccumulator.beginSession(sessionID)
            latestSignalSnapshot = snapshotAccumulator.snapshot(validation: nil)
            signalSnapshot = latestSignalSnapshot

            let outcome = await performStartAttempt(
                sessionID: sessionID,
                timeout: reliabilityPolicy.startAttemptTimeout
            )
            guard startSequenceID == sequenceID else { return false }

            switch outcome {
            case .success:
                guard activeCaptureSessionID == sessionID else { return false }
                consumeCurrentMetrics(for: sessionID)
                refreshLifecycleFromSDK()
                guard phase == .running else {
                    let failure = SensingFailure(
                        code: .processingFailed,
                        message: "Camera sensing did not enter the running state.",
                        retryable: true
                    )
                    endCaptureSession(sessionID)
                    if await prepareRetryIfAllowed(failure, afterAttempt: attempt) {
                        continue
                    }
                    record(lastFailure ?? failure)
                    return false
                }

                lastFailure = nil
                runningSince = Date().timeIntervalSince1970
                monitorThermalPressure(for: sessionID)
                return true

            case .failure(let failure):
                if activeCaptureSessionID == sessionID {
                    endCaptureSession(sessionID)
                }
                if await prepareRetryIfAllowed(failure, afterAttempt: attempt) {
                    continue
                }
                record(lastFailure ?? failure)
                return false

            case .timedOut:
                if activeCaptureSessionID == sessionID {
                    endCaptureSession(sessionID)
                }
                let failure = SensingFailure(
                    code: .startupTimedOut,
                    message: "Camera sensing took too long to connect.",
                    retryable: true
                )
                if await prepareRetryIfAllowed(failure, afterAttempt: attempt) {
                    continue
                }
                record(lastFailure ?? failure)
                return false
            }
        }

        record(
            SensingFailure(
                code: .startupTimedOut,
                message: "Camera sensing could not connect after several attempts.",
                retryable: true
            )
        )
        return false
    }

    private func performStartAttempt(
        sessionID: UUID,
        timeout: Duration
    ) async -> SensingStartAttemptOutcome {
        await withCheckedContinuation { continuation in
            let gate = SensingStartAttemptGate(continuation: continuation)

            let startTask = Task { @MainActor [weak self] in
                guard let self, self.activeCaptureSessionID == sessionID else {
                    _ = gate.resolve(
                        .failure(
                            SensingFailure(
                                code: .invalidState,
                                message: "Camera sensing session changed before startup completed.",
                                retryable: false
                            )
                        )
                    )
                    return
                }

                do {
                    // reset() clears retained SDK output from a previous run.
                    // The attempt deadline covers reset + camera binding + online start.
                    try await self.sdk.reset()
                    guard self.activeCaptureSessionID == sessionID else { return }

                    self.sdk.config.imageOutputEnabled = true
                    try self.sdk.useCamera(.front)
                    self.observeSDKState(for: sessionID)
                    try await self.sdk.start()
                    guard self.activeCaptureSessionID == sessionID else { return }
                    _ = gate.resolve(.success)
                } catch let error as SmartSpectraError {
                    _ = gate.resolve(.failure(self.failure(from: error)))
                } catch is CancellationError {
                    // The timeout task owns the visible outcome.
                } catch {
                    _ = gate.resolve(
                        .failure(
                            SensingFailure(
                                code: .unknown,
                                message: error.localizedDescription,
                                retryable: true
                            )
                        )
                    )
                }
            }

            Task { @MainActor in
                do {
                    try await Task.sleep(for: timeout)
                } catch {
                    return
                }

                if gate.resolve(.timedOut) {
                    startTask.cancel()
                }
            }
        }
    }

    private func prepareRetryIfAllowed(
        _ failure: SensingFailure,
        afterAttempt attempt: Int
    ) async -> Bool {
        lastFailure = failure
        guard reliabilityPolicy.shouldRetry(failure, afterAttempt: attempt) else {
            return false
        }

        phase = .retrying

        guard await recoverSDKToIdleWithinDeadline() else {
            lastFailure = SensingFailure(
                code: .invalidState,
                message: "Camera sensing could not reset cleanly. Use Retry or play without camera.",
                retryable: true
            )
            return false
        }

        do {
            try await Task.sleep(for: reliabilityPolicy.retryDelay(afterFailedAttempt: attempt))
        } catch {
            return false
        }
        return true
    }

    private func recoverSDKToIdleWithinDeadline() async -> Bool {
        if sdk.processingStatus == .idle { return true }

        let stopTask = Task { @MainActor [weak self] in
            guard let self else { return }
            try? await self.sdk.stop()
        }

        let clock = ContinuousClock()
        let deadline = clock.now + .seconds(2)
        while sdk.processingStatus != .idle && clock.now < deadline {
            do {
                try await Task.sleep(for: .milliseconds(100))
            } catch {
                stopTask.cancel()
                return false
            }
        }

        if sdk.processingStatus == .idle {
            return true
        }

        stopTask.cancel()
        return false
    }

    /// Clear the SDK's in-memory key when a user removes their local key.
    func clearRetainedCredentialIfInactive() {
        guard activeCaptureSessionID == nil, !isCaptureActive else { return }
        sdk.config.apiKey = ""
    }

    func stop() async {
        thermalMonitor?.cancel()
        thermalMonitor = nil
        startSequenceID = nil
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
            connectionAttempt = 0
            runningSince = nil
            clearRetainedCredentialIfInactive()
            return
        }

        sdk.config.imageOutputEnabled = false
        phase = .stopping
        let stopped = await recoverSDKToIdleWithinDeadline()

        if let sessionID {
            endCaptureSession(sessionID)
        }

        guard stopped else {
            record(
                SensingFailure(
                    code: .invalidState,
                    message: "Camera sensing did not stop cleanly. You can keep using touch controls and retry sensing.",
                    retryable: true
                )
            )
            return
        }

        phase = .configured
        lastFailure = nil
        connectionAttempt = 0
        runningSince = nil
        clearRetainedCredentialIfInactive()
    }

    func refreshLifecycleFromSDK() {
        if let error = sdk.error {
            if let sessionID = activeCaptureSessionID {
                endCaptureSession(sessionID)
            }
            record(error)
            return
        }

        let nextPhase: SensingServicePhase
        switch sdk.processingStatus {
        case .idle: nextPhase = .configured
        case .starting: nextPhase = .starting
        case .running:
            nextPhase = .running
            if runningSince == nil {
                runningSince = Date().timeIntervalSince1970
            }
        case .stopping: nextPhase = .stopping
        case .error: nextPhase = .failed
        @unknown default: nextPhase = .failed
        }
        if phase != nextPhase { phase = nextPhase }

        if activeCaptureSessionID != nil {
            latestSignalSnapshot = snapshotAccumulator.snapshot(validation: validationSnapshot())
            publishIfUIRelevant(latestSignalSnapshot)
        }
    }

    // Reads must never reprocess SDK data or mutate observable state from
    // SwiftUI's body. SDK observation owns ingestion.
    func latestSnapshot() -> SensingSignalSnapshot {
        latestSignalSnapshot
    }

    private var thermalFailure: SensingFailure {
        SensingFailure(code: .processingFailed,
                       message: "Camera paused because your device is too warm. Let it cool before restarting.",
                       retryable: true)
    }

    private func monitorThermalPressure(for sessionID: UUID) {
        thermalMonitor?.cancel()
        thermalMonitor = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                guard let self, self.activeCaptureSessionID == sessionID else { return }
                if ProcessInfo.processInfo.thermalState == .critical {
                    // Do not cancel the currently executing task inside stop().
                    self.thermalMonitor = nil
                    await self.stop()
                    self.record(self.thermalFailure)
                    return
                }
                do { try await Task.sleep(for: .seconds(1)) }
                catch { return }
            }
        }
    }

    /// Developer diagnostics are computed on demand so sample ages advance
    /// without mutating or persisting the underlying in-memory history.
    func diagnosticsSnapshot(
        at now: TimeInterval = Date().timeIntervalSince1970
    ) -> SensingDiagnosticsSnapshot {
        snapshotAccumulator.diagnosticsSnapshot(
            at: now,
            sessionStartedAt: runningSince,
            validation: latestSignalSnapshot.validation
        )
    }

    /// Bounded sample history for local signal analysis. Cleared on session end.
    func signalHistorySnapshot() -> SensingSignalHistorySnapshot {
        snapshotAccumulator.historySnapshot()
    }

    /// Incremental chest samples for the audio interpreter. This remains
    /// observation-ignored so frame-cadence data cannot redraw the Live Jam UI.
    func chestTraceSamples(after timestamp: TimeInterval?) -> [TimedSignalSample<Double>] {
        snapshotAccumulator.chestTraceSamples(after: timestamp)
    }

    /// Incremental abdominal samples for the low-end musical interpreter.
    /// Like the chest stream, this stays out of SwiftUI observation.
    func abdomenTraceSamples(after timestamp: TimeInterval?) -> [TimedSignalSample<Double>] {
        snapshotAccumulator.abdomenTraceSamples(after: timestamp)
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
                self.observeSDKState(for: sessionID)
                self.consumeCurrentMetrics(for: sessionID)
                self.refreshLifecycleFromSDK()
            }
        }
    }

    private func consumeCurrentMetrics(for sessionID: UUID) {
        guard activeCaptureSessionID == sessionID,
              let metrics = sdk.metrics else {
            return
        }

        // The SDK publishes incremental payloads. Process every sample in each
        // delivered array, preserving its SDK timestamp and the local delivery
        // time so diagnostics can distinguish sample cadence from delivery cadence.
        let receivedAt = Date().timeIntervalSince1970
        for sample in metrics.cardio.pulseRate {
            snapshotAccumulator.consume(
                for: sessionID,
                pulseRate: mapMeasurementWithConfidence(sample),
                receivedAt: receivedAt
            )
        }
        for sample in metrics.breathing.rate {
            snapshotAccumulator.consume(
                for: sessionID,
                breathingRate: mapMeasurementWithConfidence(sample),
                receivedAt: receivedAt
            )
        }
        for sample in metrics.breathing.upperTrace {
            snapshotAccumulator.consume(
                for: sessionID,
                chestTrace: mapMeasurement(sample),
                receivedAt: receivedAt
            )
        }
        for sample in metrics.breathing.lowerTrace {
            snapshotAccumulator.consume(
                for: sessionID,
                abdomenTrace: mapMeasurement(sample),
                receivedAt: receivedAt
            )
        }
        for sample in metrics.face.expression {
            snapshotAccumulator.consume(
                for: sessionID,
                expression: mapExpression(sample),
                receivedAt: receivedAt
            )
        }

        // refreshLifecycleFromSDK publishes the updated snapshot once.
    }

    private func publishIfUIRelevant(_ snapshot: SensingSignalSnapshot) {
        // Frame-driven trace/expression samples remain in the in-memory history.
        // Only publish rate/validation changes to SwiftUI so a 30 Hz SDK stream
        // cannot invalidate the full Live Jam screen.
        guard SensingSnapshotPublicationPolicy.shouldPublish(
            previous: signalSnapshot,
            next: snapshot
        ) else {
            return
        }
        signalSnapshot = snapshot
    }

    private func endCaptureSession(_ sessionID: UUID) {
        guard activeCaptureSessionID == sessionID else { return }
        thermalMonitor?.cancel()
        thermalMonitor = nil
        sdk.config.imageOutputEnabled = false
        snapshotAccumulator.endSession(sessionID)
        activeCaptureSessionID = nil
        runningSince = nil
        latestSignalSnapshot = snapshotAccumulator.snapshot(validation: nil)
        signalSnapshot = latestSignalSnapshot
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

    private func failure(from error: SmartSpectraError) -> SensingFailure {
        SensingFailure(
            code: mapErrorCode(error.code),
            message: error.message,
            retryable: error.retryable
        )
    }

    private func record(_ error: SmartSpectraError) {
        record(failure(from: error))
    }

    private func record(_ failure: SensingFailure) {
        lastFailure = failure
        runningSince = nil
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

private enum SensingStartAttemptOutcome: Sendable {
    case success
    case failure(SensingFailure)
    case timedOut
}

@MainActor
private final class SensingStartAttemptGate {
    private var resolved = false
    private let continuation: CheckedContinuation<SensingStartAttemptOutcome, Never>

    init(continuation: CheckedContinuation<SensingStartAttemptOutcome, Never>) {
        self.continuation = continuation
    }

    @discardableResult
    func resolve(_ outcome: SensingStartAttemptOutcome) -> Bool {
        guard !resolved else { return false }
        resolved = true
        continuation.resume(returning: outcome)
        return true
    }
}
