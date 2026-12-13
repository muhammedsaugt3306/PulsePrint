import XCTest
import LoopLabCore
@testable import LoopLab

@MainActor
final class SavedLoopReplayControllerTests: XCTestCase {
    func testStartPreparesAndPlaysExactPersistedComposition() async throws {
        let playback = SavedLoopReplayPlayback()
        let controller = SavedLoopReplayController(playback: playback)
        let record = makeRecord(seed: 77)

        await controller.start(record: record)

        XCTAssertEqual(controller.state, .playing)
        XCTAssertEqual(controller.activeLoopID, record.id)
        XCTAssertEqual(controller.activeComposition, record.composition)
        XCTAssertEqual(playback.preparedCompositions, [record.composition])
        XCTAssertEqual(playback.playCount, 1)
        XCTAssertEqual(playback.stopCount, 1)
    }

    func testPauseAndResumeUseTheSamePreparedPlayback() async {
        let playback = SavedLoopReplayPlayback()
        let controller = SavedLoopReplayController(playback: playback)
        let record = makeRecord()

        await controller.start(record: record)
        controller.pause()

        XCTAssertEqual(controller.state, .paused)
        XCTAssertEqual(playback.pauseCount, 1)
        XCTAssertEqual(playback.preparedCompositions.count, 1)

        await controller.resume()

        XCTAssertEqual(controller.state, .playing)
        XCTAssertEqual(playback.resumeCount, 1)
        XCTAssertEqual(playback.preparedCompositions.count, 1)
    }

    func testFailedStartDoesNotPretendPlaybackAndRetryRecovers() async {
        let playback = SavedLoopReplayPlayback(prepareFailures: 1)
        let controller = SavedLoopReplayController(playback: playback)
        let record = makeRecord()

        await controller.start(record: record)

        XCTAssertEqual(controller.state, .failed)
        XCTAssertEqual(
            controller.lastFailureMessage,
            "This loop couldn't play. Try again."
        )
        XCTAssertEqual(playback.playCount, 0)

        await controller.start(record: record)

        XCTAssertEqual(controller.state, .playing)
        XCTAssertNil(controller.lastFailureMessage)
        XCTAssertEqual(playback.preparedCompositions.last, record.composition)
        XCTAssertEqual(playback.playCount, 1)
    }

    func testInterruptionStopsPlaybackAndCanRestartTheSameSavedComposition() async {
        let playback = SavedLoopReplayPlayback()
        let controller = SavedLoopReplayController(playback: playback)
        let record = makeRecord()

        await controller.start(record: record)
        playback.simulateInterruption()

        XCTAssertEqual(controller.state, .interrupted)
        XCTAssertEqual(controller.activeLoopID, record.id)
        XCTAssertEqual(
            controller.lastFailureMessage,
            "Playback stopped after an audio interruption."
        )

        await controller.start(record: record)

        XCTAssertEqual(controller.state, .playing)
        XCTAssertEqual(playback.preparedCompositions.last, record.composition)
        XCTAssertEqual(playback.playCount, 2)
    }

    func testBackgroundPausesPlayingLoopWithoutRepreparingIt() async {
        let playback = SavedLoopReplayPlayback()
        let controller = SavedLoopReplayController(playback: playback)
        let record = makeRecord()

        await controller.start(record: record)
        controller.suspendForBackground()

        XCTAssertEqual(controller.state, .paused)
        XCTAssertEqual(playback.pauseCount, 1)
        XCTAssertEqual(playback.preparedCompositions.count, 1)
    }

    func testStopClearsSavedPlaybackStateWithoutShuttingDownSharedOwner() async {
        let playback = SavedLoopReplayPlayback()
        let controller = SavedLoopReplayController(playback: playback)
        let record = makeRecord()

        await controller.start(record: record)
        controller.stop()

        XCTAssertEqual(controller.state, .idle)
        XCTAssertNil(controller.activeLoopID)
        XCTAssertNil(controller.activeComposition)
        XCTAssertNil(controller.lastFailureMessage)
        XCTAssertNil(playback.onPlaybackInterrupted)
        XCTAssertEqual(playback.shutdownCount, 0)
    }

    private func makeRecord(seed: UInt64 = 42) -> SavedLoopRecord {
        let composition = AfroGrooveComposer().compose(
            CompositionRequest(
                seed: seed,
                bars: 8,
                tempoBPM: 96,
                influence: MusicalInfluence(
                    grooveDensity: .steady,
                    breathingExpression: 0.5
                )
            )
        )
        let createdAt = Date(timeIntervalSince1970: 1_796_000_000)

        return SavedLoopRecord(
            id: UUID(),
            title: "First Loop",
            selectedKit: .afroGroove,
            composition: composition,
            createdAt: createdAt,
            savedAt: createdAt.addingTimeInterval(2)
        )
    }
}

@MainActor
private final class SavedLoopReplayPlayback: LoopFullAudioPlayback {
    enum Failure: Error {
        case unavailable
    }

    var onPlaybackInterrupted: (@MainActor () -> Void)?
    private(set) var preparedCompositions: [Composition] = []
    private(set) var playCount = 0
    private(set) var pauseCount = 0
    private(set) var resumeCount = 0
    private(set) var stopCount = 0
    private(set) var shutdownCount = 0
    private var prepareFailuresRemaining: Int

    init(prepareFailures: Int = 0) {
        prepareFailuresRemaining = prepareFailures
    }

    func prepare(_ composition: Composition) async throws {
        preparedCompositions.append(composition)
        if prepareFailuresRemaining > 0 {
            prepareFailuresRemaining -= 1
            throw Failure.unavailable
        }
    }

    func play() async throws {
        playCount += 1
    }

    func pause() {
        pauseCount += 1
    }

    func resume() async throws {
        resumeCount += 1
    }

    func stop() {
        stopCount += 1
    }

    func currentTransportPosition() -> LoopTransportPosition? {
        nil
    }

    func setTrackGain(_ gain: Float, for track: InstrumentTrack) {}

    func shutdown() {
        shutdownCount += 1
    }

    func simulateInterruption() {
        onPlaybackInterrupted?()
    }
}
