import XCTest
import LoopLabCore
@testable import LoopLab

final class BodySessionMusicProfilerTests: XCTestCase {
    func testAcceptedSignalHistoryProducesDeterministicBodyFingerprint() throws {
        let history = historySnapshot(
            pulse: [68, 70, 72],
            breath: [10, 11, 12],
            chest: [0.0, 0.2, 0.5, 0.8, 1.0, 0.8, 0.5, 0.2, 0.0, 0.2, 0.5, 0.8, 1.0, 0.8]
        )
        let snapshot = signalSnapshot(pulse: 72, breath: 12)
        let profiler = BodySessionMusicProfiler()

        let first = try XCTUnwrap(profiler.makeProfile(snapshot: snapshot, history: history, now: 100))
        let second = try XCTUnwrap(profiler.makeProfile(snapshot: snapshot, history: history, now: 100))

        XCTAssertEqual(first, second)
        XCTAssertGreaterThan(first.fingerprintSeed, 0)
        XCTAssertGreaterThan(first.chestMotion, 0)
    }

    func testDifferentAcceptedBodySessionProducesDifferentFingerprint() throws {
        let profiler = BodySessionMusicProfiler()
        let first = try XCTUnwrap(
            profiler.makeProfile(
                snapshot: signalSnapshot(pulse: 64, breath: 9),
                history: historySnapshot(
                    pulse: [62, 64, 65],
                    breath: [8, 9, 10],
                    chest: [0, 0.1, 0.3, 0.6, 0.9, 1, 0.8, 0.5, 0.2, 0, 0.1, 0.4]
                ),
                now: 100
            )
        )
        let second = try XCTUnwrap(
            profiler.makeProfile(
                snapshot: signalSnapshot(pulse: 108, breath: 21),
                history: historySnapshot(
                    pulse: [104, 108, 111],
                    breath: [19, 21, 22],
                    chest: [0, 0.4, 1, 0.4, 0, 0.6, 1, 0.3, 0, 0.8, 1, 0.2]
                ),
                now: 100
            )
        )

        XCTAssertNotEqual(first.fingerprintSeed, second.fingerprintSeed)
        XCTAssertNotEqual(first.pulseEnergy, second.pulseEnergy)
        XCTAssertNotEqual(first.breathingEnergy, second.breathingEnergy)
    }

    func testAbdomenAndExpressionChangeBodyFingerprintWithoutRandomness() throws {
        let profiler = BodySessionMusicProfiler()
        let commonChest = [0.0, 0.2, 0.5, 0.8, 1.0, 0.8, 0.5, 0.2, 0.0, 0.2, 0.5, 0.8]

        let first = try XCTUnwrap(
            profiler.makeProfile(
                snapshot: signalSnapshot(
                    pulse: 72,
                    breath: 12,
                    expression: .init(
                        timestamp: 99.8,
                        stable: true,
                        scores: [.init(kind: .happy, confidence: 88)]
                    )
                ),
                history: historySnapshot(
                    pulse: [70, 71, 72],
                    breath: [11, 12, 12],
                    chest: commonChest,
                    abdomen: [0, 0.1, 0.2, 0.4, 0.7, 1, 0.7, 0.4, 0.2, 0, 0.1, 0.3],
                    expression: [.init(kind: .happy, confidence: 88)]
                ),
                now: 100
            )
        )

        let second = try XCTUnwrap(
            profiler.makeProfile(
                snapshot: signalSnapshot(
                    pulse: 72,
                    breath: 12,
                    expression: .init(
                        timestamp: 99.8,
                        stable: true,
                        scores: [.init(kind: .surprise, confidence: 91)]
                    )
                ),
                history: historySnapshot(
                    pulse: [70, 71, 72],
                    breath: [11, 12, 12],
                    chest: commonChest,
                    abdomen: [0, 0.5, 1, 0.4, 0, 0.8, 1, 0.2, 0, 0.9, 1, 0.1],
                    expression: [.init(kind: .surprise, confidence: 91)]
                ),
                now: 100
            )
        )

        XCTAssertNotEqual(first.fingerprintSeed, second.fingerprintSeed)
        XCTAssertNotEqual(first.abdomenMotion, second.abdomenMotion)
    }

    func testConfidenceDoesNotControlMusicalIdentityForSameAcceptedExpression() throws {
        let profiler = BodySessionMusicProfiler()
        func profile(_ confidence: Double) throws -> BodyDrivenMusicalProfile {
            let scores = [ExpressionScore(kind: .happy, confidence: confidence)]
            return try XCTUnwrap(profiler.makeProfile(
                snapshot: signalSnapshot(pulse: 72, breath: 12,
                    expression: .init(timestamp: 99.8, stable: true, scores: scores)),
                history: historySnapshot(pulse: [70, 71, 72], breath: [11, 12, 12],
                    chest: [], expression: scores), now: 100
            ))
        }
        XCTAssertEqual(try profile(76), try profile(98))
    }

    func testNoAcceptedBodySignalDoesNotInventAProfile() {
        let history = SensingSignalHistorySnapshot(
            pulseRate: [],
            breathingRate: [],
            chestTrace: [],
            abdomenTrace: [],
            expression: []
        )
        let snapshot = SensingSignalSnapshot(
            pulseRate: nil,
            breathingRate: nil,
            chestTrace: nil,
            abdomenTrace: nil,
            expression: nil,
            validation: SensingValidationSnapshot(code: .ok, hint: "")
        )

        XCTAssertNil(BodySessionMusicProfiler().makeProfile(snapshot: snapshot, history: history, now: 100))
    }

    func testBlockedCurrentValidationCannotCreateProfileFromRecentRateHistory() {
        let snapshot = SensingSignalSnapshot(
            pulseRate: nil, breathingRate: nil, chestTrace: nil,
            abdomenTrace: nil, expression: nil,
            validation: SensingValidationSnapshot(code: .noFaceFound, hint: "")
        )
        let history = historySnapshot(pulse: [70, 72], breath: [12, 13], chest: [])
        XCTAssertNil(BodySessionMusicProfiler().makeProfile(
            snapshot: snapshot, history: history, now: 100
        ))
    }

    func testMissingChestPreservesPulseButExcludesBreathingHistory() throws {
        let snapshot = SensingSignalSnapshot(
            pulseRate: nil, breathingRate: nil, chestTrace: nil,
            abdomenTrace: nil, expression: nil,
            validation: SensingValidationSnapshot(code: .chestNotVisible, hint: "")
        )
        // The median of 95 and 100 is 97.5, exactly the neutral normalized
        // midpoint. Use an unambiguous non-neutral accepted pulse instead.
        let history = historySnapshot(pulse: [110, 120], breath: [25, 28], chest: [])
        let profiler = BodySessionMusicProfiler()
        let profile = try XCTUnwrap(profiler.makeProfile(
            snapshot: snapshot, history: history, now: 100
        ))
        XCTAssertEqual(profile.pulseEnergy, 2.0 / 3.0, accuracy: 0.000001)
        XCTAssertEqual(profile.breathingEnergy, 0.5)
        XCTAssertEqual(profile.chestMotion, 0)

        let changedBlockedBreath = try XCTUnwrap(profiler.makeProfile(
            snapshot: snapshot,
            history: historySnapshot(pulse: [110, 120], breath: [6, 7], chest: []),
            now: 100
        ))
        XCTAssertEqual(profile, changedBlockedBreath)

        let changedAcceptedPulse = try XCTUnwrap(profiler.makeProfile(
            snapshot: snapshot,
            history: historySnapshot(pulse: [65, 75], breath: [25, 28], chest: []),
            now: 100
        ))
        XCTAssertEqual(changedAcceptedPulse.pulseEnergy, 25.0 / 105.0, accuracy: 0.000001)
        XCTAssertNotEqual(profile.fingerprintSeed, changedAcceptedPulse.fingerprintSeed)
    }

    private func signalSnapshot(
        pulse: Double,
        breath: Double,
        expression: ExpressionObservation? = nil
    ) -> SensingSignalSnapshot {
        SensingSignalSnapshot(
            pulseRate: TimedSignalSample(value: pulse, timestamp: 99.5, confidence: 90, stable: true),
            breathingRate: TimedSignalSample(value: breath, timestamp: 99.5, confidence: 90, stable: true),
            chestTrace: nil,
            abdomenTrace: nil,
            expression: expression,
            validation: SensingValidationSnapshot(code: .ok, hint: "")
        )
    }

    private func historySnapshot(
        pulse: [Double],
        breath: [Double],
        chest: [Double],
        abdomen: [Double] = [],
        expression: [ExpressionScore] = []
    ) -> SensingSignalHistorySnapshot {
        let expressionHistory: [SensingSampleRecord<[ExpressionScore]>] = expression.isEmpty
            ? []
            : [
                SensingSampleRecord(
                    value: expression,
                    timestamp: 99.8,
                    receivedAt: 99.8,
                    confidence: expression.max(by: { $0.confidence < $1.confidence })?.confidence,
                    stable: true
                )
            ]
        return SensingSignalHistorySnapshot(
            pulseRate: records(pulse, confidence: 90),
            breathingRate: records(breath, confidence: 90),
            chestTrace: records(chest, confidence: nil),
            abdomenTrace: records(abdomen, confidence: nil),
            expression: expressionHistory
        )
    }

    private func records(
        _ values: [Double],
        confidence: Double?
    ) -> [SensingSampleRecord<Double>] {
        values.enumerated().map { index, value in
            let timestamp = 99.0 + Double(index) * 0.02
            return SensingSampleRecord(
                value: value,
                timestamp: timestamp,
                receivedAt: timestamp,
                confidence: confidence,
                stable: true
            )
        }
    }
}
