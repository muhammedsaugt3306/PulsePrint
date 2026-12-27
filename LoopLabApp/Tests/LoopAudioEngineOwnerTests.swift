import Foundation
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
        owner.setKeysFilterOpenness(0.8)
        XCTAssertFalse(owner.hasCreatedEngine)
    }

    func testKeysFilterOpennessIsFiniteAndBounded() {
        let engine = LoopAudioEngine()

        engine.setKeysFilterOpenness(0.82)
        XCTAssertEqual(engine.keysFilterOpenness, 0.82, accuracy: 0.000_001)

        engine.setKeysFilterOpenness(1.5)
        XCTAssertEqual(engine.keysFilterOpenness, 1, accuracy: 0.000_001)

        engine.setKeysFilterOpenness(.nan)
        XCTAssertEqual(engine.keysFilterOpenness, 0.5, accuracy: 0.000_001)
        engine.shutdown()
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

    func testPrepareLiveJamLazilyCreatesEngineWithAuthoredPercussionVariants() async throws {
        let owner = LoopAudioEngineOwner()
        let composer = AfroGrooveComposer()
        let base = composer.compose(
            CompositionRequest(
                seed: 7,
                bars: 1,
                tempoBPM: 96,
                influence: MusicalInfluence(
                    grooveDensity: .steady,
                    breathingExpression: 0.5
                )
            )
        )
        let sparse = composer.compose(
            CompositionRequest(
                seed: 7,
                bars: 1,
                tempoBPM: 96,
                influence: MusicalInfluence(
                    grooveDensity: .sparse,
                    breathingExpression: 0.5
                )
            )
        )
        let driving = composer.compose(
            CompositionRequest(
                seed: 7,
                bars: 1,
                tempoBPM: 96,
                influence: MusicalInfluence(
                    grooveDensity: .driving,
                    breathingExpression: 0.5
                )
            )
        )

        let softKeys = composer.compose(
            CompositionRequest(
                seed: 7,
                bars: 1,
                tempoBPM: 96,
                influence: MusicalInfluence(
                    grooveDensity: .steady,
                    breathingExpression: KeysArrangement.soft.breathingExpression
                )
            )
        )
        let liftedKeys = composer.compose(
            CompositionRequest(
                seed: 7,
                bars: 1,
                tempoBPM: 96,
                influence: MusicalInfluence(
                    grooveDensity: .steady,
                    breathingExpression: KeysArrangement.lifted.breathingExpression
                )
            )
        )

        try await owner.prepareLiveJam(
            base,
            percussionVariants: [
                .sparse: sparse,
                .steady: base,
                .driving: driving,
            ],
            keysVariants: [
                .soft: softKeys,
                .open: base,
                .lifted: liftedKeys,
            ],
            bassVariants: [:]
        )

        XCTAssertTrue(owner.hasCreatedEngine)
        owner.setPercussionDensity(.sparse)
        owner.setPercussionDensity(.driving)
        owner.setKeysArrangement(.soft)
        owner.setKeysArrangement(.lifted)
        owner.shutdown()
        XCTAssertFalse(owner.hasCreatedEngine)
    }

#if DEBUG
    func testLiveJamCanonicalBuffersMatchTheSelectedVariantsNotStartupComposition() async throws {
        let engine = LoopAudioEngine()
        let composer = AfroGrooveComposer()
        func composition(density: GrooveDensity, keys: KeysArrangement, bass: BassArrangement) -> Composition {
            composer.compose(.init(seed: 7, bars: 1,
                influence: .init(grooveDensity: density, breathingExpression: keys.breathingExpression),
                bassArrangement: bass))
        }
        let startup = composition(density: .driving, keys: .lifted, bass: .run)
        let drumVariants = Dictionary(uniqueKeysWithValues: GrooveDensity.allCases.map {
            ($0, composition(density: $0, keys: .lifted, bass: .run))
        })
        let keysVariants = Dictionary(uniqueKeysWithValues: KeysArrangement.allCases.map {
            ($0, composition(density: .driving, keys: $0, bass: .run))
        })
        let bassVariants = Dictionary(uniqueKeysWithValues: BassArrangement.allCases.map {
            ($0, composition(density: .driving, keys: .lifted, bass: $0))
        })
        try await engine.prepareLiveJam(startup, percussionVariants: drumVariants,
                                        keysVariants: keysVariants, bassVariants: bassVariants)
        XCTAssertEqual(engine.state, .ready)
        let renderer = CompositionAudioRenderer()
        let steady = try renderer.render(XCTUnwrap(drumVariants[.steady]), tracks: [.percussion])
        XCTAssertEqual(engine.preparedTrackSamples(for: .percussion), steady.tracks.first?.samples)
        let open = try renderer.render(XCTUnwrap(keysVariants[.open]), tracks: [.keys])
        XCTAssertEqual(engine.preparedTrackSamples(for: .keys), open.tracks.first?.samples)
        let groove = try renderer.render(XCTUnwrap(bassVariants[.groove]), tracks: [.bass])
        XCTAssertEqual(engine.preparedTrackSamples(for: .bass), groove.tracks.first?.samples)
        engine.setBassArrangement(.run)
        let run = try renderer.render(XCTUnwrap(bassVariants[.run]), tracks: [.bass])
        XCTAssertEqual(engine.preparedTrackSamples(for: .bass), run.tracks.first?.samples)
        XCTAssertNotEqual(groove.tracks.first?.samples, run.tracks.first?.samples)
        engine.shutdown()
    }

    func testLiveJamMissingCanonicalSlotsKeepOriginalTrackSamples() async throws {
        let engine = LoopAudioEngine()
        let composition = AfroGrooveComposer().compose(
            .init(seed: 19, bars: 1, tempoBPM: 96,
                  influence: .init(grooveDensity: .steady, breathingExpression: 0.5))
        )
        defer { engine.shutdown() }
        try await engine.prepareLiveJam(composition, percussionVariants: [:],
                                        keysVariants: [:], bassVariants: [:])
        let expected = try CompositionAudioRenderer().render(composition)
        XCTAssertEqual(engine.state, .ready)
        for track in expected.tracks {
            XCTAssertEqual(engine.preparedTrackSamples(for: track.track), track.samples)
        }
    }
#endif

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

    func testStaleActivationCannotQueueDeactivationBehindNewerPlayback() async throws {
        let sessionWorker = ControllableAudioSessionWorker()
        let engine = LoopAudioEngine(audioSessionWorker: sessionWorker)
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

        try await engine.prepare(composition)

        let firstPlay = Task { @MainActor in
            try await engine.play()
        }
        let firstActivationQueued = await sessionWorker.waitForActivationCount(1)
        XCTAssertTrue(firstActivationQueued)

        let secondPlay = Task { @MainActor in
            try await engine.play()
        }
        let secondActivationQueued = await sessionWorker.waitForActivationCount(2)
        XCTAssertTrue(secondActivationQueued)

        sessionWorker.resumeNextActivation(with: .success(()))

        do {
            try await firstPlay.value
            XCTFail("The superseded activation must be rejected.")
        } catch is CancellationError {
            // Expected.
        } catch {
            XCTFail("Expected CancellationError, got \(error).")
        }

        XCTAssertEqual(
            sessionWorker.scheduledDeactivationCount,
            0,
            "A stale activation must not enqueue deactivation behind newer playback."
        )

        sessionWorker.resumeNextActivation(
            with: .failure(TestAudioSessionError.intentional)
        )
        do {
            try await secondPlay.value
            XCTFail("The injected second activation failure should propagate.")
        } catch TestAudioSessionError.intentional {
            // Expected; the real AVAudioEngine never starts in this regression test.
        } catch {
            XCTFail("Expected the injected audio-session failure, got \(error).")
        }

        XCTAssertEqual(sessionWorker.scheduledDeactivationCount, 0)
        engine.stop()
        XCTAssertEqual(sessionWorker.scheduledDeactivationCount, 1)
    }

    func testCoordinatorSharesOneLazyAudioOwnerAcrossPlaybackSurfaces() {
        let coordinator = AppCoordinator()

        XCTAssertFalse(coordinator.audioEngineOwner.hasCreatedEngine)
        XCTAssertNotNil(coordinator.soundKitPreviewController)
        XCTAssertNotNil(coordinator.liveJamAudioController)
        XCTAssertNotNil(coordinator.savedLoopReplayController)
        XCTAssertEqual(coordinator.savedLoopReplayController.state, .idle)
        XCTAssertFalse(coordinator.audioEngineOwner.hasCreatedEngine)
    }
}


private enum TestAudioSessionError: Error {
    case intentional
}

private final class ControllableAudioSessionWorker: AudioSessionWorking, @unchecked Sendable {
    private let lock = NSLock()
    private var activationContinuations: [CheckedContinuation<Void, Error>] = []
    private var activationRequests = 0
    private var deactivationRequests = 0

    var scheduledDeactivationCount: Int {
        lock.withLock { deactivationRequests }
    }

    func activatePlayback() async throws {
        try await withCheckedThrowingContinuation { continuation in
            lock.withLock {
                activationRequests += 1
                activationContinuations.append(continuation)
            }
        }
    }

    func deactivate() async {
        // Preparation deactivation is deliberately immediate in this test fake.
    }

    func scheduleDeactivation() {
        lock.withLock {
            deactivationRequests += 1
        }
    }

    func waitForActivationCount(
        _ expectedCount: Int,
        attempts: Int = 1_000
    ) async -> Bool {
        for _ in 0..<attempts {
            let hasExpectedCount = lock.withLock {
                activationRequests >= expectedCount
            }
            if hasExpectedCount {
                return true
            }
            try? await Task.sleep(for: .milliseconds(1))
        }

        return lock.withLock {
            activationRequests >= expectedCount
        }
    }

    func resumeNextActivation(with result: Result<Void, Error>) {
        let continuation = lock.withLock {
            activationContinuations.isEmpty
                ? nil
                : activationContinuations.removeFirst()
        }

        switch result {
        case .success:
            continuation?.resume()
        case .failure(let error):
            continuation?.resume(throwing: error)
        }
    }
}
