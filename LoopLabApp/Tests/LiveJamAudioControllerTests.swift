import XCTest
import LoopLabCore
@testable import LoopLab

@MainActor
final class LiveJamAudioControllerTests: XCTestCase {
    func testAdaptiveQueueUsesNewProfileAndProjectsTheActuallyScheduledBar() async throws {
        let playback = FakeFullPlayback()
        playback.supportsAdaptiveLiveJam = true
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback, projectionInterval: .milliseconds(10))
        let low = BodyDrivenMusicalProfile(pulseEnergy: 0.20, breathingEnergy: 0.20,
            chestPosition: 0.25, chestMotion: 0.15, fingerprintSeed: 0x101,
            abdomenPosition: 0.20, abdomenMotion: 0.15)
        let high = BodyDrivenMusicalProfile(pulseEnergy: 0.85, breathingEnergy: 0.82,
            chestPosition: 0.82, chestMotion: 0.90, fingerprintSeed: 0xF17,
            abdomenPosition: 0.72, abdomenMotion: 0.85)
        await controller.start(sessionID: UUID(), selectedKit: .afroGroove,
                               bodyProfile: low, adaptiveSensing: true)
        defer { controller.stop() }
        for _ in 0..<60 {
            if playback.adaptiveBars[1] != nil { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        let first = try XCTUnwrap(playback.adaptiveBars[1])
        controller.updateAdaptiveProfile(high, now: Date().timeIntervalSince1970)
        playback.position = position(bar: 1, beat: 0)
        for _ in 0..<60 {
            if playback.adaptiveBars[2] != nil { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        let second = try XCTUnwrap(playback.adaptiveBars[2])
        XCTAssertNotEqual(first.events, second.events)
        XCTAssertTrue(second.events.contains { $0.voice == .keysPluck })
        XCTAssertTrue(second.events.contains { $0.voice == .bassSynth })
        playback.position = position(bar: 2, beat: 0)
        for _ in 0..<60 {
            if controller.barNumber == 3 { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        XCTAssertTrue(controller.isSignalDrivenBar)
        XCTAssertEqual(controller.activeComposition?.rebasedBar(at: 2).events, second.events)
        XCTAssertEqual(controller.patternSteps(for: .keys),
            Array(Set(second.events.filter { $0.track == .keys }.map(\.step))).sorted())
    }

    func testAdaptiveSurpriseSchedulesAnActualFourHitOpenHatFillEvenWhenDrumsAreAlreadyFull() async throws {
        let playback = FakeFullPlayback()
        playback.supportsAdaptiveLiveJam = true
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback, projectionInterval: .milliseconds(10))
        let profile = BodyDrivenMusicalProfile(pulseEnergy: 0.85, breathingEnergy: 0.5,
            chestPosition: 0.5, chestMotion: 0.2, fingerprintSeed: 0x147)
        await controller.start(sessionID: UUID(), selectedKit: .afroGroove,
                               bodyProfile: profile, adaptiveSensing: true)
        defer { controller.stop() }
        for _ in 0..<100 {
            if playback.adaptiveBars[1] != nil { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        _ = try XCTUnwrap(playback.adaptiveBars[1])
        XCTAssertEqual(controller.activePulseDensity, .driving)
        let now = Date().timeIntervalSince1970
        controller.updateAdaptiveProfile(profile, now: now)
        controller.applySensingSnapshot(sensingSnapshot(expression: ExpressionObservation(
            timestamp: now, stable: true, scores: [.init(kind: .surprise, confidence: 93)]
        )), now: now)
        playback.position = position(bar: 1, beat: 0)
        for _ in 0..<100 {
            if playback.adaptiveBars[2] != nil { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        let fill = try XCTUnwrap(playback.adaptiveBars[2])
        XCTAssertEqual(fill.events.filter { $0.voice == .openHat }.map(\.step).sorted(), [12, 13, 14, 15])
    }

    func testAdaptiveSmileSchedulesLeadPhraseEvenWhenKeysAreAlreadyLifted() async throws {
        let playback = FakeFullPlayback()
        playback.supportsAdaptiveLiveJam = true
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback, projectionInterval: .milliseconds(10))
        let profile = BodyDrivenMusicalProfile(pulseEnergy: 0.5, breathingEnergy: 0.85,
            chestPosition: 0.5, chestMotion: 0.8, fingerprintSeed: 0x267)
        await controller.start(sessionID: UUID(), selectedKit: .afroGroove,
                               bodyProfile: profile, adaptiveSensing: true)
        defer { controller.stop() }
        for _ in 0..<100 {
            if playback.adaptiveBars[1] != nil { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        _ = try XCTUnwrap(playback.adaptiveBars[1])
        XCTAssertEqual(controller.activeKeysArrangement, .lifted)
        let now = Date().timeIntervalSince1970
        controller.updateAdaptiveProfile(profile, now: now)
        controller.applySensingSnapshot(sensingSnapshot(expression: ExpressionObservation(
            timestamp: now, stable: true, scores: [.init(kind: .happy, confidence: 93)]
        )), now: now)
        playback.position = position(bar: 1, beat: 0)
        for _ in 0..<100 {
            if playback.adaptiveBars[2] != nil { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        let phrase = try XCTUnwrap(playback.adaptiveBars[2])
        let lead = phrase.events.filter { $0.voice == .keysLead }
        XCTAssertEqual(lead.map(\.step).sorted(), [0, 3, 6, 8, 11, 14])
    }

    func testAdaptiveLossOfFreshProfileRetainsLastAuthoredIdentityWithoutClaimingLiveInput() async throws {
        let playback = FakeFullPlayback()
        playback.supportsAdaptiveLiveJam = true
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback, projectionInterval: .milliseconds(10))
        let profile = BodyDrivenMusicalProfile(pulseEnergy: 0.85, breathingEnergy: 0.82,
            chestPosition: 0.5, chestMotion: 0.8, fingerprintSeed: 0xF17,
            abdomenPosition: 0.8, abdomenMotion: 0.85)
        await controller.start(sessionID: UUID(), selectedKit: .afroGroove,
                               bodyProfile: profile, adaptiveSensing: true)
        defer { controller.stop() }
        for _ in 0..<100 {
            if playback.adaptiveBars[1] != nil { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        _ = try XCTUnwrap(playback.adaptiveBars[1])
        controller.updateAdaptiveProfile(nil, now: Date().timeIntervalSince1970)
        playback.position = position(bar: 1, beat: 0)
        for _ in 0..<100 {
            if playback.adaptiveBars[2] != nil { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        let retained = try XCTUnwrap(playback.adaptiveBars[2])
        let expected = AfroGrooveProfile.bounce.makeComposition(seed: profile.fingerprintSeed,
            bars: 8, density: .driving, breathingExpression: KeysArrangement.lifted.breathingExpression,
            bodyProfile: profile, bassArrangement: .run).rebasedBar(at: 2)
        XCTAssertEqual(retained.events, expected.events)
        playback.position = position(bar: 2, beat: 0)
        for _ in 0..<100 {
            if controller.barNumber == 3 { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        XCTAssertEqual(controller.barNumber, 3)
        XCTAssertFalse(controller.isSignalDrivenBar)
    }

    func testAdaptiveSessionRespondsToPersonalPulseAndBreathChangesWithinAbsoluteBands() async {
        let playback = FakeFullPlayback()
        playback.supportsAdaptiveLiveJam = true
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback, startsProjectionAutomatically: false)
        await controller.start(sessionID: UUID(), selectedKit: .afroGroove, adaptiveSensing: true)
        defer { controller.stop() }
        let now = Date().timeIntervalSince1970
        func measurement(_ value: Double, _ time: TimeInterval) -> TimedSignalSample<Double> {
            TimedSignalSample(value: value, timestamp: time, confidence: 95, stable: true)
        }
        controller.applySensingSnapshot(
            sensingSnapshot(pulse: measurement(67, now), breath: measurement(10, now)), now: now
        )
        controller.applySensingSnapshot(
            sensingSnapshot(pulse: measurement(73, now + 1), breath: measurement(13, now + 1)), now: now + 1
        )
        XCTAssertEqual(controller.pendingDrumPatternLabel, "Full")
        XCTAssertEqual(controller.pendingKeysEnergyLabel, "Lifted")
        controller.applySensingSnapshot(sensingSnapshot(validation: .excessiveMotion), now: now + 2)
        XCTAssertNil(controller.pendingDrumPatternLabel)
        XCTAssertNil(controller.pendingKeysEnergyLabel)
    }

    func testStartPreparesEightBarAfroGrooveAndBeginsPlayback() async throws {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback)

        let sessionID = UUID(uuidString: "A17E2B8C-3D41-4E67-9A12-6C5D4F3B2A10")!
        await controller.start(sessionID: sessionID, selectedKit: .afroGroove)

        XCTAssertEqual(controller.state, .playing)
        XCTAssertEqual(controller.activeSessionID, sessionID)
        XCTAssertEqual(controller.barNumber, 1)
        XCTAssertEqual(controller.stepNumber, 1)
        XCTAssertEqual(playback.playCount, 1)

        let composition = try XCTUnwrap(playback.preparedCompositions.first)
        XCTAssertEqual(composition.bars, 8)
        XCTAssertEqual(composition.tempoBPM, 96)
        XCTAssertFalse(composition.events.isEmpty)
        XCTAssertEqual(
            Set(playback.preparedPercussionVariants.keys),
            Set(GrooveDensity.allCases)
        )
        XCTAssertEqual(playback.percussionDensityChanges, [.steady])
        XCTAssertEqual(
            Set(playback.preparedKeysVariants.keys),
            Set(KeysArrangement.allCases)
        )
        XCTAssertEqual(playback.keysArrangementChanges, [.open])

        let expectedPercussionSteps = Array(
            Set(
                composition.events
                    .filter { $0.track == .percussion && $0.bar == 0 }
                    .map(\.step)
            )
        ).sorted()
        XCTAssertEqual(
            controller.patternSteps(for: .percussion),
            expectedPercussionSteps
        )
    }

    func testSensingBodyProfileOverridesSessionUUIDAndChangesThePreparedMusic() async throws {
        let sessionID = UUID(uuidString: "A17E2B8C-3D41-4E67-9A12-6C5D4F3B2A10")!
        let firstPlayback = FakeFullPlayback()
        firstPlayback.position = position(bar: 0, beat: 0)
        let firstController = LiveJamAudioController(playback: firstPlayback)
        let firstProfile = BodyDrivenMusicalProfile(
            pulseEnergy: 0.2,
            breathingEnergy: 0.25,
            chestPosition: 0.3,
            chestMotion: 0.2,
            fingerprintSeed: 0x1111,
            abdomenPosition: 0.2, abdomenMotion: 0.2
        )

        await firstController.start(
            sessionID: sessionID,
            selectedKit: .afroGroove,
            bodyProfile: firstProfile
        )

        let secondPlayback = FakeFullPlayback()
        secondPlayback.position = position(bar: 0, beat: 0)
        let secondController = LiveJamAudioController(playback: secondPlayback)
        let secondProfile = BodyDrivenMusicalProfile(
            pulseEnergy: 0.85,
            breathingEnergy: 0.8,
            chestPosition: 0.8,
            chestMotion: 0.9,
            fingerprintSeed: 0xEEEE,
            abdomenPosition: 0.85, abdomenMotion: 0.9
        )

        await secondController.start(
            sessionID: sessionID,
            selectedKit: .afroGroove,
            bodyProfile: secondProfile
        )

        let first = try XCTUnwrap(firstPlayback.preparedCompositions.first)
        let second = try XCTUnwrap(secondPlayback.preparedCompositions.first)
        XCTAssertNotEqual(first.events, second.events)
        XCTAssertEqual(firstController.bodyDrivenProfile, firstProfile)
        XCTAssertEqual(secondController.bodyDrivenProfile, secondProfile)
        XCTAssertEqual(firstController.activePulseDensity, .sparse)
        XCTAssertEqual(secondController.activePulseDensity, .driving)
        XCTAssertEqual(firstController.activeKeysArrangement, .soft)
        XCTAssertEqual(secondController.activeKeysArrangement, .lifted)
        XCTAssertEqual(firstController.activeBassArrangement, .hold)
        XCTAssertEqual(secondController.activeBassArrangement, .run)
        for track in InstrumentTrack.allCases {
            XCTAssertNotEqual(first.events.filter { $0.track == track },
                              second.events.filter { $0.track == track })
        }
    }

    func testFocusedDrumVoicePatternsAreSeparatedFromTheCombinedDrumLane() async throws {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback)
        await controller.start(
            sessionID: UUID(),
            selectedKit: .afroGroove
        )

        let kick = controller.patternEvents(for: .kick)
        let clap = controller.patternEvents(for: .clap)
        let closedHat = controller.patternEvents(for: .closedHat)
        let shaker = controller.patternEvents(for: .shaker)
        let combined = controller.patternEvents(for: .percussion)

        XCTAssertFalse(kick.isEmpty)
        XCTAssertFalse(clap.isEmpty)
        XCTAssertFalse(closedHat.isEmpty)
        XCTAssertFalse(shaker.isEmpty)
        XCTAssertTrue(kick.allSatisfy { $0.voice == .kick })
        XCTAssertTrue(clap.allSatisfy { $0.voice == .clap })
        XCTAssertTrue(closedHat.allSatisfy { $0.voice == .closedHat })
        XCTAssertTrue(shaker.allSatisfy { $0.voice == .shaker })
        XCTAssertEqual(combined.count, kick.count + clap.count + closedHat.count + shaker.count)
        XCTAssertEqual(controller.patternSteps(for: .kick), Array(Set(kick.map(\.step))).sorted())
    }

    func testSelectedAfroProfileChangesTempoAndTonalCentreWithoutDesynchronizingTracks() async throws {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback)

        await controller.start(
            sessionID: UUID(),
            selectedKit: .afroGroove,
            profile: .drive
        )

        let composition = try XCTUnwrap(playback.preparedCompositions.first)
        XCTAssertEqual(composition.tempoBPM, AfroGrooveProfile.drive.tempoBPM)
        XCTAssertEqual(composition.bars, 8)
        XCTAssertFalse(composition.events.filter { $0.track == .percussion }.isEmpty)
        XCTAssertFalse(composition.events.filter { $0.track == .bass }.isEmpty)
        XCTAssertFalse(composition.events.filter { $0.track == .keys }.isEmpty)

        let expected = AfroGrooveProfile.drive.makeComposition(
            seed: composition.seed ^ 0xD21FE,
            bars: 8,
            density: .driving,
            breathingExpression: 0.5
        )
        XCTAssertEqual(controller.activePulseDensity, .driving)
        XCTAssertEqual(
            composition.events.filter { $0.track == .bass }.first?.midiNote,
            expected.events.filter { $0.track == .bass }.first?.midiNote
        )
    }

    func testPreparedKeysVariantsStayInSelectedKeyAndRetainResolvedSeed() async throws {
        for profile in AfroGrooveProfile.allCases {
            let playback = FakeFullPlayback()
            playback.position = position(bar: 0, beat: 0)
            let controller = LiveJamAudioController(playback: playback, startsProjectionAutomatically: false)
            await controller.start(sessionID: UUID(), selectedKit: .afroGroove, profile: profile)
            let base = try XCTUnwrap(playback.preparedCompositions.first)
            XCTAssertEqual(controller.activePulseDensity, profile.startingDensity)
            for arrangement in KeysArrangement.allCases {
                let actual = try XCTUnwrap(playback.preparedKeysVariants[arrangement])
                let expected = profile.makeResolvedComposition(
                    seed: base.seed, bars: base.bars, density: profile.startingDensity,
                    breathingExpression: arrangement.breathingExpression, bodyProfile: nil
                )
                XCTAssertEqual(actual.events.filter { $0.track == .keys },
                               expected.events.filter { $0.track == .keys })
                XCTAssertEqual(actual.seed, base.seed)
            }
            controller.stop()
        }
    }

    func testTouchPatternControlSwitchesAudibleAuthoredDrumsImmediately() async throws {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback)

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        controller.selectDrumPattern(.driving)

        XCTAssertEqual(controller.activePulseDensity, .driving)
        XCTAssertEqual(playback.percussionDensityChanges, [.steady, .driving])
        XCTAssertEqual(controller.drumPatternLabel, "Full")
        XCTAssertEqual(controller.lastSignalEffectMessage, "You switched Drums to Full.")
        XCTAssertEqual(controller.signalAffectedTrack, .percussion)

        let driving = try XCTUnwrap(playback.preparedPercussionVariants[.driving])
        XCTAssertEqual(
            controller.patternSteps(for: .percussion),
            Array(Set(driving.events.filter { $0.track == .percussion && $0.bar == 0 }.map(\.step))).sorted()
        )
    }

    func testTouchKeysControlSwitchesAudibleAuthoredPhraseImmediately() async throws {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback)

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        controller.selectKeysArrangement(.lifted)

        XCTAssertEqual(controller.activeKeysArrangement, .lifted)
        XCTAssertEqual(playback.keysArrangementChanges, [.open, .lifted])
        XCTAssertEqual(controller.keysEnergyLabel, "Lifted")
        XCTAssertEqual(controller.lastSignalEffectMessage, "You lifted the Keys phrase.")
        XCTAssertEqual(controller.signalAffectedTrack, .keys)

        let lifted = try XCTUnwrap(playback.preparedKeysVariants[.lifted])
        XCTAssertEqual(
            controller.patternSteps(for: .keys),
            Array(Set(lifted.events.filter { $0.track == .keys && $0.bar == 0 }.map(\.step))).sorted()
        )
        XCTAssertEqual(playback.trackGains[.keys], 1)
    }

    func testPatternStepsFollowTheCurrentAudioClockBar() async throws {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 3, beat: 0, step: 0)
        let controller = LiveJamAudioController(playback: playback)

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)

        let composition = try XCTUnwrap(playback.preparedCompositions.first)
        let expectedBassSteps = Array(
            Set(
                composition.events
                    .filter { $0.track == .bass && $0.bar == 3 }
                    .map(\.step)
            )
        ).sorted()

        XCTAssertEqual(controller.patternSteps(for: .bass), expectedBassSteps)
        XCTAssertEqual(
            controller.patternEvents(for: .bass).map(\.step),
            composition.events
                .filter { $0.track == .bass && $0.bar == 3 }
                .sorted { lhs, rhs in
                    if lhs.step != rhs.step { return lhs.step < rhs.step }
                    return lhs.midiNote < rhs.midiNote
                }
                .map(\.step)
        )
    }

    func testStablePulseSchedulesAuthoredDrumPatternAndAppliesOnlyAtNextBar() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(
            playback: playback,
            projectionInterval: .milliseconds(10)
        )

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        controller.applySensingSnapshot(
            sensingSnapshot(
                pulse: TimedSignalSample(
                    value: 55,
                    timestamp: 100,
                    confidence: 90,
                    stable: true
                )
            ),
            now: 100
        )

        XCTAssertEqual(controller.activePulseDensity, .steady)
        XCTAssertEqual(playback.percussionDensityChanges, [.steady])
        XCTAssertEqual(controller.pendingDrumPatternLabel, "Light")
        XCTAssertNil(controller.lastChangeSource)

        playback.position = position(bar: 1, beat: 0)
        try? await Task.sleep(for: .milliseconds(35))

        XCTAssertEqual(controller.activePulseDensity, .sparse)
        XCTAssertEqual(playback.percussionDensityChanges, [.steady, .sparse])
        XCTAssertEqual(playback.trackGains[.percussion], 1)

        let sparseVariant = playback.preparedPercussionVariants[.sparse]
        let expectedSparseSteps = Array(
            Set(
                sparseVariant?.events
                    .filter { $0.track == .percussion && $0.bar == 1 }
                    .map(\.step) ?? []
            )
        ).sorted()
        XCTAssertEqual(
            controller.patternSteps(for: .percussion),
            expectedSparseSteps
        )
        XCTAssertEqual(
            controller.lastSignalEffectMessage,
            "Pulse opened a lighter drum pattern."
        )
        XCTAssertEqual(controller.signalAffectedTrack, .percussion)
        XCTAssertEqual(controller.lastChangeSource, .pulse)
        XCTAssertEqual(controller.reactionSequence, 1)
        XCTAssertNil(controller.pendingDrumPatternLabel)
    }

    func testStableFreshBreathingSchedulesAuthoredKeysPhraseAtNextBar() async throws {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(
            playback: playback,
            projectionInterval: .milliseconds(10)
        )

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        controller.applySensingSnapshot(
            sensingSnapshot(
                breath: TimedSignalSample(
                    value: 6,
                    timestamp: 100,
                    confidence: 90,
                    stable: true
                )
            ),
            now: 100
        )

        XCTAssertEqual(controller.activeKeysArrangement, .open)
        XCTAssertEqual(playback.keysArrangementChanges, [.open])
        XCTAssertNil(controller.lastSignalEffectMessage)
        XCTAssertEqual(controller.pendingKeysEnergyLabel, "Soft")
        XCTAssertNil(controller.lastChangeSource)

        playback.position = position(bar: 1, beat: 0)
        try? await Task.sleep(for: .milliseconds(35))

        XCTAssertEqual(controller.activeKeysArrangement, .soft)
        XCTAssertEqual(playback.keysArrangementChanges, [.open, .soft])
        XCTAssertEqual(playback.trackGains[.keys], 1)
        XCTAssertEqual(controller.keysEnergyLabel, "Soft")
        XCTAssertEqual(controller.lastSignalEffectMessage, "Breath softened the Keys phrase.")
        XCTAssertEqual(controller.signalAffectedTrack, .keys)
        XCTAssertEqual(controller.lastChangeSource, .breath)
        XCTAssertEqual(controller.reactionSequence, 1)
        XCTAssertNil(controller.pendingKeysEnergyLabel)

        let soft = try XCTUnwrap(playback.preparedKeysVariants[.soft])
        XCTAssertEqual(
            controller.patternSteps(for: .keys),
            Array(Set(soft.events.filter { $0.track == .keys && $0.bar == 1 }.map(\.step))).sorted()
        )
    }


    func testAcceptedSignalTrajectoryPreservesEarlierBarsInFinishedComposition() async throws {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0, step: 0)
        let controller = LiveJamAudioController(
            playback: playback,
            projectionInterval: .milliseconds(10)
        )

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        let opening = try XCTUnwrap(controller.activeComposition)
        let openingBarZero = opening.events.filter {
            $0.track == .percussion && $0.bar == 0
        }

        controller.applySensingSnapshot(
            sensingSnapshot(
                pulse: TimedSignalSample(
                    value: 55, timestamp: 100, confidence: 90, stable: true
                )
            ),
            now: 100
        )
        playback.position = position(bar: 1, beat: 0, step: 0)
        try? await Task.sleep(for: .milliseconds(35))

        let afterSparse = try XCTUnwrap(controller.activeComposition)
        XCTAssertEqual(
            afterSparse.events.filter { $0.track == .percussion && $0.bar == 0 },
            openingBarZero,
            "A bar already performed must not be rewritten by a later Pulse decision."
        )
        let sparseBarOne = afterSparse.events.filter {
            $0.track == .percussion && $0.bar == 1
        }
        XCTAssertEqual(controller.activePulseDensity, .sparse)

        controller.applySensingSnapshot(
            sensingSnapshot(
                pulse: TimedSignalSample(
                    value: 120, timestamp: 101, confidence: 90, stable: true
                )
            ),
            now: 101
        )
        playback.position = position(bar: 2, beat: 0, step: 0)
        try? await Task.sleep(for: .milliseconds(35))

        let afterDriving = try XCTUnwrap(controller.activeComposition)
        XCTAssertEqual(
            afterDriving.events.filter { $0.track == .percussion && $0.bar == 0 },
            openingBarZero
        )
        XCTAssertEqual(
            afterDriving.events.filter { $0.track == .percussion && $0.bar == 1 },
            sparseBarOne,
            "The second Pulse decision must not erase the first accepted bar-level change."
        )
        XCTAssertEqual(controller.activePulseDensity, .driving)

        let drivingVariant = try XCTUnwrap(playback.preparedPercussionVariants[.driving])
        XCTAssertEqual(
            afterDriving.events.filter { $0.track == .percussion && $0.bar == 2 },
            drivingVariant.events.filter { $0.track == .percussion && $0.bar == 2 }
        )
    }

    func testTouchEditPreservesEventsAlreadyHeardEarlierInTheCurrentBar() async throws {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 2, beat: 2, step: 9)
        let controller = LiveJamAudioController(playback: playback)
        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)

        let before = try XCTUnwrap(controller.activeComposition)
        let alreadyHeard = before.events.filter {
            $0.track == .keys && ($0.bar < 2 || ($0.bar == 2 && $0.step < 9))
        }

        controller.selectKeysArrangement(.lifted)
        let after = try XCTUnwrap(controller.activeComposition)
        XCTAssertEqual(
            after.events.filter {
                $0.track == .keys && ($0.bar < 2 || ($0.bar == 2 && $0.step < 9))
            },
            alreadyHeard
        )
    }

    func testNewestValidSignalCanCancelAPendingBarBoundaryMove() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(
            playback: playback,
            projectionInterval: .milliseconds(10)
        )

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)

        controller.applySensingSnapshot(
            sensingSnapshot(
                pulse: TimedSignalSample(
                    value: 55,
                    timestamp: 100,
                    confidence: 90,
                    stable: true
                ),
                breath: TimedSignalSample(
                    value: 6,
                    timestamp: 100,
                    confidence: 90,
                    stable: true
                )
            ),
            now: 100
        )

        // Before the bar boundary, newer real measurements return to the
        // currently playing Steady/Open states. Those newer measurements must
        // cancel the earlier pending Light/Soft decisions.
        controller.applySensingSnapshot(
            sensingSnapshot(
                pulse: TimedSignalSample(
                    value: 82,
                    timestamp: 101,
                    confidence: 90,
                    stable: true
                ),
                breath: TimedSignalSample(
                    value: 15,
                    timestamp: 101,
                    confidence: 90,
                    stable: true
                )
            ),
            now: 101
        )

        playback.position = position(bar: 1, beat: 0)
        try? await Task.sleep(for: .milliseconds(35))

        XCTAssertEqual(controller.activePulseDensity, .steady)
        XCTAssertEqual(controller.activeKeysArrangement, .open)
        XCTAssertEqual(playback.percussionDensityChanges, [.steady])
        XCTAssertEqual(playback.keysArrangementChanges, [.open])
    }

    func testBlockedOrStaleCaptureCancelsPendingBarBoundaryMoves() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(
            playback: playback,
            projectionInterval: .milliseconds(10)
        )

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)

        let pulse = TimedSignalSample(
            value: 55.0,
            timestamp: 100,
            confidence: 90,
            stable: true
        )
        let breath = TimedSignalSample(
            value: 6.0,
            timestamp: 100,
            confidence: 90,
            stable: true
        )
        controller.applySensingSnapshot(
            sensingSnapshot(pulse: pulse, breath: breath),
            now: 100
        )

        // A blocked capture state invalidates both pending decisions.
        controller.applySensingSnapshot(
            sensingSnapshot(
                pulse: pulse,
                breath: breath,
                validation: .tooDark
            ),
            now: 101
        )

        playback.position = position(bar: 1, beat: 0)
        try? await Task.sleep(for: .milliseconds(35))

        XCTAssertEqual(controller.activePulseDensity, .steady)
        XCTAssertEqual(controller.activeKeysArrangement, .open)

        // Queue again on the next bar, then let the same samples age out.
        playback.position = position(bar: 1, beat: 1)
        controller.applySensingSnapshot(
            sensingSnapshot(
                pulse: TimedSignalSample(
                    value: 55,
                    timestamp: 102,
                    confidence: 90,
                    stable: true
                ),
                breath: TimedSignalSample(
                    value: 6,
                    timestamp: 102,
                    confidence: 90,
                    stable: true
                )
            ),
            now: 102
        )
        controller.applySensingSnapshot(
            sensingSnapshot(
                pulse: TimedSignalSample(
                    value: 55,
                    timestamp: 102,
                    confidence: 90,
                    stable: true
                ),
                breath: TimedSignalSample(
                    value: 6,
                    timestamp: 102,
                    confidence: 90,
                    stable: true
                )
            ),
            now: 106
        )

        playback.position = position(bar: 2, beat: 0)
        try? await Task.sleep(for: .milliseconds(35))

        XCTAssertEqual(controller.activePulseDensity, .steady)
        XCTAssertEqual(controller.activeKeysArrangement, .open)
        XCTAssertEqual(playback.percussionDensityChanges, [.steady])
        XCTAssertEqual(playback.keysArrangementChanges, [.open])
    }

    func testUnstableOrStaleSignalsNeverChangeTheMix() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback)

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        controller.applySensingSnapshot(
            sensingSnapshot(
                pulse: TimedSignalSample(
                    value: 118,
                    timestamp: 100,
                    confidence: 95,
                    stable: false
                ),
                breath: TimedSignalSample(
                    value: 22,
                    timestamp: 90,
                    confidence: 95,
                    stable: true
                )
            ),
            now: 100
        )

        XCTAssertEqual(playback.trackGains[.percussion], 1)
        XCTAssertEqual(playback.trackGains[.keys], 1)
        XCTAssertEqual(controller.activePulseDensity, .steady)
        XCTAssertEqual(playback.percussionDensityChanges, [.steady])
        XCTAssertEqual(controller.activeKeysArrangement, .open)
        XCTAssertEqual(playback.keysArrangementChanges, [.open])
        XCTAssertNil(controller.lastSignalEffectMessage)
    }

    func testMutedTrackKeepsUserControlWhileBreathArrangementIsRetained() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(
            playback: playback,
            projectionInterval: .milliseconds(10)
        )

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        controller.toggleMute(.keys)
        controller.applySensingSnapshot(
            sensingSnapshot(
                breath: TimedSignalSample(
                    value: 6,
                    timestamp: 100,
                    confidence: 90,
                    stable: true
                )
            ),
            now: 100
        )

        playback.position = position(bar: 1, beat: 0)
        try? await Task.sleep(for: .milliseconds(35))

        XCTAssertEqual(controller.activeKeysArrangement, .soft)
        XCTAssertEqual(playback.keysArrangementChanges, [.open, .soft])
        XCTAssertEqual(playback.trackGains[.keys], 0)
        XCTAssertNil(controller.lastSignalEffectMessage)

        controller.toggleMute(.keys)

        XCTAssertEqual(playback.trackGains[.keys], 1)
        XCTAssertEqual(controller.keysEnergyLabel, "Soft")
    }

    func testInvalidCameraValidationNeverChangesTheMix() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback)

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        controller.applySensingSnapshot(
            sensingSnapshot(
                pulse: TimedSignalSample(
                    value: 55,
                    timestamp: 100,
                    confidence: 90,
                    stable: true
                ),
                breath: TimedSignalSample(
                    value: 6,
                    timestamp: 100,
                    confidence: 90,
                    stable: true
                ),
                validation: .tooDark
            ),
            now: 100
        )

        XCTAssertEqual(playback.trackGains[.percussion], 1)
        XCTAssertEqual(playback.trackGains[.keys], 1)
        XCTAssertEqual(controller.activeKeysArrangement, .open)
        XCTAssertEqual(playback.keysArrangementChanges, [.open])
        XCTAssertNil(controller.lastSignalEffectMessage)
    }

    func testTrackMuteChangesRealPlaybackGainAndCanBeRestored() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback)

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)

        XCTAssertFalse(controller.isTrackMuted(.bass))
        controller.toggleMute(.bass)
        XCTAssertTrue(controller.isTrackMuted(.bass))
        XCTAssertEqual(playback.trackGains[.bass], 0)

        controller.toggleMute(.bass)
        XCTAssertFalse(controller.isTrackMuted(.bass))
        XCTAssertEqual(playback.trackGains[.bass], 1)
    }

    func testTrackMuteIsIgnoredWhenGrooveIsNotActive() {
        let playback = FakeFullPlayback()
        let controller = LiveJamAudioController(playback: playback)

        controller.toggleMute(.keys)

        XCTAssertFalse(controller.isTrackMuted(.keys))
        XCTAssertNil(playback.trackGains[.keys])
    }

    func testTrackSoloUsesRealPlaybackGainsAndRestoresMuteMix() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback)

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        controller.toggleMute(.bass)
        controller.toggleSolo(.keys)

        XCTAssertTrue(controller.isTrackSoloed(.keys))
        XCTAssertEqual(controller.soloedTrack, .keys)
        XCTAssertEqual(playback.trackGains[.percussion], 0)
        XCTAssertEqual(playback.trackGains[.bass], 0)
        XCTAssertEqual(playback.trackGains[.keys], 1)

        controller.toggleSolo(.keys)

        XCTAssertNil(controller.soloedTrack)
        XCTAssertFalse(controller.isTrackSoloed(.keys))
        XCTAssertEqual(playback.trackGains[.percussion], 1)
        XCTAssertEqual(playback.trackGains[.bass], 0)
        XCTAssertEqual(playback.trackGains[.keys], 1)
        XCTAssertTrue(controller.isTrackMuted(.bass))
    }

    func testMutedSoloedTrackStaysSilentUntilUnmuted() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback)

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        controller.toggleSolo(.keys)
        controller.toggleMute(.keys)

        XCTAssertEqual(controller.soloedTrack, .keys)
        XCTAssertTrue(controller.isTrackMuted(.keys))
        XCTAssertEqual(playback.trackGains[.percussion], 0)
        XCTAssertEqual(playback.trackGains[.bass], 0)
        XCTAssertEqual(playback.trackGains[.keys], 0)

        controller.toggleMute(.keys)

        XCTAssertFalse(controller.isTrackMuted(.keys))
        XCTAssertEqual(playback.trackGains[.keys], 1)
    }

    func testSoloTransfersBetweenTracksWithoutChangingMuteState() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback)

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        controller.toggleMute(.percussion)
        controller.toggleSolo(.bass)
        controller.toggleSolo(.keys)

        XCTAssertEqual(controller.soloedTrack, .keys)
        XCTAssertTrue(controller.isTrackMuted(.percussion))
        XCTAssertEqual(playback.trackGains[.percussion], 0)
        XCTAssertEqual(playback.trackGains[.bass], 0)
        XCTAssertEqual(playback.trackGains[.keys], 1)
    }

    func testStopClearsSoloAndMuteStateBeforeNextJam() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback)

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        controller.toggleMute(.bass)
        controller.toggleSolo(.keys)
        controller.stop()

        XCTAssertNil(controller.soloedTrack)
        XCTAssertTrue(controller.mutedTracks.isEmpty)

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)

        XCTAssertNil(controller.soloedTrack)
        XCTAssertTrue(controller.mutedTracks.isEmpty)
        XCTAssertEqual(playback.trackGains[.percussion], 1)
        XCTAssertEqual(playback.trackGains[.bass], 1)
        XCTAssertEqual(playback.trackGains[.keys], 1)
    }

    func testTrackSoloIsIgnoredWhenGrooveIsNotActive() {
        let playback = FakeFullPlayback()
        let controller = LiveJamAudioController(playback: playback)

        controller.toggleSolo(.keys)

        XCTAssertNil(controller.soloedTrack)
        XCTAssertNil(playback.trackGains[.keys])
    }

    func testPauseAndResumeKeepTheCurrentSessionAndUsePlaybackOwner() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 3, beat: 1)
        let controller = LiveJamAudioController(playback: playback)

        let sessionID = UUID()
        await controller.start(sessionID: sessionID, selectedKit: .afroGroove)
        controller.pause()

        XCTAssertEqual(controller.state, .paused)
        XCTAssertEqual(controller.barNumber, 4)
        XCTAssertEqual(playback.pauseCount, 1)

        await controller.resume()

        XCTAssertEqual(controller.state, .playing)
        XCTAssertEqual(controller.activeSessionID, sessionID)
        XCTAssertEqual(playback.resumeCount, 1)
    }

    func testStopInvalidatesLatePreparationAndPreventsPlayback() async {
        let playback = FakeFullPlayback()
        playback.prepareDelayNanoseconds = 50_000_000
        let controller = LiveJamAudioController(playback: playback)
        let sessionID = UUID()

        let task = Task {
            await controller.start(sessionID: sessionID, selectedKit: .afroGroove)
        }
        try? await Task.sleep(for: .milliseconds(5))
        controller.stop()
        await task.value

        XCTAssertEqual(controller.state, .idle)
        XCTAssertNil(controller.activeSessionID)
        XCTAssertEqual(playback.playCount, 0)
    }

    func testBackgroundDuringPreparationInvalidatesLateStart() async {
        let playback = FakeFullPlayback()
        playback.prepareDelayNanoseconds = 50_000_000
        let controller = LiveJamAudioController(playback: playback)

        let task = Task {
            await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        }
        try? await Task.sleep(for: .milliseconds(5))
        controller.suspendForBackground()
        await task.value

        XCTAssertEqual(controller.state, .interrupted)
        XCTAssertEqual(playback.playCount, 0)
        XCTAssertTrue(controller.lastFailureMessage?.contains("foreground") == true)
    }

    func testBackgroundDuringPlaybackPausesWithoutAutoResuming() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 2, beat: 0)
        let controller = LiveJamAudioController(playback: playback)

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        controller.suspendForBackground()

        XCTAssertEqual(controller.state, .paused)
        XCTAssertEqual(playback.pauseCount, 1)
        XCTAssertEqual(playback.resumeCount, 0)
    }


    func testBackgroundClearsPendingBiometricMovesAndChestFilterInfluence() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(
            playback: playback,
            projectionInterval: .milliseconds(10),
            startsProjectionAutomatically: false
        )

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)

        let chestSamples = (0...300).map { index -> TimedSignalSample<Double> in
            let timestamp = 90 + Double(index) / 30
            let value = sin(2 * Double.pi * (timestamp - 90) / 5 + .pi / 2)
            return TimedSignalSample(
                value: value,
                timestamp: timestamp,
                stable: true
            )
        }
        controller.applySensingSnapshot(
            sensingSnapshot(
                pulse: TimedSignalSample(
                    value: 55,
                    timestamp: 100,
                    confidence: 90,
                    stable: true
                ),
                breath: TimedSignalSample(
                    value: 6,
                    timestamp: 100,
                    confidence: 90,
                    stable: true
                )
            ),
            chestTraceSamples: chestSamples,
            now: 100
        )
        controller.advanceKeysFilterSmoothing(
            at: Date().timeIntervalSince1970 + 0.1
        )
        XCTAssertGreaterThan(controller.activeKeysFilterOpenness, 0.5)
        XCTAssertNotNil(controller.lastProcessedChestTraceTimestamp)

        controller.suspendForBackground()

        XCTAssertEqual(controller.state, .paused)
        XCTAssertEqual(controller.chestTraceStatus, .warmingUp)
        XCTAssertEqual(controller.activeKeysFilterOpenness, 0.5, accuracy: 0.001)
        XCTAssertNil(controller.lastProcessedChestTraceTimestamp)
        XCTAssertNil(controller.lastSignalEffectMessage)
        XCTAssertNil(controller.signalAffectedTrack)
        XCTAssertNil(controller.lastChangeSource)
        XCTAssertEqual(controller.reactionSequence, 0)
        XCTAssertEqual(
            playback.keysFilterOpennessChanges.last ?? -1,
            0.5,
            accuracy: 0.001
        )

        // Crossing a bar after return must not apply decisions queued by the
        // pre-background biometric snapshot.
        playback.position = position(bar: 1, beat: 0)
        await controller.resume()
        try? await Task.sleep(for: .milliseconds(35))

        XCTAssertEqual(controller.activePulseDensity, .steady)
        XCTAssertEqual(controller.activeKeysArrangement, .open)
        XCTAssertEqual(playback.percussionDensityChanges, [.steady])
        XCTAssertEqual(playback.keysArrangementChanges, [.open])
    }

    func testInjectedSharedPlaybackOwnerIsNotShutdownByController() async {
        let playback = FakeFullPlayback()
        let controller = LiveJamAudioController(playback: playback)

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        controller.shutdown()

        XCTAssertEqual(controller.state, .idle)
        XCTAssertEqual(playback.shutdownCount, 0)

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        XCTAssertEqual(playback.playCount, 2)
        XCTAssertEqual(playback.shutdownCount, 0)
    }

    func testInterruptionAfterScenePauseUpgradesPausedStateToInterrupted() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 2, beat: 1)
        let controller = LiveJamAudioController(playback: playback)

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        controller.suspendForBackground()
        XCTAssertEqual(controller.state, .paused)

        playback.interrupt()

        XCTAssertEqual(controller.state, .interrupted)
        XCTAssertTrue(controller.lastFailureMessage?.contains("audio interruption") == true)
        XCTAssertEqual(playback.resumeCount, 0)
    }

    func testResumeFailureNeverClaimsPlaybackRestarted() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 1, beat: 0)
        let controller = LiveJamAudioController(playback: playback)

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        controller.pause()
        playback.shouldFailResume = true

        await controller.resume()

        XCTAssertEqual(controller.state, .failed)
        XCTAssertEqual(playback.resumeCount, 0)
        XCTAssertTrue(controller.lastFailureMessage?.contains("resume") == true)
    }

    func testAudioInterruptionStopsAndRequiresExplicitRestart() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 1, beat: 0)
        let controller = LiveJamAudioController(playback: playback)

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        playback.interrupt()

        XCTAssertEqual(controller.state, .interrupted)
        XCTAssertNil(controller.transportPosition)
        XCTAssertTrue(controller.lastFailureMessage?.contains("audio interruption") == true)
        XCTAssertGreaterThanOrEqual(playback.stopCount, 2)
    }

    func testPlaybackFailureIsTruthfulAndRetryable() async {
        let playback = FakeFullPlayback()
        playback.shouldFailPlay = true
        let controller = LiveJamAudioController(playback: playback)

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)

        XCTAssertEqual(controller.state, .failed)
        XCTAssertNotNil(controller.lastFailureMessage)
        XCTAssertEqual(playback.playCount, 0)
    }

    func testProjectionReadsAudioClockInsteadOfInventingWallClockPosition() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 5, beat: 2, step: 10)
        let controller = LiveJamAudioController(
            playback: playback,
            projectionInterval: .milliseconds(10)
        )

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)

        XCTAssertEqual(controller.barNumber, 6)
        XCTAssertEqual(controller.beatNumber, 3)
        XCTAssertEqual(controller.stepNumber, 11)

        playback.position = position(bar: 6, beat: 0, step: 1)
        try? await Task.sleep(for: .milliseconds(30))

        XCTAssertEqual(controller.barNumber, 7)
        XCTAssertEqual(controller.beatNumber, 1)
        XCTAssertEqual(controller.stepNumber, 2)
    }


    func testMissingValidationDoesNotApplySensorInfluence() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback)

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        controller.applySensingSnapshot(
            SensingSignalSnapshot(
                pulseRate: TimedSignalSample(
                    value: 55,
                    timestamp: 100,
                    confidence: 90,
                    stable: true
                ),
                breathingRate: TimedSignalSample(
                    value: 6,
                    timestamp: 100,
                    confidence: 90,
                    stable: true
                ),
                chestTrace: nil,
                abdomenTrace: nil,
                expression: nil,
                validation: nil
            ),
            now: 100
        )

        playback.position = position(bar: 1, beat: 0)
        try? await Task.sleep(for: .milliseconds(35))

        XCTAssertEqual(controller.activePulseDensity, .steady)
        XCTAssertEqual(controller.activeKeysArrangement, .open)
        XCTAssertEqual(playback.percussionDensityChanges, [.steady])
        XCTAssertEqual(playback.keysArrangementChanges, [.open])
    }

    func testChestVisibilityWarningBlocksBreathingButKeepsValidPulseControl() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(
            playback: playback,
            projectionInterval: .milliseconds(10)
        )

        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        let chestSamples = (0...300).map { index -> TimedSignalSample<Double> in
            let timestamp = 90 + Double(index) / 30
            return TimedSignalSample(
                value: sin(2 * Double.pi * (timestamp - 90) / 5),
                timestamp: timestamp,
                stable: true
            )
        }
        controller.applySensingSnapshot(
            sensingSnapshot(
                pulse: TimedSignalSample(
                    value: 55,
                    timestamp: 100,
                    confidence: 90,
                    stable: true
                ),
                breath: TimedSignalSample(
                    value: 6,
                    timestamp: 100,
                    confidence: 90,
                    stable: true
                ),
                validation: .chestNotVisible
            ),
            chestTraceSamples: chestSamples,
            now: 100
        )

        playback.position = position(bar: 1, beat: 0)
        try? await Task.sleep(for: .milliseconds(35))

        XCTAssertEqual(controller.activePulseDensity, .sparse)
        XCTAssertEqual(controller.activeKeysArrangement, .open)
        XCTAssertEqual(playback.percussionDensityChanges, [.steady, .sparse])
        XCTAssertEqual(playback.keysArrangementChanges, [.open])
        XCTAssertEqual(controller.activeKeysFilterOpenness, 0.5)
        XCTAssertTrue(playback.keysFilterOpennessChanges.allSatisfy { abs($0 - 0.5) < 0.001 })
    }


    func testStableChestTraceModulatesKeysFilterAfterTwoBreathWarmup() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(
            playback: playback,
            startsProjectionAutomatically: false
        )
        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)

        let initialRate = TimedSignalSample(
            value: 12.0,
            timestamp: 100,
            confidence: 90,
            stable: true
        )
        let warmingSamples = (0...15).map { index -> TimedSignalSample<Double> in
            let timestamp = 99.5 + Double(index) / 30
            let value = sin(2 * Double.pi * (timestamp - 99.5) / 5 + .pi / 2)
            return TimedSignalSample(value: value, timestamp: timestamp, stable: true)
        }

        controller.applySensingSnapshot(
            sensingSnapshot(breath: initialRate),
            chestTraceSamples: warmingSamples,
            now: 100
        )
        XCTAssertEqual(controller.chestTraceStatus, .warmingUp)
        XCTAssertEqual(controller.activeKeysFilterOpenness, 0.5, accuracy: 0.001)

        let readyRate = TimedSignalSample(
            value: 12.0,
            timestamp: 110.1,
            confidence: 90,
            stable: true
        )
        let samples = (1...300).map { index -> TimedSignalSample<Double> in
            let timestamp = 100 + Double(index) / 30
            let value = sin(2 * Double.pi * (timestamp - 100) / 5 + .pi / 2)
            return TimedSignalSample(value: value, timestamp: timestamp, stable: true)
        }
        controller.applySensingSnapshot(
            sensingSnapshot(breath: readyRate),
            chestTraceSamples: samples,
            now: 110.1
        )
        controller.advanceKeysFilterSmoothing(at: Date().timeIntervalSince1970 + 0.1)

        XCTAssertGreaterThan(controller.activeKeysFilterOpenness, 0.5)
        XCTAssertEqual(controller.chestTraceStatus, .ready)
        XCTAssertEqual(playback.keysFilterOpennessChanges.last, controller.activeKeysFilterOpenness)
        XCTAssertEqual(controller.lastSignalEffectMessage, "Chest movement shaped the Keys tone.")
        XCTAssertEqual(controller.signalAffectedTrack, .keys)
        XCTAssertEqual(controller.lastChangeSource, .chest)
        XCTAssertGreaterThan(controller.reactionSequence, 0)
    }

    func testChestVisibilityLossReturnsKeysToNeutralAndRequiresFreshTraceAfterRecovery() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(
            playback: playback,
            startsProjectionAutomatically: false
        )
        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)

        let initialRate = TimedSignalSample(
            value: 12.0,
            timestamp: 100,
            confidence: 90,
            stable: true
        )
        let initialSamples = (0...300).map { index -> TimedSignalSample<Double> in
            let timestamp = 90 + Double(index) / 30
            let value = sin(2 * Double.pi * (timestamp - 90) / 5 + .pi / 2)
            return TimedSignalSample(value: value, timestamp: timestamp, stable: true)
        }
        controller.applySensingSnapshot(
            sensingSnapshot(breath: initialRate),
            chestTraceSamples: initialSamples,
            now: 100
        )
        controller.advanceKeysFilterSmoothing(at: 100.1)
        XCTAssertEqual(controller.chestTraceStatus, .ready)
        XCTAssertGreaterThan(controller.activeKeysFilterOpenness, 0.5)
        XCTAssertEqual(controller.lastChangeSource, .chest)
        XCTAssertEqual(controller.reactionSequence, 1)

        // Losing upper-chest visibility blocks only respiratory influence. A
        // valid pulse remains available, while the Keys timbre ramps to neutral.
        controller.applySensingSnapshot(
            sensingSnapshot(
                pulse: TimedSignalSample(
                    value: 55,
                    timestamp: 101,
                    confidence: 90,
                    stable: true
                ),
                breath: TimedSignalSample(
                    value: 12,
                    timestamp: 101,
                    confidence: 90,
                    stable: true
                ),
                validation: .chestNotVisible
            ),
            now: 101
        )
        XCTAssertEqual(controller.chestTraceStatus, .blocked)
        XCTAssertEqual(controller.pendingDrumPatternLabel, "Light")
        XCTAssertNil(controller.lastChangeSource)
        XCTAssertEqual(controller.reactionSequence, 1)
        XCTAssertEqual(
            controller.lastSignalEffectMessage,
            "Chest signal paused; the Keys tone returned to neutral."
        )

        for step in 1...10 {
            controller.advanceKeysFilterSmoothing(at: 101 + Double(step) / 10)
        }
        XCTAssertEqual(controller.activeKeysFilterOpenness, 0.5, accuracy: 0.005)

        // Replaying the old pre-loss batch cannot make the trace ready again.
        controller.applySensingSnapshot(
            sensingSnapshot(
                breath: TimedSignalSample(
                    value: 12,
                    timestamp: 102.1,
                    confidence: 90,
                    stable: true
                )
            ),
            chestTraceSamples: initialSamples,
            now: 102.1
        )
        XCTAssertEqual(controller.chestTraceStatus, .warmingUp)
        XCTAssertEqual(controller.activeKeysFilterOpenness, 0.5, accuracy: 0.005)
        XCTAssertEqual(controller.lastProcessedChestTraceTimestamp ?? -.infinity, 100, accuracy: 0.001)

        // A new continuous trace window is required after camera recovery.
        let recoveredSamples = (1...300).map { index -> TimedSignalSample<Double> in
            let timestamp = 102.1 + Double(index) / 30
            let value = sin(2 * Double.pi * (timestamp - 102.1) / 5 + .pi / 2)
            return TimedSignalSample(value: value, timestamp: timestamp, stable: true)
        }
        controller.applySensingSnapshot(
            sensingSnapshot(
                breath: TimedSignalSample(
                    value: 12,
                    timestamp: 112.1,
                    confidence: 90,
                    stable: true
                )
            ),
            chestTraceSamples: recoveredSamples,
            now: 112.1
        )
        controller.advanceKeysFilterSmoothing(at: 112.2)

        XCTAssertEqual(controller.chestTraceStatus, .ready)
        XCTAssertGreaterThan(controller.activeKeysFilterOpenness, 0.5)
        XCTAssertEqual(controller.lastChangeSource, .chest)
        XCTAssertEqual(controller.reactionSequence, 2)
        XCTAssertEqual(
            controller.lastSignalEffectMessage,
            "Chest movement shaped the Keys tone."
        )
    }

    func testChestTraceRequiresExplicitValidationAndFreshBreathingRate() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback)
        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)

        let rate = TimedSignalSample(value: 12.0, timestamp: 100, confidence: 90, stable: true)
        let samples = (0...300).map { index -> TimedSignalSample<Double> in
            let timestamp = 90 + Double(index) / 30
            return TimedSignalSample(
                value: sin(2 * Double.pi * (timestamp - 90) / 5),
                timestamp: timestamp,
                stable: true
            )
        }
        let missingValidation = SensingSignalSnapshot(
            pulseRate: nil,
            breathingRate: rate,
            chestTrace: nil,
            abdomenTrace: nil,
            expression: nil,
            validation: nil
        )

        controller.applySensingSnapshot(
            missingValidation,
            chestTraceSamples: samples,
            now: 100
        )
        XCTAssertEqual(controller.activeKeysFilterOpenness, 0.5)
        XCTAssertEqual(controller.chestTraceStatus, .blocked)

        controller.applySensingSnapshot(
            sensingSnapshot(breath: nil),
            chestTraceSamples: [],
            now: 100
        )
        XCTAssertEqual(controller.activeKeysFilterOpenness, 0.5)
    }

    func testStaleChestTraceReturnsKeysFilterToNeutral() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(
            playback: playback,
            startsProjectionAutomatically: false
        )
        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)

        let initialRate = TimedSignalSample(value: 12.0, timestamp: 100, confidence: 90, stable: true)
        let samples = (0...300).map { index -> TimedSignalSample<Double> in
            let timestamp = 90 + Double(index) / 30
            return TimedSignalSample(
                value: sin(2 * Double.pi * (timestamp - 90) / 5 + .pi / 2),
                timestamp: timestamp,
                stable: true
            )
        }
        controller.applySensingSnapshot(
            sensingSnapshot(breath: initialRate),
            chestTraceSamples: samples,
            now: 100
        )
        let smoothingStart = Date().timeIntervalSince1970
        controller.advanceKeysFilterSmoothing(at: smoothingStart + 0.1)
        let opennessBeforeStale = controller.activeKeysFilterOpenness
        XCTAssertGreaterThan(opennessBeforeStale, 0.5)

        let freshRate = TimedSignalSample(value: 12.0, timestamp: 103, confidence: 90, stable: true)
        controller.applySensingSnapshot(
            sensingSnapshot(breath: freshRate),
            now: 103
        )

        for step in 2...12 {
            controller.advanceKeysFilterSmoothing(
                at: smoothingStart + (Double(step) * 0.1)
            )
        }

        XCTAssertLessThan(controller.activeKeysFilterOpenness, opennessBeforeStale)
        XCTAssertEqual(controller.activeKeysFilterOpenness, 0.5, accuracy: 0.005)
        XCTAssertEqual(controller.chestTraceStatus, .stale)
        XCTAssertNil(controller.lastChangeSource)
        XCTAssertEqual(controller.reactionSequence, 1)
        XCTAssertEqual(
            controller.lastSignalEffectMessage,
            "Chest signal paused; the Keys tone returned to neutral."
        )
        XCTAssertEqual(
            playback.keysFilterOpennessChanges.last ?? -1,
            controller.activeKeysFilterOpenness,
            accuracy: 0.005
        )
    }

    func testTouchBassPhraseUsesPreparedAudioAndPreservesOtherTracks() async throws {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback, startsProjectionAutomatically: false)
        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        let original = try XCTUnwrap(controller.activeComposition)
        XCTAssertEqual(controller.activeBassArrangement, .groove)
        XCTAssertEqual(Set(playback.preparedBassVariants.keys), Set(BassArrangement.allCases))
        controller.selectBassArrangement(.hold)
        let hold = try XCTUnwrap(controller.activeComposition)
        XCTAssertEqual(controller.activeBassArrangement, .hold)
        XCTAssertEqual(playback.bassArrangementChanges, [.groove, .hold])
        XCTAssertEqual(hold.events.filter { $0.track != .bass }, original.events.filter { $0.track != .bass })
        XCTAssertEqual(hold.events.filter { $0.track == .bass },
                       playback.preparedBassVariants[.hold]?.events.filter { $0.track == .bass })
        controller.selectBassArrangement(.run)
        XCTAssertEqual(controller.activeBassArrangement, .run)
        XCTAssertEqual(controller.lastChangeSource, .touch)
        XCTAssertEqual(controller.bassPhraseLabel, "Run")
        XCTAssertNotEqual(controller.activeComposition?.events.filter { $0.track == .bass },
                          hold.events.filter { $0.track == .bass })
    }

    func testFreshAbdominalTraceQueuesRealBassPhraseAtNextBar() async throws {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback, projectionInterval: .milliseconds(10))
        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        let first = try XCTUnwrap(controller.activeComposition)
        let rate = TimedSignalSample(value: 12.0, timestamp: 100, confidence: 90, stable: true)
        let samples = (0...300).map { index -> TimedSignalSample<Double> in
            let time = 90 + Double(index) / 30
            return .init(value: cos(2 * Double.pi * (time - 90) / 5), timestamp: time, stable: true)
        }
        controller.applySensingSnapshot(sensingSnapshot(breath: rate), abdomenTraceSamples: samples, now: 100)
        let next = (1...30).map { index -> TimedSignalSample<Double> in
            .init(value: 1.0, timestamp: 100 + Double(index) / 30, stable: true)
        }
        let newRate = TimedSignalSample(value: 12.0, timestamp: 101, confidence: 90, stable: true)
        controller.applySensingSnapshot(sensingSnapshot(breath: newRate), abdomenTraceSamples: next, now: 101)
        XCTAssertEqual(controller.pendingBassArrangement, .run)
        XCTAssertEqual(controller.activeBassArrangement, .groove)
        playback.position = position(bar: 1, beat: 0)
        try await Task.sleep(for: .milliseconds(50))
        XCTAssertEqual(controller.activeBassArrangement, .run)
        XCTAssertEqual(playback.bassArrangementChanges, [.groove, .run])
        let heard = try XCTUnwrap(controller.activeComposition)
        XCTAssertEqual(heard.events.filter { $0.track == .bass && $0.bar == 0 },
                       first.events.filter { $0.track == .bass && $0.bar == 0 })
        XCTAssertNotEqual(heard.events.filter { $0.track == .bass && $0.bar == 1 },
                          first.events.filter { $0.track == .bass && $0.bar == 1 })
        controller.stop()
    }

    func testStableAbdominalTraceShapesBassWithoutOverridingMuteSolo() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(
            playback: playback,
            startsProjectionAutomatically: false
        )
        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)

        let rate = TimedSignalSample(
            value: 12.0,
            timestamp: 100,
            confidence: 90,
            stable: true
        )
        let samples = (0...300).map { index -> TimedSignalSample<Double> in
            let timestamp = 90 + Double(index) / 30
            let value = sin(2 * Double.pi * (timestamp - 90) / 5 + .pi / 2)
            return TimedSignalSample(value: value, timestamp: timestamp, stable: true)
        }

        controller.applySensingSnapshot(
            sensingSnapshot(breath: rate),
            abdomenTraceSamples: samples,
            now: 100
        )

        XCTAssertEqual(controller.abdomenTraceStatus, .ready)
        XCTAssertLessThan(controller.activeBassExpressionGain, 1)
        XCTAssertGreaterThanOrEqual(controller.activeBassExpressionGain, 0.52)
        XCTAssertEqual(
            playback.trackGains[.bass] ?? -1,
            controller.activeBassExpressionGain,
            accuracy: 0.001
        )
        XCTAssertEqual(controller.lastChangeSource, .abdomen)
        XCTAssertEqual(controller.signalAffectedTrack, .bass)

        controller.toggleMute(.bass)
        XCTAssertEqual(playback.trackGains[.bass], 0)
        controller.toggleMute(.bass)
        XCTAssertEqual(
            playback.trackGains[.bass] ?? -1,
            controller.activeBassExpressionGain,
            accuracy: 0.001
        )
    }

    func testStableExpressionLiftRunsForOneBarThenRestoresSignalState() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(
            playback: playback,
            projectionInterval: .milliseconds(10)
        )
        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)

        let observation = ExpressionObservation(
            timestamp: 100,
            stable: true,
            scores: [
                .init(kind: .happy, confidence: 92),
                .init(kind: .neutral, confidence: 8)
            ]
        )
        controller.applySensingSnapshot(
            sensingSnapshot(expression: observation),
            now: 100
        )

        playback.position = position(bar: 1, beat: 0)
        try? await Task.sleep(for: .milliseconds(35))

        XCTAssertEqual(controller.lastExpressionCommand, .lift)
        XCTAssertEqual(controller.activeKeysArrangement, .lifted)
        XCTAssertEqual(controller.lastChangeSource, .expression)
        XCTAssertEqual(controller.signalAffectedTrack, .keys)
        XCTAssertEqual(playback.trackGains[.percussion], 0.90)
        XCTAssertEqual(playback.trackGains[.bass], 0.92)

        playback.position = position(bar: 2, beat: 0)
        try? await Task.sleep(for: .milliseconds(35))

        XCTAssertEqual(controller.activeKeysArrangement, .open)
        XCTAssertEqual(playback.trackGains[.percussion], 1)
        XCTAssertEqual(playback.trackGains[.bass], 1)
        XCTAssertEqual(controller.lastChangeSource, .expression)
    }

    func testStaleQueuedExpressionIsNotPlayedAfterInvalidSnapshot() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback, projectionInterval: .milliseconds(10))
        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        let observation = ExpressionObservation(timestamp: 100, stable: true,
            scores: [.init(kind: .surprise, confidence: 93)])
        controller.applySensingSnapshot(sensingSnapshot(expression: observation), now: 100)
        controller.applySensingSnapshot(sensingSnapshot(expression: observation), now: 103)
        playback.position = position(bar: 1, beat: 0)
        try? await Task.sleep(for: .milliseconds(35))
        XCTAssertNil(controller.lastExpressionCommand)
        XCTAssertEqual(controller.activePulseDensity, .steady)
    }

    func testBackgroundRestoresBaselineAfterTemporaryExpressionOverride() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(playback: playback, projectionInterval: .milliseconds(10))
        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)
        controller.applySensingSnapshot(sensingSnapshot(expression: ExpressionObservation(timestamp: 100,
            stable: true, scores: [.init(kind: .surprise, confidence: 93)])), now: 100)
        playback.position = position(bar: 1, beat: 0)
        try? await Task.sleep(for: .milliseconds(35))
        XCTAssertEqual(controller.activePulseDensity, .driving)
        controller.suspendForBackground()
        XCTAssertEqual(controller.activePulseDensity, .steady)
        XCTAssertNil(controller.lastExpressionCommand)
        XCTAssertEqual(controller.state, .paused)
    }

    func testStableExpressionSparkBringsDrumsForwardForOneBar() async {
        let playback = FakeFullPlayback()
        playback.position = position(bar: 0, beat: 0)
        let controller = LiveJamAudioController(
            playback: playback,
            projectionInterval: .milliseconds(10)
        )
        await controller.start(sessionID: UUID(), selectedKit: .afroGroove)

        controller.applySensingSnapshot(
            sensingSnapshot(
                expression: ExpressionObservation(
                    timestamp: 100,
                    stable: true,
                    scores: [.init(kind: .surprise, confidence: 93)]
                )
            ),
            now: 100
        )

        playback.position = position(bar: 1, beat: 0)
        try? await Task.sleep(for: .milliseconds(35))

        XCTAssertEqual(controller.lastExpressionCommand, .spark)
        XCTAssertEqual(controller.activePulseDensity, .driving)
        XCTAssertEqual(controller.lastChangeSource, .expression)
        XCTAssertEqual(controller.signalAffectedTrack, .percussion)
        XCTAssertEqual(playback.trackGains[.keys], 0.86)
        XCTAssertEqual(playback.trackGains[.bass], 0.86)

        playback.position = position(bar: 2, beat: 0)
        try? await Task.sleep(for: .milliseconds(35))

        XCTAssertEqual(controller.activePulseDensity, .steady)
        XCTAssertEqual(playback.trackGains[.keys], 1)
        XCTAssertEqual(playback.trackGains[.bass], 1)
    }

    private func sensingSnapshot(
        pulse: TimedSignalSample<Double>? = nil,
        breath: TimedSignalSample<Double>? = nil,
        expression: ExpressionObservation? = nil,
        validation: SensingValidationCode = .ok
    ) -> SensingSignalSnapshot {
        SensingSignalSnapshot(
            pulseRate: pulse,
            breathingRate: breath,
            chestTrace: nil,
            abdomenTrace: nil,
            expression: expression,
            validation: SensingValidationSnapshot(
                code: validation,
                hint: ""
            )
        )
    }

    private func position(
        bar: Int,
        beat: Int,
        step: Int = 0
    ) -> LoopTransportPosition {
        LoopTransportPosition(
            loopIteration: 0,
            barIndex: bar,
            beatIndex: beat,
            stepIndex: step,
            sampleTimeWithinLoop: 0,
            loopProgress: 0,
            barProgress: 0,
            beatProgress: 0,
            stepProgress: 0,
            framesUntilNextBar: 1
        )
    }
}

@MainActor
private final class FakeFullPlayback: LoopFullAudioPlayback {
    enum Failure: Error {
        case prepare
        case play
        case resume
    }

    var onPlaybackInterrupted: (@MainActor () -> Void)?
    var supportsAdaptiveLiveJam = false
    var adaptiveBars: [Int64: Composition] = [:]

    func prepareAdaptiveLiveJam(_ composition: Composition) async throws {
        try await prepare(composition)
        adaptiveBars[0] = composition.rebasedBar(at: 0)
    }

    func enqueueAdaptiveBar(_ bar: Composition, absoluteBar: Int64) async -> Bool {
        guard adaptiveBars[absoluteBar] == nil else { return false }
        adaptiveBars[absoluteBar] = bar
        return true
    }

    func scheduledAdaptiveBar(at absoluteBar: Int64) -> Composition? {
        adaptiveBars[absoluteBar]
    }

    var preparedCompositions: [Composition] = []
    var preparedPercussionVariants: [GrooveDensity: Composition] = [:]
    var preparedKeysVariants: [KeysArrangement: Composition] = [:]
    var preparedBassVariants: [BassArrangement: Composition] = [:]
    var bassArrangementChanges: [BassArrangement] = []
    var percussionDensityChanges: [GrooveDensity] = []
    var keysArrangementChanges: [KeysArrangement] = []
    var keysFilterOpennessChanges: [Double] = []
    var position: LoopTransportPosition?
    var prepareDelayNanoseconds: UInt64 = 0
    var shouldFailPrepare = false
    var shouldFailPlay = false
    var shouldFailResume = false
    var playCount = 0
    var pauseCount = 0
    var resumeCount = 0
    var stopCount = 0
    var shutdownCount = 0
    var trackGains: [InstrumentTrack: Float] = [:]

    func prepare(_ composition: Composition) async throws {
        preparedCompositions.append(composition)
        if prepareDelayNanoseconds > 0 {
            try await Task.sleep(nanoseconds: prepareDelayNanoseconds)
        }
        if shouldFailPrepare {
            throw Failure.prepare
        }
    }

    func prepareLiveJam(
        _ composition: Composition,
        percussionVariants: [GrooveDensity: Composition],
        keysVariants: [KeysArrangement: Composition],
        bassVariants: [BassArrangement: Composition]
    ) async throws {
        preparedPercussionVariants = percussionVariants
        preparedKeysVariants = keysVariants
        preparedBassVariants = bassVariants
        try await prepare(composition)
    }

    func play() async throws {
        if shouldFailPlay {
            throw Failure.play
        }
        playCount += 1
    }

    func pause() {
        pauseCount += 1
    }

    func resume() async throws {
        if shouldFailResume {
            throw Failure.resume
        }
        resumeCount += 1
    }

    func stop() {
        stopCount += 1
    }

    func currentTransportPosition() -> LoopTransportPosition? {
        position
    }

    func setTrackGain(_ gain: Float, for track: InstrumentTrack) {
        trackGains[track] = gain
    }

    func setPercussionDensity(_ density: GrooveDensity) {
        percussionDensityChanges.append(density)
    }

    func setKeysArrangement(_ arrangement: KeysArrangement) {
        keysArrangementChanges.append(arrangement)
    }

    func setBassArrangement(_ arrangement: BassArrangement) {
        bassArrangementChanges.append(arrangement)
    }

    func setKeysFilterOpenness(_ openness: Double) {
        keysFilterOpennessChanges.append(openness)
    }

    func shutdown() {
        shutdownCount += 1
    }

    func interrupt() {
        onPlaybackInterrupted?()
    }
}
