import XCTest
@testable import LoopLabCore

final class LoopLabCoreTests: XCTestCase {
    private var mapper: SignalToMusicMapper {
        SignalToMusicMapper(configuration: .init(
            lowerPulseBPM: 55, upperPulseBPM: 120, maximumSampleAge: 3,
            minimumPulseConfidence: 40
        ))
    }

    func testUnstableSignalsDoNotInfluenceMusic() {
        let result = mapper.map(.init(
            now: 10,
            pulseRate: .init(value: 110, timestamp: 10, confidence: 90, stable: false),
            breathingExpression: .init(value: 0.9, timestamp: 10, stable: false)
        ))
        XCTAssertNil(result.grooveDensity)
        XCTAssertNil(result.breathingExpression)
    }

    func testStaleAndFutureSignalsAreRejected() {
        let stale = mapper.map(.init(
            now: 10, pulseRate: .init(value: 110, timestamp: 1, confidence: 90, stable: true),
            breathingExpression: nil
        ))
        let future = mapper.map(.init(
            now: 10, pulseRate: .init(value: 110, timestamp: 11, confidence: 90, stable: true),
            breathingExpression: nil
        ))
        XCTAssertNil(stale.grooveDensity)
        XCTAssertNil(future.grooveDensity)
    }

    func testStablePulseMapsToBoundedGrooveDensity() {
        let result = mapper.map(.init(
            now: 10, pulseRate: .init(value: 110, timestamp: 9, confidence: 80, stable: true),
            breathingExpression: nil
        ))
        XCTAssertEqual(result.grooveDensity, .driving)
    }

    func testLowConfidencePulseIsRejected() {
        let result = mapper.map(.init(
            now: 10, pulseRate: .init(value: 110, timestamp: 9, confidence: 20, stable: true),
            breathingExpression: nil
        ))
        XCTAssertNil(result.grooveDensity)
    }

    func testStableBreathingIsClampedToMusicalControlRange() {
        let result = mapper.map(.init(
            now: 10, pulseRate: nil,
            breathingExpression: .init(value: 1.4, timestamp: 9, stable: true)
        ))
        XCTAssertEqual(result.breathingExpression, 1.0)
    }

    func testExpressionCommandRequiresStableConfidentNewTransition() {
        var gate = ExpressionCommandGate(configuration: .init(minimumConfidence: 75, cooldown: 1))
        let unstable = ExpressionObservation(timestamp: 1, stable: false, scores: [.init(kind: .happy, confidence: 99)])
        let stableLow = ExpressionObservation(timestamp: 2, stable: true, scores: [.init(kind: .happy, confidence: 60)])
        let stableHigh = ExpressionObservation(timestamp: 3, stable: true, scores: [.init(kind: .happy, confidence: 91)])
        XCTAssertNil(gate.consume(unstable))
        XCTAssertNil(gate.consume(stableLow))
        XCTAssertEqual(gate.consume(stableHigh), .lift)
    }

    func testHeldExpressionDoesNotRepeatUntilNeutralRearms() {
        var gate = ExpressionCommandGate(configuration: .init(minimumConfidence: 75, cooldown: 0.5))
        let first = ExpressionObservation(timestamp: 1, stable: true, scores: [.init(kind: .surprise, confidence: 90)])
        let held = ExpressionObservation(timestamp: 2, stable: true, scores: [.init(kind: .surprise, confidence: 95)])
        let neutral = ExpressionObservation(timestamp: 3, stable: true, scores: [.init(kind: .neutral, confidence: 88)])
        let second = ExpressionObservation(timestamp: 4, stable: true, scores: [.init(kind: .surprise, confidence: 92)])
        XCTAssertEqual(gate.consume(first), .spark)
        XCTAssertNil(gate.consume(held))
        XCTAssertNil(gate.consume(neutral))
        XCTAssertEqual(gate.consume(second), .spark)
    }

    func testOldOrDuplicateExpressionTimestampsAreIgnored() {
        var gate = ExpressionCommandGate(configuration: .init(minimumConfidence: 75, cooldown: 0))
        let first = ExpressionObservation(timestamp: 2, stable: true, scores: [.init(kind: .happy, confidence: 90)])
        let older = ExpressionObservation(timestamp: 1, stable: true, scores: [.init(kind: .neutral, confidence: 90)])
        XCTAssertEqual(gate.consume(first), .lift)
        XCTAssertNil(gate.consume(older))
    }

    func testInvalidExpressionConfidenceIsIgnored() {
        var gate = ExpressionCommandGate(configuration: .init(minimumConfidence: 75, cooldown: 0))
        let invalid = ExpressionObservation(timestamp: 1, stable: true, scores: [.init(kind: .happy, confidence: .nan)])
        let outOfRange = ExpressionObservation(timestamp: 2, stable: true, scores: [.init(kind: .happy, confidence: 120)])
        XCTAssertNil(gate.consume(invalid))
        XCTAssertNil(gate.consume(outOfRange))
    }

    func testLowConfidenceNeutralDoesNotRearmExpressionGate() {
        var gate = ExpressionCommandGate(configuration: .init(minimumConfidence: 75, cooldown: 0))
        let first = ExpressionObservation(timestamp: 1, stable: true, scores: [.init(kind: .happy, confidence: 90)])
        let weakNeutral = ExpressionObservation(timestamp: 2, stable: true, scores: [.init(kind: .neutral, confidence: 30)])
        let held = ExpressionObservation(timestamp: 3, stable: true, scores: [.init(kind: .happy, confidence: 95)])
        XCTAssertEqual(gate.consume(first), .lift)
        XCTAssertNil(gate.consume(weakNeutral))
        XCTAssertNil(gate.consume(held))
    }

    func testInvalidSignalConfidenceIsRejected() {
        let result = mapper.map(.init(
            now: 10, pulseRate: .init(value: 110, timestamp: 9, confidence: .nan, stable: true),
            breathingExpression: nil
        ))
        XCTAssertNil(result.grooveDensity)
    }

    func testCompositionIsDeterministicAndStructured() {
        let composer = AfroGrooveComposer()
        let request = CompositionRequest(
            seed: 42,
            influence: .init(grooveDensity: .steady, breathingExpression: 0.5),
            commands: [.init(command: .lift, bar: 2), .init(command: .spark, bar: 5)]
        )
        let first = composer.compose(request)
        let second = composer.compose(request)
        XCTAssertEqual(first.bars, request.bars)
        XCTAssertEqual(first, second)
        XCTAssertEqual(first.meterNumerator, 4)
        XCTAssertEqual(first.meterDenominator, 4)
        XCTAssertEqual(first.events.filter { $0.track == .percussion && $0.bar == 5 && $0.midiNote == 46 }.count, 4)
        XCTAssertEqual(first.events.filter { $0.track == .keys && $0.bar == 2 }.count, 6)
        XCTAssertEqual(first.automation.count, 8)
    }

    func testSeedSelectsOnlyAuthoredPatternVariations() {
        let composer = AfroGrooveComposer()
        let first = composer.compose(.init(seed: 2, influence: .init(grooveDensity: .steady, breathingExpression: nil)))
        let second = composer.compose(.init(seed: 3, influence: .init(grooveDensity: .steady, breathingExpression: nil)))
        XCTAssertNotEqual(first.events, second.events)
        XCTAssertEqual(composer.compose(.init(seed: 2, influence: .init(grooveDensity: .steady, breathingExpression: nil))), first)
    }

    func testPulseDensityChangesPercussionButNotMusicalMeter() {
        let composer = AfroGrooveComposer()
        let sparse = composer.compose(.init(seed: 1, influence: .init(grooveDensity: .sparse, breathingExpression: nil)))
        let driving = composer.compose(.init(seed: 1, influence: .init(grooveDensity: .driving, breathingExpression: nil)))
        XCTAssertNotEqual(
            sparse.events.filter { $0.track == .percussion }.map(\.step),
            driving.events.filter { $0.track == .percussion }.map(\.step)
        )
        XCTAssertEqual(sparse.meterNumerator, driving.meterNumerator)
    }
}
