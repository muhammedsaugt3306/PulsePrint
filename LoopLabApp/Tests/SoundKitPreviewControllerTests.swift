import XCTest
import LoopLabCore
@testable import LoopLab

@MainActor
final class SoundKitPreviewControllerTests: XCTestCase {
    func testPreviewBuildsOneBarCompositionAndPlaysOnlyTheRequestedTrack() async throws {
        let playback = FakeLoopAudioPlayback()
        let controller = SoundKitPreviewController(playback: playback)

        await controller.togglePreview(.percussion)

        XCTAssertEqual(controller.state, .playing(.percussion))
        XCTAssertEqual(playback.playedTracks, [.percussion])
        let composition = try XCTUnwrap(playback.preparedCompositions.first)
        XCTAssertEqual(composition.bars, 1)
        XCTAssertEqual(composition.tempoBPM, 96)
        XCTAssertTrue(composition.events.contains { $0.track == .percussion })
        XCTAssertTrue(composition.events.contains { $0.track == .bass })
        XCTAssertTrue(composition.events.contains { $0.track == .keys })
    }

    func testTappingTheActiveInstrumentStopsItsPreview() async {
        let playback = FakeLoopAudioPlayback()
        let controller = SoundKitPreviewController(playback: playback)

        await controller.togglePreview(.percussion)
        await controller.togglePreview(.percussion)

        XCTAssertEqual(controller.state, .idle)
        XCTAssertEqual(playback.playedTracks, [.percussion])
        XCTAssertGreaterThanOrEqual(playback.stopCount, 2)
    }

    func testSelectingAnotherInstrumentReplacesTheCurrentPreview() async {
        let playback = FakeLoopAudioPlayback()
        let controller = SoundKitPreviewController(playback: playback)

        await controller.togglePreview(.percussion)
        await controller.togglePreview(.bass)

        XCTAssertEqual(controller.state, .playing(.bass))
        XCTAssertEqual(playback.playedTracks, [.percussion, .bass])
    }

    func testPreviewAutomaticallyStopsAfterItsOneBarDuration() async throws {
        let playback = FakeLoopAudioPlayback()
        let controller = SoundKitPreviewController(
            playback: playback,
            previewDuration: .milliseconds(20)
        )

        await controller.togglePreview(.keys)
        try await Task.sleep(for: .milliseconds(80))

        XCTAssertEqual(controller.state, .idle)
        XCTAssertGreaterThanOrEqual(playback.stopCount, 2)
    }

    func testPreparationFailureExposesRetryableStateWithoutPlaying() async {
        let playback = FakeLoopAudioPlayback()
        playback.shouldFailPreparation = true
        let controller = SoundKitPreviewController(playback: playback)

        await controller.togglePreview(.keys)

        XCTAssertEqual(controller.state, .failed(.keys))
        XCTAssertTrue(playback.playedTracks.isEmpty)
    }

    func testStoppingDuringPreparationRejectsLateCompletion() async {
        let playback = FakeLoopAudioPlayback()
        playback.prepareDelayNanoseconds = 50_000_000
        let controller = SoundKitPreviewController(playback: playback)

        let previewTask = Task { await controller.togglePreview(.bass) }
        try? await Task.sleep(for: .milliseconds(5))
        controller.stop()
        await previewTask.value

        XCTAssertEqual(controller.state, .idle)
        XCTAssertTrue(playback.playedTracks.isEmpty)
    }

    func testAudioInterruptionStopsPreviewAndClearsItsState() async {
        let playback = FakeLoopAudioPlayback()
        let controller = SoundKitPreviewController(playback: playback)

        await controller.togglePreview(.percussion)
        playback.interrupt()

        XCTAssertEqual(controller.state, .idle)
        XCTAssertGreaterThanOrEqual(playback.stopCount, 2)
    }

    func testShutdownStopsAndReleasesThePlaybackService() async {
        let playback = FakeLoopAudioPlayback()
        let controller = SoundKitPreviewController(playback: playback)

        await controller.togglePreview(.bass)
        controller.shutdown()

        XCTAssertEqual(controller.state, .idle)
        XCTAssertEqual(playback.shutdownCount, 1)
    }
}

@MainActor
private final class FakeLoopAudioPlayback: LoopAudioPlayback {
    enum Failure: Error {
        case preparation
        case playback
    }

    var onPlaybackInterrupted: (@MainActor () -> Void)?
    var preparedCompositions: [Composition] = []
    var playedTracks: [InstrumentTrack] = []
    var stopCount = 0
    var shutdownCount = 0
    var shouldFailPreparation = false
    var shouldFailPlayback = false
    var prepareDelayNanoseconds: UInt64 = 0

    func prepare(_ composition: Composition) async throws {
        preparedCompositions.append(composition)
        if prepareDelayNanoseconds > 0 {
            try await Task.sleep(nanoseconds: prepareDelayNanoseconds)
        }
        if shouldFailPreparation {
            throw Failure.preparation
        }
    }

    func playPreview(_ track: InstrumentTrack) throws {
        if shouldFailPlayback { throw Failure.playback }
        playedTracks.append(track)
    }

    func stop() { stopCount += 1 }
    func shutdown() { shutdownCount += 1 }
    func interrupt() { onPlaybackInterrupted?() }
}
