import XCTest
import LoopLabCore
@testable import LoopLab

final class CompositionAudioRendererTests: XCTestCase {
    private let renderer = CompositionAudioRenderer()

    func testDifferentAcceptedProfilesRenderDistinctOneBarWaveforms() throws {
        let composer = AfroGrooveComposer()
        let low = BodyDrivenMusicalProfile(pulseEnergy: 0.20, breathingEnergy: 0.20,
            chestPosition: 0.25, chestMotion: 0.15, fingerprintSeed: 0x101,
            abdomenPosition: 0.20, abdomenMotion: 0.15)
        let high = BodyDrivenMusicalProfile(pulseEnergy: 0.85, breathingEnergy: 0.82,
            chestPosition: 0.82, chestMotion: 0.90, fingerprintSeed: 0xF17,
            abdomenPosition: 0.72, abdomenMotion: 0.85)
        func audio(_ profile: BodyDrivenMusicalProfile, dense: Bool) throws -> RenderedCompositionAudio {
            let full = composer.compose(.init(seed: profile.fingerprintSeed, bars: 8,
                influence: .init(grooveDensity: dense ? .driving : .sparse,
                                 breathingExpression: profile.breathingEnergy),
                bodyProfile: profile, bassArrangement: dense ? .run : .hold))
            return try renderer.render(full.rebasedBar(at: 2), sampleRate: 8_000)
        }
        let a = try audio(low, dense: false)
        let b = try audio(high, dense: true)
        XCTAssertEqual(a.frameCount, b.frameCount)
        for track in InstrumentTrack.allCases {
            let x = try XCTUnwrap(a.tracks.first { $0.track == track }).samples
            let y = try XCTUnwrap(b.tracks.first { $0.track == track }).samples
            let cross = zip(x, y).reduce(0.0) { $0 + Double($1.0) * Double($1.1) }
            let norm = sqrt(x.reduce(0.0) { $0 + Double($1) * Double($1) }
                          * y.reduce(0.0) { $0 + Double($1) * Double($1) })
            XCTAssertGreaterThan(norm, 0)
            XCTAssertLessThan(abs(cross) / max(norm, 1e-12), 0.95,
                              "\(track) must change actual PCM, not only its UI label")
        }
    }

    func testEachAcceptedSignalIndependentlyChangesAudiblePCM() throws {
        // Fixed kit, tempo, seed, bar and all unrelated sensor inputs.
        // These are controlled fixtures, not a physical-camera recording.
        func audio(pulse: Double = 0.5, breath: Double = 0.42,
                   chest: Double = 0.2, chestMotion: Double = 0.2,
                   abdomen: Double = 0.5, density: GrooveDensity = .steady,
                   bass: BassArrangement = .groove,
                   command: ExpressionCommand? = nil, variation: Int = 0) throws -> RenderedCompositionAudio {
            let profile = BodyDrivenMusicalProfile(pulseEnergy: pulse, breathingEnergy: breath,
                chestPosition: chest, chestMotion: chestMotion, fingerprintSeed: 77,
                abdomenPosition: abdomen, abdomenMotion: abdomen)
            let commands = command.map { [JamCommandEvent(command: $0, bar: 2, variation: variation)] } ?? []
            let full = AfroGrooveComposer().compose(.init(seed: 77, bars: 8,
                influence: .init(grooveDensity: density, breathingExpression: 0.5),
                commands: commands, bodyProfile: profile, bassArrangement: bass))
            return try renderer.render(full.rebasedBar(at: 2), sampleRate: 8_000)
        }
        func assertAudibleDifference(_ a: RenderedCompositionAudio, _ b: RenderedCompositionAudio,
                                     track: InstrumentTrack, name: String) throws {
            let x = try XCTUnwrap(a.tracks.first { $0.track == track }).samples
            let y = try XCTUnwrap(b.tracks.first { $0.track == track }).samples
            XCTAssertEqual(x.count, y.count)
            XCTAssertGreaterThan(rootMeanSquare(x), 0.001)
            XCTAssertGreaterThan(rootMeanSquare(y), 0.001)
            let difference = sqrt(zip(x, y).reduce(0.0) {
                let d = Double($1.0) - Double($1.1)
                return $0 + d * d
            } / Double(x.count))
            XCTAssertGreaterThan(difference / max(rootMeanSquare(x), rootMeanSquare(y)), 0.12, name)
        }
        let baseline = try audio()
        try assertAudibleDifference(baseline, audio(pulse: 0.85, density: .driving),
                                    track: .percussion, name: "Pulse")
        // Both breaths retain the same selected arrangement; the actual
        // notes and articulation must nevertheless respond to the rate.
        try assertAudibleDifference(baseline, audio(breath: 0.62), track: .keys, name: "Breath")
        try assertAudibleDifference(baseline, audio(chest: 0.8, chestMotion: 0.8),
                                    track: .keys, name: "Chest")
        try assertAudibleDifference(baseline, audio(abdomen: 0.8, bass: .run),
                                    track: .bass, name: "Abdomen")
        let smile = try audio(command: .lift)
        try assertAudibleDifference(baseline, smile, track: .keys, name: "Smile")
        try assertAudibleDifference(smile, audio(command: .lift, variation: 1),
                                    track: .keys, name: "New smile")
        try assertAudibleDifference(baseline, audio(command: .spark),
                                    track: .percussion, name: "Surprise")
    }

    func testSelectiveBassRenderMatchesTheMixAndPhrasesDifferInPCM() throws {
        let renderer = CompositionAudioRenderer()
        let composer = AfroGrooveComposer()
        var pcm: [[Float]] = []
        for arrangement in BassArrangement.allCases {
            let composition = composer.compose(.init(seed: 7, bars: 2,
                influence: .init(grooveDensity: .steady, breathingExpression: 0.5),
                bassArrangement: arrangement))
            let mix = try renderer.render(composition, sampleRate: 8_000)
            let selected = try renderer.render(composition, sampleRate: 8_000, tracks: [.bass])
            XCTAssertEqual(selected.tracks.count, 1)
            let samples = try XCTUnwrap(selected.tracks.first?.samples)
            XCTAssertEqual(samples, mix.tracks.first { $0.track == .bass }?.samples)
            pcm.append(samples)
        }
        XCTAssertNotEqual(pcm[0], pcm[1])
        XCTAssertNotEqual(pcm[1], pcm[2])
    }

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

    func testDistinctDrumVoicesRenderDistinctDeterministicSounds() throws {
        func render(_ voice: InstrumentVoice, note: Int) throws -> [Float] {
            let composition = Composition(
                seed: 7,
                bars: 1,
                tempoBPM: 96,
                meterNumerator: 4,
                meterDenominator: 4,
                events: [
                    MusicalEvent(
                        track: .percussion,
                        bar: 0,
                        step: 0,
                        midiNote: note,
                        velocity: 100,
                        voice: voice
                    )
                ],
                automation: []
            )
            let audio = try renderer.render(composition, sampleRate: 8_000)
            return try XCTUnwrap(audio.tracks.first { $0.track == .percussion }).samples
        }

        let kick = try render(.kick, note: 36)
        let clap = try render(.clap, note: 39)
        let shaker = try render(.shaker, note: 70)
        let conga = try render(.congaLow, note: 60)

        XCTAssertNotEqual(kick, clap)
        XCTAssertNotEqual(clap, shaker)
        XCTAssertNotEqual(shaker, conga)
        XCTAssertGreaterThan(rootMeanSquare(kick), 0.001)
        XCTAssertGreaterThan(rootMeanSquare(clap), 0.001)
        XCTAssertGreaterThan(rootMeanSquare(shaker), 0.001)
        XCTAssertGreaterThan(rootMeanSquare(conga), 0.001)
    }

    func testDistinctKeysVoicesRenderDifferentEnvelopes() throws {
        func render(_ voice: InstrumentVoice) throws -> [Float] {
            let composition = Composition(
                seed: 11,
                bars: 1,
                tempoBPM: 96,
                meterNumerator: 4,
                meterDenominator: 4,
                events: [
                    MusicalEvent(
                        track: .keys,
                        bar: 0,
                        step: 0,
                        midiNote: 72,
                        velocity: 90,
                        durationSteps: 8,
                        voice: voice
                    )
                ],
                automation: []
            )
            let audio = try renderer.render(composition, sampleRate: 8_000)
            return try XCTUnwrap(audio.tracks.first { $0.track == .keys }).samples
        }

        XCTAssertNotEqual(try render(.keysLead), try render(.keysPad))
        XCTAssertNotEqual(try render(.keysPad), try render(.keysPluck))
    }

    func testLoFiAndNightDriveRenderAsDistinctAudibleLocalMixes() throws {
        let request = CompositionRequest(
            seed: 0x5150,
            bars: 2,
            tempoBPM: 96,
            influence: .init(grooveDensity: .steady, breathingExpression: 0.62),
            bodyProfile: .init(
                pulseEnergy: 0.62,
                breathingEnergy: 0.62,
                chestPosition: 0.58,
                chestMotion: 0.46,
                fingerprintSeed: 0x5150
            )
        )
        let loFi = try renderer.render(LoFiRoomComposer().compose(request), sampleRate: 8_000)
        let night = try renderer.render(NightDriveComposer().compose(request), sampleRate: 8_000)

        XCTAssertEqual(loFi.tracks.map(\.track), [.percussion, .bass, .keys])
        XCTAssertEqual(night.tracks.map(\.track), [.percussion, .bass, .keys])
        XCTAssertNotEqual(loFi, night)

        for rendered in [loFi, night] {
            for track in rendered.tracks {
                XCTAssertGreaterThan(
                    rootMeanSquare(track.samples),
                    0.001,
                    "\(track.track) should contain audible energy for every hidden palette candidate."
                )
                XCTAssertTrue(track.samples.allSatisfy(\.isFinite))
            }
        }

        XCTAssertNotEqual(
            try XCTUnwrap(loFi.tracks.first { $0.track == .percussion }).samples,
            try XCTUnwrap(night.tracks.first { $0.track == .percussion }).samples
        )
        XCTAssertNotEqual(
            try XCTUnwrap(loFi.tracks.first { $0.track == .bass }).samples,
            try XCTUnwrap(night.tracks.first { $0.track == .bass }).samples
        )
        XCTAssertNotEqual(
            try XCTUnwrap(loFi.tracks.first { $0.track == .keys }).samples,
            try XCTUnwrap(night.tracks.first { $0.track == .keys }).samples
        )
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
