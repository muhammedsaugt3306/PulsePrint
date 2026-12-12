import XCTest
import LoopLabCore
@testable import LoopLab

final class LoopTransportTests: XCTestCase {
    func testStartProjectsToFirstBarAndFirstBeat() throws {
        let configuration = try makeConfiguration()

        let position = LoopTransportProjector.position(
            sampleTime: 0,
            configuration: configuration
        )

        XCTAssertEqual(position.loopIteration, 0)
        XCTAssertEqual(position.barIndex, 0)
        XCTAssertEqual(position.beatIndex, 0)
        XCTAssertEqual(position.stepIndex, 0)
        XCTAssertEqual(position.sampleTimeWithinLoop, 0)
        XCTAssertEqual(position.loopProgress, 0, accuracy: 0.000_001)
        XCTAssertEqual(position.barProgress, 0, accuracy: 0.000_001)
        XCTAssertEqual(position.beatProgress, 0, accuracy: 0.000_001)
        XCTAssertEqual(position.stepProgress, 0, accuracy: 0.000_001)
        XCTAssertEqual(position.framesUntilNextBar, 2_500)
    }

    func testExactBarBoundaryAdvancesToTheNextBar() throws {
        let configuration = try makeConfiguration()

        let position = LoopTransportProjector.position(
            sampleTime: 2_500,
            configuration: configuration
        )

        XCTAssertEqual(position.barIndex, 1)
        XCTAssertEqual(position.beatIndex, 0)
        XCTAssertEqual(position.barProgress, 0, accuracy: 0.000_001)
        XCTAssertEqual(position.framesUntilNextBar, 2_500)
    }

    func testBeatProjectionUsesMeterBeatsWithinTheCurrentBar() throws {
        let configuration = try makeConfiguration()

        let position = LoopTransportProjector.position(
            sampleTime: 625,
            configuration: configuration
        )

        XCTAssertEqual(position.barIndex, 0)
        XCTAssertEqual(position.beatIndex, 1)
        XCTAssertEqual(position.beatProgress, 0, accuracy: 0.000_001)
    }

    func testSixteenthStepProjectionUsesTheRealBarFrameGrid() throws {
        let configuration = try makeConfiguration()
        let secondBeatBoundary = configuration.frame(atStepBoundary: 4, inBar: 0)

        let position = LoopTransportProjector.position(
            sampleTime: secondBeatBoundary,
            configuration: configuration
        )

        XCTAssertEqual(position.barIndex, 0)
        XCTAssertEqual(position.beatIndex, 1)
        XCTAssertEqual(position.stepIndex, 4)
        XCTAssertEqual(position.stepProgress, 0, accuracy: 0.000_001)
    }

    func testLastSixteenthStepProjectsBeforeTheNextBarBoundary() throws {
        let configuration = try makeConfiguration()
        let lastStepStart = configuration.frame(atStepBoundary: 15, inBar: 0)

        let position = LoopTransportProjector.position(
            sampleTime: lastStepStart,
            configuration: configuration
        )

        XCTAssertEqual(position.barIndex, 0)
        XCTAssertEqual(position.stepIndex, 15)
        XCTAssertEqual(position.stepProgress, 0, accuracy: 0.000_001)
    }

    func testLoopBoundaryWrapsPositionAndIncrementsIteration() throws {
        let configuration = try makeConfiguration()

        let position = LoopTransportProjector.position(
            sampleTime: 20_000,
            configuration: configuration
        )

        XCTAssertEqual(position.loopIteration, 1)
        XCTAssertEqual(position.barIndex, 0)
        XCTAssertEqual(position.beatIndex, 0)
        XCTAssertEqual(position.sampleTimeWithinLoop, 0)
        XCTAssertEqual(position.loopProgress, 0, accuracy: 0.000_001)
    }

    func testUnevenFrameDistributionUsesDeterministicBarBoundaries() throws {
        let composition = makeComposition(bars: 3, tempoBPM: 100)
        let sampleRate = 8_001.0
        let duration = 3.0 * 4.0 * 60.0 / 100.0
        let frameCount = Int((duration * sampleRate).rounded())
        let configuration = try LoopTransportConfiguration(
            composition: composition,
            sampleRate: sampleRate,
            frameCount: frameCount
        )
        let boundary = configuration.frame(atBarBoundary: 1)

        let before = LoopTransportProjector.position(
            sampleTime: boundary - 1,
            configuration: configuration
        )
        let atBoundary = LoopTransportProjector.position(
            sampleTime: boundary,
            configuration: configuration
        )

        XCTAssertEqual(before.barIndex, 0)
        XCTAssertEqual(atBoundary.barIndex, 1)
        XCTAssertEqual(atBoundary.barProgress, 0, accuracy: 0.000_001)
    }

    func testNegativeSampleTimeClampsToTransportStart() throws {
        let configuration = try makeConfiguration()

        let position = LoopTransportProjector.position(
            sampleTime: -50,
            configuration: configuration
        )

        XCTAssertEqual(position.loopIteration, 0)
        XCTAssertEqual(position.barIndex, 0)
        XCTAssertEqual(position.beatIndex, 0)
        XCTAssertEqual(position.sampleTimeWithinLoop, 0)
    }

    func testConfigurationRejectsFrameCountThatDoesNotMatchCompositionTiming() {
        XCTAssertThrowsError(
            try LoopTransportConfiguration(
                composition: makeComposition(),
                sampleRate: 1_000,
                frameCount: 19_000
            )
        ) { error in
            XCTAssertEqual(error as? LoopTransportError, .invalidConfiguration)
        }
    }

    private func makeConfiguration() throws -> LoopTransportConfiguration {
        try LoopTransportConfiguration(
            composition: makeComposition(),
            sampleRate: 1_000,
            frameCount: 20_000
        )
    }

    private func makeComposition(
        bars: Int = 8,
        tempoBPM: Double = 96
    ) -> Composition {
        AfroGrooveComposer().compose(
            CompositionRequest(
                seed: 42,
                bars: bars,
                tempoBPM: tempoBPM,
                influence: MusicalInfluence(
                    grooveDensity: .steady,
                    breathingExpression: 0.5
                )
            )
        )
    }
}
