import XCTest
import LoopLabCore
@testable import LoopLab

final class SensingSnapshotAccumulatorTests: XCTestCase {
    func testEmptyDeltaRetainsLastValidPulseAndBreathingSamples() {
        var accumulator = SensingSnapshotAccumulator()
        let sessionID = UUID()
        let pulse = TimedSignalSample(value: 76.0, timestamp: 1_700_000_001, confidence: 94, stable: true)
        let breathing = TimedSignalSample(value: 14.0, timestamp: 1_700_000_002, confidence: 89, stable: true)

        accumulator.beginSession(sessionID)
        accumulator.consume(for: sessionID, pulseRate: pulse, breathingRate: breathing)
        accumulator.consume(for: sessionID)

        let snapshot = accumulator.snapshot(validation: nil)
        XCTAssertEqual(snapshot.pulseRate, pulse)
        XCTAssertEqual(snapshot.breathingRate, breathing)
    }

    func testOutOfOrderAndDuplicateSamplesDoNotReplaceNewerValues() {
        var accumulator = SensingSnapshotAccumulator()
        let sessionID = UUID()
        let newest = TimedSignalSample(value: 82.0, timestamp: 1_700_000_020, confidence: 91, stable: true)
        let older = TimedSignalSample(value: 64.0, timestamp: 1_700_000_019, confidence: 99, stable: true)
        let duplicate = TimedSignalSample(value: 65.0, timestamp: 1_700_000_020, confidence: 99, stable: true)

        accumulator.beginSession(sessionID)
        accumulator.consume(for: sessionID, pulseRate: newest)
        accumulator.consume(for: sessionID, pulseRate: older)
        accumulator.consume(for: sessionID, pulseRate: duplicate)

        XCTAssertEqual(accumulator.snapshot(validation: nil).pulseRate, newest)
    }

    func testPreviousSessionSamplesCannotEnterCurrentSession() {
        var accumulator = SensingSnapshotAccumulator()
        let previousSession = UUID()
        let currentSession = UUID()
        let previousSample = TimedSignalSample(value: 70.0, timestamp: 1_700_000_030, confidence: 90, stable: true)
        let currentSample = TimedSignalSample(value: 74.0, timestamp: 1_700_000_031, confidence: 92, stable: true)

        accumulator.beginSession(previousSession)
        accumulator.consume(for: previousSession, pulseRate: previousSample)
        accumulator.beginSession(currentSession)
        accumulator.consume(for: previousSession, pulseRate: previousSample)

        XCTAssertNil(accumulator.snapshot(validation: nil).pulseRate)

        accumulator.consume(for: currentSession, pulseRate: currentSample)
        XCTAssertEqual(accumulator.snapshot(validation: nil).pulseRate, currentSample)
    }

    func testBeginningAndEndingSessionsClearRetainedSamples() {
        var accumulator = SensingSnapshotAccumulator()
        let firstSession = UUID()
        let secondSession = UUID()
        let sample = TimedSignalSample(value: 72.0, timestamp: 1_700_000_040, confidence: 90, stable: true)

        accumulator.beginSession(firstSession)
        accumulator.consume(for: firstSession, pulseRate: sample)
        accumulator.endSession(firstSession)

        XCTAssertNil(accumulator.snapshot(validation: nil).pulseRate)

        accumulator.beginSession(secondSession)
        XCTAssertNil(accumulator.snapshot(validation: nil).pulseRate)
    }

    func testUnstableSamplesArePreservedForDownstreamQualityGating() {
        var accumulator = SensingSnapshotAccumulator()
        let sessionID = UUID()
        let unstable = TimedSignalSample(value: 88.0, timestamp: 1_700_000_050, confidence: 43, stable: false)

        accumulator.beginSession(sessionID)
        accumulator.consume(for: sessionID, pulseRate: unstable)

        let retained = accumulator.snapshot(validation: nil).pulseRate
        XCTAssertEqual(retained, unstable)
        XCTAssertFalse(retained?.stable ?? true)
        XCTAssertEqual(retained?.confidence, 43)
    }

    func testNonFiniteAndNonPositiveTimestampsAreRejected() {
        var accumulator = SensingSnapshotAccumulator()
        let sessionID = UUID()
        let noTimestamp = TimedSignalSample(value: 70.0, timestamp: 0, confidence: 90, stable: true)
        let nonFiniteTimestamp = TimedSignalSample(value: 71.0, timestamp: .infinity, confidence: 90, stable: true)

        accumulator.beginSession(sessionID)
        accumulator.consume(for: sessionID, pulseRate: noTimestamp)
        accumulator.consume(for: sessionID, pulseRate: nonFiniteTimestamp)

        XCTAssertNil(accumulator.snapshot(validation: nil).pulseRate)
    }

    func testExpressionSamplesUseTheirOwnMonotonicTimestampSequence() {
        var accumulator = SensingSnapshotAccumulator()
        let sessionID = UUID()
        let expression = ExpressionObservation(
            timestamp: 1_700_000_060,
            stable: true,
            scores: [ExpressionScore(kind: .happy, confidence: 88)]
        )

        accumulator.beginSession(sessionID)
        accumulator.consume(for: sessionID, expression: expression)

        XCTAssertEqual(accumulator.snapshot(validation: nil).expression, expression)
    }

    func testBoundedHistoryRetainsRecentTraceSamplesAndTotalCount() {
        var accumulator = SensingSnapshotAccumulator()
        let sessionID = UUID()
        accumulator.beginSession(sessionID)

        for index in 0..<1_500 {
            let timestamp = 1_700_000_000 + Double(index) / 30
            accumulator.consume(
                for: sessionID,
                chestTrace: TimedSignalSample(
                    value: Double(index),
                    timestamp: timestamp,
                    stable: true
                ),
                receivedAt: timestamp + 0.01
            )
        }

        let history = accumulator.historySnapshot().chestTrace
        XCTAssertEqual(history.count, 1_350)
        XCTAssertEqual(history.first?.value, 150)
        XCTAssertEqual(history.last?.value, 1_499)

        let diagnostics = accumulator.diagnosticsSnapshot(
            at: 1_700_000_050.1,
            sessionStartedAt: 1_700_000_000,
            validation: SensingValidationSnapshot(code: .ok, hint: "")
        )
        let chest = diagnostics.diagnostics(for: .chestBreathing)
        XCTAssertEqual(chest?.bufferedSampleCount, 1_350)
        XCTAssertEqual(chest?.totalAcceptedSampleCount, 1_500)
        XCTAssertEqual(chest?.historyCapacity, 1_350)
        XCTAssertEqual(chest?.status, .ready)
        XCTAssertEqual(chest?.sampleRateHz ?? 0, 30, accuracy: 0.001)
        XCTAssertEqual(chest?.deliveryRateHz ?? 0, 30, accuracy: 0.001)
    }

    func testSampleCadenceAndDeliveryCadenceAreMeasuredSeparately() {
        var accumulator = SensingSnapshotAccumulator()
        let sessionID = UUID()
        accumulator.beginSession(sessionID)

        accumulator.consume(
            for: sessionID,
            pulseRate: TimedSignalSample(
                value: 70,
                timestamp: 200,
                confidence: 90,
                stable: true
            ),
            receivedAt: 200
        )
        accumulator.consume(
            for: sessionID,
            pulseRate: TimedSignalSample(
                value: 71,
                timestamp: 200.5,
                confidence: 92,
                stable: true
            ),
            receivedAt: 200
        )
        accumulator.consume(
            for: sessionID,
            pulseRate: TimedSignalSample(
                value: 72,
                timestamp: 201,
                confidence: 94,
                stable: true
            ),
            receivedAt: 201
        )

        let pulse = accumulator.diagnosticsSnapshot(
            at: 202,
            sessionStartedAt: 199,
            validation: SensingValidationSnapshot(code: .ok, hint: "")
        ).diagnostics(for: .pulseRate)

        XCTAssertEqual(pulse?.sampleRateHz ?? 0, 2, accuracy: 0.001)
        XCTAssertEqual(pulse?.deliveryRateHz ?? 0, 1, accuracy: 0.001)
        XCTAssertEqual(pulse?.totalAcceptedSampleCount, 3)
        XCTAssertEqual(pulse?.latestSampleAgeSeconds ?? -1, 1, accuracy: 0.001)
        XCTAssertEqual(pulse?.latestDeliveryAgeSeconds ?? -1, 1, accuracy: 0.001)
        XCTAssertEqual(pulse?.status, .ready)
    }

    func testChestVisibilityValidationBlocksBreathingButNotPulseOrExpression() {
        var accumulator = SensingSnapshotAccumulator()
        let sessionID = UUID()
        accumulator.beginSession(sessionID)

        accumulator.consume(
            for: sessionID,
            pulseRate: TimedSignalSample(
                value: 76,
                timestamp: 100,
                confidence: 95,
                stable: true
            ),
            breathingRate: TimedSignalSample(
                value: 14,
                timestamp: 100,
                confidence: 95,
                stable: true
            ),
            chestTrace: TimedSignalSample(
                value: 0.4,
                timestamp: 100,
                stable: true
            ),
            abdomenTrace: TimedSignalSample(
                value: 0.2,
                timestamp: 100,
                stable: true
            ),
            expression: ExpressionObservation(
                timestamp: 100,
                stable: true,
                scores: [ExpressionScore(kind: .happy, confidence: 88)]
            ),
            receivedAt: 100
        )

        let validation = SensingValidationSnapshot(
            code: .chestNotVisible,
            hint: "Include your upper chest."
        )
        let diagnostics = accumulator.diagnosticsSnapshot(
            at: 100.2,
            sessionStartedAt: 99,
            validation: validation
        )

        XCTAssertEqual(diagnostics.diagnostics(for: .pulseRate)?.status, .ready)
        XCTAssertEqual(diagnostics.diagnostics(for: .expressions)?.status, .ready)
        XCTAssertEqual(diagnostics.diagnostics(for: .breathingRate)?.status, .blockedByValidation)
        XCTAssertEqual(diagnostics.diagnostics(for: .chestBreathing)?.status, .blockedByValidation)
        XCTAssertEqual(diagnostics.diagnostics(for: .abdomenBreathing)?.status, .blockedByValidation)
    }

    func testLowConfidenceUnstableFutureAndStaleSamplesHaveDistinctStatuses() {
        var accumulator = SensingSnapshotAccumulator()
        let sessionID = UUID()
        accumulator.beginSession(sessionID)

        accumulator.consume(
            for: sessionID,
            pulseRate: TimedSignalSample(
                value: 70,
                timestamp: 100,
                confidence: 0,
                stable: true
            ),
            breathingRate: TimedSignalSample(
                value: 14,
                timestamp: 100,
                confidence: 90,
                stable: false
            ),
            chestTrace: TimedSignalSample(
                value: 0.2,
                timestamp: 110,
                stable: true
            ),
            abdomenTrace: TimedSignalSample(
                value: 0.3,
                timestamp: 100,
                stable: true
            ),
            receivedAt: 100
        )

        let diagnostics = accumulator.diagnosticsSnapshot(
            at: 102,
            sessionStartedAt: 99,
            validation: SensingValidationSnapshot(code: .ok, hint: "")
        )
        XCTAssertEqual(diagnostics.diagnostics(for: .pulseRate)?.status, .lowConfidence)
        XCTAssertEqual(diagnostics.diagnostics(for: .breathingRate)?.status, .unstable)
        XCTAssertEqual(diagnostics.diagnostics(for: .chestBreathing)?.status, .futureTimestamp)
        XCTAssertEqual(diagnostics.diagnostics(for: .abdomenBreathing)?.status, .stale)
    }

    func testSessionEndClearsAllSignalHistoryAndDiagnosticCounters() {
        var accumulator = SensingSnapshotAccumulator()
        let sessionID = UUID()
        accumulator.beginSession(sessionID)
        accumulator.consume(
            for: sessionID,
            pulseRate: TimedSignalSample(
                value: 74,
                timestamp: 100,
                confidence: 90,
                stable: true
            ),
            chestTrace: TimedSignalSample(
                value: 0.1,
                timestamp: 100,
                stable: true
            ),
            receivedAt: 100
        )

        accumulator.endSession(sessionID)

        let history = accumulator.historySnapshot()
        XCTAssertTrue(history.pulseRate.isEmpty)
        XCTAssertTrue(history.breathingRate.isEmpty)
        XCTAssertTrue(history.chestTrace.isEmpty)
        XCTAssertTrue(history.abdomenTrace.isEmpty)
        XCTAssertTrue(history.expression.isEmpty)

        let diagnostics = accumulator.diagnosticsSnapshot(
            at: 101,
            sessionStartedAt: nil,
            validation: nil
        )
        XCTAssertFalse(diagnostics.isSessionActive)
        XCTAssertEqual(diagnostics.diagnostics(for: .pulseRate)?.status, .inactive)
        XCTAssertEqual(diagnostics.diagnostics(for: .pulseRate)?.totalAcceptedSampleCount, 0)
    }


    func testMissingValidationNeverClaimsAReceivedMetricIsReady() {
        var accumulator = SensingSnapshotAccumulator()
        let sessionID = UUID()
        accumulator.beginSession(sessionID)
        accumulator.consume(
            for: sessionID,
            pulseRate: TimedSignalSample(
                value: 72,
                timestamp: 100,
                confidence: 92,
                stable: true
            ),
            receivedAt: 100
        )

        let diagnostics = accumulator.diagnosticsSnapshot(
            at: 100.2,
            sessionStartedAt: 99,
            validation: nil
        )

        XCTAssertEqual(
            diagnostics.diagnostics(for: .pulseRate)?.status,
            .awaitingValidation
        )
    }


    func testEveryMetricHistoryUsesItsDeclaredBoundedCapacity() {
        var accumulator = SensingSnapshotAccumulator()
        let sessionID = UUID()
        accumulator.beginSession(sessionID)

        for index in 0..<1_500 {
            let timestamp = 1_700_000_000 + Double(index) / 30
            accumulator.consume(
                for: sessionID,
                pulseRate: TimedSignalSample(
                    value: 70 + Double(index % 10),
                    timestamp: timestamp,
                    confidence: 90,
                    stable: true
                ),
                breathingRate: TimedSignalSample(
                    value: 12 + Double(index % 4),
                    timestamp: timestamp,
                    confidence: 90,
                    stable: true
                ),
                chestTrace: TimedSignalSample(
                    value: Double(index) / 220,
                    timestamp: timestamp,
                    stable: true
                ),
                abdomenTrace: TimedSignalSample(
                    value: Double(index % 7) / 7,
                    timestamp: timestamp,
                    stable: true
                ),
                expression: ExpressionObservation(
                    timestamp: timestamp,
                    stable: true,
                    scores: [ExpressionScore(kind: .neutral, confidence: 90)]
                ),
                receivedAt: timestamp + 0.01
            )
        }

        let history = accumulator.historySnapshot()
        XCTAssertEqual(history.pulseRate.count, 64)
        XCTAssertEqual(history.breathingRate.count, 64)
        XCTAssertEqual(history.chestTrace.count, 1_350)
        XCTAssertEqual(history.abdomenTrace.count, 1_350)
        XCTAssertEqual(history.expression.count, 90)

        let diagnostics = accumulator.diagnosticsSnapshot(
            at: 1_700_000_050.1,
            sessionStartedAt: 1_700_000_000,
            validation: SensingValidationSnapshot(code: .ok, hint: "")
        )
        XCTAssertEqual(diagnostics.diagnostics(for: .pulseRate)?.historyCapacity, 64)
        XCTAssertEqual(diagnostics.diagnostics(for: .breathingRate)?.historyCapacity, 64)
        XCTAssertEqual(diagnostics.diagnostics(for: .chestBreathing)?.historyCapacity, 1_350)
        XCTAssertEqual(diagnostics.diagnostics(for: .abdomenBreathing)?.historyCapacity, 1_350)
        XCTAssertEqual(diagnostics.diagnostics(for: .expressions)?.historyCapacity, 90)
        XCTAssertEqual(diagnostics.diagnostics(for: .pulseRate)?.minimumConfidenceRequired, 40)
        XCTAssertEqual(diagnostics.diagnostics(for: .breathingRate)?.minimumConfidenceRequired, 40)
        XCTAssertNil(diagnostics.diagnostics(for: .chestBreathing)?.minimumConfidenceRequired)
        XCTAssertNil(diagnostics.diagnostics(for: .abdomenBreathing)?.minimumConfidenceRequired)
        XCTAssertEqual(diagnostics.diagnostics(for: .expressions)?.minimumConfidenceRequired, 75)
    }



    func testChestTraceSamplesCanBeReadIncrementallyWithoutPublishingHistory() {
        var accumulator = SensingSnapshotAccumulator()
        let sessionID = UUID()
        accumulator.beginSession(sessionID)
        accumulator.consume(
            for: sessionID,
            chestTrace: TimedSignalSample(value: 0.2, timestamp: 10, stable: true),
            receivedAt: 10
        )
        accumulator.consume(
            for: sessionID,
            chestTrace: TimedSignalSample(value: 0.8, timestamp: 10.1, stable: true),
            receivedAt: 10.1
        )

        let incremental = accumulator.chestTraceSamples(after: 10)

        XCTAssertEqual(incremental.count, 1)
        XCTAssertEqual(incremental.first?.value, 0.8)
        XCTAssertEqual(incremental.first?.timestamp, 10.1)
    }

    func testFrameDrivenTraceAndExpressionChangesDoNotPublishFullScreenSnapshot() {
        let previous = SensingSignalSnapshot(
            pulseRate: nil,
            breathingRate: nil,
            chestTrace: nil,
            abdomenTrace: nil,
            expression: nil,
            validation: SensingValidationSnapshot(code: .ok, hint: "")
        )
        let frameDrivenOnly = SensingSignalSnapshot(
            pulseRate: nil,
            breathingRate: nil,
            chestTrace: TimedSignalSample(value: 0.5, timestamp: 100, stable: true),
            abdomenTrace: TimedSignalSample(value: 0.2, timestamp: 100, stable: true),
            expression: ExpressionObservation(
                timestamp: 100,
                stable: true,
                scores: [ExpressionScore(kind: .happy, confidence: 90)]
            ),
            validation: SensingValidationSnapshot(code: .ok, hint: "")
        )
        let rateChange = SensingSignalSnapshot(
            pulseRate: TimedSignalSample(
                value: 72,
                timestamp: 100,
                confidence: 90,
                stable: true
            ),
            breathingRate: nil,
            chestTrace: nil,
            abdomenTrace: nil,
            expression: nil,
            validation: SensingValidationSnapshot(code: .ok, hint: "")
        )

        XCTAssertFalse(
            SensingSnapshotPublicationPolicy.shouldPublish(
                previous: previous,
                next: frameDrivenOnly
            )
        )
        XCTAssertTrue(
            SensingSnapshotPublicationPolicy.shouldPublish(
                previous: previous,
                next: rateChange
            )
        )
    }

    func testValidationChangePublishesCoalescedSnapshot() {
        let previous = SensingSignalSnapshot(
            pulseRate: nil,
            breathingRate: nil,
            chestTrace: nil,
            abdomenTrace: nil,
            expression: nil,
            validation: SensingValidationSnapshot(code: .ok, hint: "")
        )
        let next = SensingSignalSnapshot(
            pulseRate: nil,
            breathingRate: nil,
            chestTrace: nil,
            abdomenTrace: nil,
            expression: nil,
            validation: SensingValidationSnapshot(code: .chestNotVisible, hint: "Include chest.")
        )

        XCTAssertTrue(
            SensingSnapshotPublicationPolicy.shouldPublish(
                previous: previous,
                next: next
            )
        )
    }


    func testDiagnosticRejectsNonFiniteValuesAndConfidence() {
        var accumulator = SensingSnapshotAccumulator()
        let sessionID = UUID()
        accumulator.beginSession(sessionID)

        accumulator.consume(
            for: sessionID,
            pulseRate: TimedSignalSample(
                value: .nan,
                timestamp: 100,
                confidence: 90,
                stable: true
            ),
            breathingRate: TimedSignalSample(
                value: 14,
                timestamp: 100,
                confidence: .nan,
                stable: true
            ),
            receivedAt: 100
        )

        let diagnostics = accumulator.diagnosticsSnapshot(
            at: 100.1,
            sessionStartedAt: 99,
            validation: SensingValidationSnapshot(code: .ok, hint: "")
        )

        XCTAssertEqual(diagnostics.diagnostics(for: .pulseRate)?.status, .invalidValue)
        XCTAssertEqual(diagnostics.diagnostics(for: .breathingRate)?.status, .invalidConfidence)
    }

    func testStaleThresholdAdaptsToObservedMetricCadence() {
        var accumulator = SensingSnapshotAccumulator()
        let sessionID = UUID()
        accumulator.beginSession(sessionID)

        for index in 0..<2 {
            let timestamp = 100 + Double(index)
            accumulator.consume(
                for: sessionID,
                pulseRate: TimedSignalSample(
                    value: 70 + Double(index),
                    timestamp: timestamp,
                    confidence: 90,
                    stable: true
                ),
                receivedAt: timestamp
            )
        }

        let diagnostics = accumulator.diagnosticsSnapshot(
            at: 104.1,
            sessionStartedAt: 99,
            validation: SensingValidationSnapshot(code: .ok, hint: "")
        )
        let pulse = diagnostics.diagnostics(for: .pulseRate)

        XCTAssertEqual(pulse?.staleAfterSeconds ?? 0, 3, accuracy: 0.001)
        XCTAssertEqual(pulse?.status, .stale)
    }


    func testNewSessionResetsPerMetricTimestampOrdering() {
        var accumulator = SensingSnapshotAccumulator()
        let firstSessionID = UUID()
        let secondSessionID = UUID()

        accumulator.beginSession(firstSessionID)
        accumulator.consume(
            for: firstSessionID,
            pulseRate: TimedSignalSample(
                value: 68,
                timestamp: 200,
                confidence: 90,
                stable: true
            ),
            receivedAt: 200
        )
        accumulator.endSession(firstSessionID)

        accumulator.beginSession(secondSessionID)
        accumulator.consume(
            for: secondSessionID,
            pulseRate: TimedSignalSample(
                value: 82,
                timestamp: 100,
                confidence: 95,
                stable: true
            ),
            receivedAt: 100
        )

        XCTAssertEqual(accumulator.pulseRate?.value, 82)
        XCTAssertEqual(accumulator.historySnapshot().pulseRate.count, 1)
        XCTAssertEqual(accumulator.historySnapshot().pulseRate.first?.timestamp, 100)
    }

}
