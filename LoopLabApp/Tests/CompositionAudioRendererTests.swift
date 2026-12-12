import XCTest
import LoopLabCore
@testable import LoopLab

final class CompositionAudioRendererTests: XCTestCase {
    private let renderer = CompositionAudioRenderer()

    func testEightBarCompositionRendersTwentySecondsAcrossAllThreeTracks() throws {
        let composition = makeComposition()
        let rendered = try renderer.render(composition)

        XCTAssertEqual(rendered.frameCount, 882_000)
        XCTAssertEqual(rendered.duration, 20, accuracy: 1.0 / 44_100.0)
        XCTAssertEqual(rendered.tracks.map(\.track), [.percussion, .bass, .keys])

        for track in rendered.tracks {
            XCTAssertEqual(track.samples.count, rendered.frameCount)
            XCTAssertGreaterThan(rootMeanSquare(track.samples), 0.001, "\(track.track) should render audible energy.")
        }
    }

    func testSameCompositionProducesBitIdenticalTrackSamples() throws {
        let composition = makeComposition(seed: 7)
        let first = try renderer.render(composition)
        let second = try renderer.render(composition)

        XCTAssertEqual(first, second)
    }

    func testLoopDurationUsesTheCompositionBarCount() throws {
        let composition = makeComposition(bars: 4)
        let rendered = try renderer.render(composition, sampleRate: 8_000)

        XCTAssertEqual(rendered.frameCount, 80_000)
        XCTAssertEqual(rendered.duration, 10, accuracy: 1.0 / 8_000.0)
    }

    func testFinalBarBassNoteTailWrapsIntoTheNextLoopStart() throws {
        let rendered = try renderer.render(makeComposition(seed: 1))
        let bass = try XCTUnwrap(rendered.tracks.first { $0.track == .bass })

        XCTAssertGreaterThan(abs(bass.samples[0]), 0.001)
    }

    func testRenderedSamplesAreFiniteAndRemainBounded() throws {
        let rendered = try renderer.render(makeComposition(seed: 99))

        for track in rendered.tracks {
            XCTAssertTrue(track.samples.allSatisfy(\.isFinite))
            XCTAssertLessThanOrEqual(track.samples.map { abs($0) }.max() ?? 0, 1)
        }
    }

    func testRendererRejectsUnsupportedSampleRate() {
        for unsupportedRate in [1_000.0, 96_000.0] {
            XCTAssertThrowsError(try renderer.render(makeComposition(), sampleRate: unsupportedRate)) { error in
                XCTAssertEqual(error as? CompositionAudioRenderError, .invalidSampleRate)
            }
        }
    }

    func testRendererRejectsExcessiveLoopDurationBeforeAllocatingBuffers() {
        let composition = makeComposition(bars: 100)

        XCTAssertThrowsError(try renderer.render(composition)) { error in
            XCTAssertEqual(error as? CompositionAudioRenderError, .invalidDuration)
        }
    }

    private func makeComposition(seed: UInt64 = 42, bars: Int = 8) -> Composition {
        AfroGrooveComposer().compose(
            CompositionRequest(
                seed: seed,
                bars: bars,
                tempoBPM: 96,
                influence: MusicalInfluence(
                    grooveDensity: .steady,
                    breathingExpression: 0.5
                )
            )
        )
    }

    private func rootMeanSquare(_ samples: [Float]) -> Double {
        let meanSquare = samples.reduce(0.0) { partial, sample in
            partial + Double(sample * sample)
        } / Double(max(samples.count, 1))
        return sqrt(meanSquare)
    }
}
