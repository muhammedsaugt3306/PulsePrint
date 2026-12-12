import XCTest
import LoopLabCore
@testable import LoopLab

@MainActor
final class LoopAudioEngineOwnerTests: XCTestCase {
    func testOwnerDoesNotCreateEngineUntilAudioIsRequested() {
        let owner = LoopAudioEngineOwner()

        XCTAssertFalse(owner.hasCreatedEngine)
        owner.stop()
        owner.pause()
        XCTAssertFalse(owner.hasCreatedEngine)
    }

    func testPrepareLazilyCreatesTheSingleEngine() async throws {
        let owner = LoopAudioEngineOwner()
        let composition = AfroGrooveComposer().compose(
            CompositionRequest(
                seed: 0,
                bars: 1,
                tempoBPM: 96,
                influence: MusicalInfluence(
                    grooveDensity: .steady,
                    breathingExpression: 0.5
                )
            )
        )

        try await owner.prepare(composition)

        XCTAssertTrue(owner.hasCreatedEngine)
        owner.shutdown()
        XCTAssertFalse(owner.hasCreatedEngine)
    }

    func testResumeFailsUnlessPreparedPlaybackIsActuallyPaused() async throws {
        let owner = LoopAudioEngineOwner()
        let composition = AfroGrooveComposer().compose(
            CompositionRequest(
                seed: 0,
                bars: 1,
                tempoBPM: 96,
                influence: MusicalInfluence(
                    grooveDensity: .steady,
                    breathingExpression: 0.5
                )
            )
        )

        try await owner.prepare(composition)

        do {
            try await owner.resume()
            XCTFail("Resume should fail unless prepared playback is actually paused.")
        } catch {
            // Expected: preparation alone is not a resumable playback state.
        }
        owner.shutdown()
    }

    func testCoordinatorSharesOneLazyAudioOwnerAcrossPlaybackSurfaces() {
        let coordinator = AppCoordinator()

        XCTAssertFalse(coordinator.audioEngineOwner.hasCreatedEngine)
        XCTAssertNotNil(coordinator.soundKitPreviewController)
        XCTAssertNotNil(coordinator.liveJamAudioController)
        XCTAssertFalse(coordinator.audioEngineOwner.hasCreatedEngine)
    }
}
