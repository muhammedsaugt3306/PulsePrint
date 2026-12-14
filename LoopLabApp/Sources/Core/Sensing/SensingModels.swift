import Foundation
import LoopLabCore

enum SensingMetric: String, CaseIterable, Equatable, Sendable {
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
}

struct SensingSignalSnapshot: Equatable, Sendable {
    let pulseRate: TimedSignalSample<Double>?
    let breathingRate: TimedSignalSample<Double>?
    let chestTrace: TimedSignalSample<Double>?
    let abdomenTrace: TimedSignalSample<Double>?
    let expression: ExpressionObservation?
    let validation: SensingValidationSnapshot?
}
