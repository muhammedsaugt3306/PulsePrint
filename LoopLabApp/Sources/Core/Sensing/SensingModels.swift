import Foundation
import LoopLabCore

enum SensingMetric: String, CaseIterable, Equatable, Hashable, Sendable {
    case chestBreathing
    case abdomenBreathing
    case breathingRate
    case pulseRate
    case expressions
}

struct SensingConfigurationSummary: Equatable, Sendable {
    let telemetryEnabled: Bool
    let imageOutputEnabled: Bool
    let requestedMetrics: [SensingMetric]
}

enum SensingServicePhase: Equatable, Sendable {
    case configured
    case starting
    case retrying
    case running
    case stopping
    case failed
}

enum SensingFailureCode: String, Equatable, Sendable {
    case missingCredential
    case startupTimedOut
    case invalidState
    case authenticationFailed
    case configurationFailed
    case creditExhausted
    case networkError
    case serverError
    case inputUnavailable
    case processingFailed
    case frameConversionFailed
    case nonMonotonicTimestamp
    case timestampGap
    case metricNotAuthorized
    case sustainedLowFrameRate
    case unknown
}

struct SensingFailure: Equatable, Sendable {
    let code: SensingFailureCode
    let message: String
    let retryable: Bool
}

enum SensingValidationCode: Equatable, Sendable {
    case ok
    case noFaceFound
    case multipleFacesFound
    case faceNotCentered
    case faceSizeOutOfRange
    case tooDark
    case tooBright
    case chestNotVisible
    case cameraTuning
    case frameRateTooLow
    case excessiveMotion
    case faceTooClose
    case faceTooFar
    case faceTooHigh
    case faceTooLow
    case faceNotForward
    case unknown
}

struct SensingValidationSnapshot: Equatable, Sendable {
    let code: SensingValidationCode
    let hint: String

    /// Presage's validation hint is global, but not every warning affects every
    /// metric equally. Chest visibility is specifically required by breathing
    /// rate and breathing waveforms; the other non-OK capture warnings block all
    /// requested channels until the SDK reports a valid frame again.
    var blockedMetrics: Set<SensingMetric> {
        switch code {
        case .ok:
            return []
        case .chestNotVisible:
            return [.chestBreathing, .abdomenBreathing, .breathingRate]
        default:
            return Set(SensingMetric.allCases)
        }
    }

    func blocks(_ metric: SensingMetric) -> Bool {
        blockedMetrics.contains(metric)
    }
}

struct SensingSignalSnapshot: Equatable, Sendable {
    let pulseRate: TimedSignalSample<Double>?
    let breathingRate: TimedSignalSample<Double>?
    let chestTrace: TimedSignalSample<Double>?
    let abdomenTrace: TimedSignalSample<Double>?
    let expression: ExpressionObservation?
    let validation: SensingValidationSnapshot?
}


/// One accepted SDK sample plus when Loop Lab received it. Kept in memory only.
struct SensingSampleRecord<Value: Equatable & Sendable>: Equatable, Sendable {
    let value: Value
    let timestamp: TimeInterval
    let receivedAt: TimeInterval
    let confidence: Double?
    let stable: Bool
}

struct SensingSignalHistorySnapshot: Equatable, Sendable {
    let pulseRate: [SensingSampleRecord<Double>]
    let breathingRate: [SensingSampleRecord<Double>]
    let chestTrace: [SensingSampleRecord<Double>]
    let abdomenTrace: [SensingSampleRecord<Double>]
    let expression: [SensingSampleRecord<[ExpressionScore]>]
}

enum SensingMetricStatus: String, Equatable, Sendable {
    case inactive
    case awaitingValidation
    case waitingForSample
    case blockedByValidation
    case unstable
    case invalidValue
    case invalidConfidence
    case lowConfidence
    case futureTimestamp
    case stale
    case ready
}

struct SensingMetricDiagnostics: Equatable, Sendable {
    let metric: SensingMetric
    let status: SensingMetricStatus
    let bufferedSampleCount: Int
    let historyCapacity: Int
    let totalAcceptedSampleCount: Int
    /// Rate calculated from the SDK-provided sample timestamps.
    let sampleRateHz: Double?
    /// Rate calculated from distinct Loop Lab receive times. Multiple samples
    /// delivered in one metrics payload count as one delivery.
    let deliveryRateHz: Double?
    let latestSampleAgeSeconds: TimeInterval?
    let latestDeliveryAgeSeconds: TimeInterval?
    let staleAfterSeconds: TimeInterval?
    let latestValue: Double?
    let confidence: Double?
    let minimumConfidenceRequired: Double?
    let stable: Bool?
    let latestExpressionKind: ExpressionKind?
}

struct SensingDiagnosticsSnapshot: Equatable, Sendable {
    let isSessionActive: Bool
    let sessionElapsedSeconds: TimeInterval?
    let validation: SensingValidationSnapshot?
    let metrics: [SensingMetricDiagnostics]

    func diagnostics(for metric: SensingMetric) -> SensingMetricDiagnostics? {
        metrics.first { $0.metric == metric }
    }
}


/// Prevents frame-driven trace/expression changes from invalidating the full
/// SwiftUI screen. The audio owner can request the latest uncoalesced snapshot.
enum SensingSnapshotPublicationPolicy {
    static func shouldPublish(
        previous: SensingSignalSnapshot,
        next: SensingSignalSnapshot
    ) -> Bool {
        previous.pulseRate != next.pulseRate
            || previous.breathingRate != next.breathingRate
            || previous.validation != next.validation
    }
}
