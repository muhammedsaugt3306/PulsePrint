import Foundation

struct SensingReliabilityPolicy: Equatable, Sendable {
    let maximumStartAttempts: Int
    let startAttemptTimeout: Duration
    let retryDelays: [Duration]
    let warmupNoticeAfter: TimeInterval
    let slowSignalNoticeAfter: TimeInterval

    static let production = Self(
        maximumStartAttempts: 3,
        startAttemptTimeout: .seconds(7),
        retryDelays: [
            .milliseconds(450),
            .milliseconds(1_200),
        ],
        warmupNoticeAfter: 8,
        slowSignalNoticeAfter: 20
    )

    func retryDelay(afterFailedAttempt attempt: Int) -> Duration {
        guard !retryDelays.isEmpty else { return .zero }
        let index = min(max(attempt - 1, 0), retryDelays.count - 1)
        return retryDelays[index]
    }

    func shouldRetry(_ failure: SensingFailure, afterAttempt attempt: Int) -> Bool {
        guard attempt < maximumStartAttempts, failure.retryable else { return false }

        switch failure.code {
        case .startupTimedOut, .networkError, .serverError, .processingFailed, .unknown:
            return true
        case .missingCredential,
             .invalidState,
             .authenticationFailed,
             .configurationFailed,
             .creditExhausted,
             .inputUnavailable,
             .frameConversionFailed,
             .nonMonotonicTimestamp,
             .timestampGap,
             .metricNotAuthorized,
             .sustainedLowFrameRate:
            return false
        }
    }

    func warmupLabelAge(at now: TimeInterval, since startedAt: TimeInterval?) -> TimeInterval? {
        guard let startedAt, now >= startedAt else { return nil }
        return now - startedAt
    }
}
