import XCTest
@testable import LoopLab

final class SensingReliabilityPolicyTests: XCTestCase {
    func testProductionPolicyHasBoundedStartupAttemptsAndWarmupThresholds() {
        let policy = SensingReliabilityPolicy.production

        XCTAssertEqual(policy.maximumStartAttempts, 3)
        XCTAssertEqual(policy.startAttemptTimeout, .seconds(7))
        XCTAssertEqual(policy.retryDelay(afterFailedAttempt: 1), .milliseconds(450))
        XCTAssertEqual(policy.retryDelay(afterFailedAttempt: 2), .milliseconds(1_200))
        XCTAssertEqual(policy.warmupNoticeAfter, 8)
        XCTAssertEqual(policy.slowSignalNoticeAfter, 20)
    }

    func testTransientConnectionFailuresRetryUntilMaximumAttempt() {
        let policy = SensingReliabilityPolicy.production
        let networkFailure = SensingFailure(
            code: .networkError,
            message: "offline",
            retryable: true
        )
        let timeout = SensingFailure(
            code: .startupTimedOut,
            message: "timeout",
            retryable: true
        )

        XCTAssertTrue(policy.shouldRetry(networkFailure, afterAttempt: 1))
        XCTAssertTrue(policy.shouldRetry(timeout, afterAttempt: 2))
        XCTAssertFalse(policy.shouldRetry(networkFailure, afterAttempt: 3))
    }

    func testFatalCredentialAndCreditFailuresNeverRetry() {
        let policy = SensingReliabilityPolicy.production

        for code in [
            SensingFailureCode.authenticationFailed,
            .configurationFailed,
            .creditExhausted,
            .metricNotAuthorized,
            .missingCredential,
        ] {
            XCTAssertFalse(
                policy.shouldRetry(
                    SensingFailure(code: code, message: "fatal", retryable: true),
                    afterAttempt: 1
                ),
                "\(code) must fail immediately instead of retrying."
            )
        }
    }

    func testNonRetryableSDKFailureNeverRetriesEvenWhenCodeIsTransient() {
        let policy = SensingReliabilityPolicy.production
        let failure = SensingFailure(
            code: .networkError,
            message: "SDK marked fatal",
            retryable: false
        )

        XCTAssertFalse(policy.shouldRetry(failure, afterAttempt: 1))
    }

    func testWarmupAgeNeverUsesFutureOrMissingStartTime() {
        let policy = SensingReliabilityPolicy.production

        XCTAssertNil(policy.warmupLabelAge(at: 100, since: nil))
        XCTAssertNil(policy.warmupLabelAge(at: 100, since: 101))
        XCTAssertEqual(policy.warmupLabelAge(at: 120, since: 100), 20)
    }
}
