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
}
