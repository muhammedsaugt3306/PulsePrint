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

    func testEightBarGrooveDevelopsAcrossAuthoredPhrase() {
        let composition = AfroGrooveComposer().compose(
            .init(
                seed: 42,
                bars: 8,
                influence: .init(grooveDensity: .steady, breathingExpression: 0.5)
            )
        )

        func steps(_ track: InstrumentTrack, bar: Int) -> [Int] {
            Array(
                Set(
                    composition.events
                        .filter { $0.track == track && $0.bar == bar }
                        .map(\.step)
                )
            ).sorted()
        }

        XCTAssertNotEqual(steps(.percussion, bar: 0), steps(.percussion, bar: 1))
        XCTAssertNotEqual(steps(.bass, bar: 0), steps(.bass, bar: 1))
        XCTAssertNotEqual(steps(.keys, bar: 0), steps(.keys, bar: 1))
        XCTAssertNotEqual(steps(.percussion, bar: 2), steps(.percussion, bar: 3))
    }

    func testSeedSelectsOnlyAuthoredPatternVariations() {
        let composer = AfroGrooveComposer()
        let first = composer.compose(.init(seed: 2, influence: .init(grooveDensity: .steady, breathingExpression: nil)))
        let second = composer.compose(.init(seed: 3, influence: .init(grooveDensity: .steady, breathingExpression: nil)))
        XCTAssertNotEqual(first.events, second.events)
        XCTAssertEqual(composer.compose(.init(seed: 2, influence: .init(grooveDensity: .steady, breathingExpression: nil))), first)
    }

    func testBodyDrivenProfileCreatesDistinctSessionCompositionFromSameBaseSeed() {
        let composer = AfroGrooveComposer()
        let calm = BodyDrivenMusicalProfile(
            pulseEnergy: 0.18,
            breathingEnergy: 0.22,
            chestPosition: 0.28,
            chestMotion: 0.2,
            fingerprintSeed: 0x1111
        )
        let active = BodyDrivenMusicalProfile(
            pulseEnergy: 0.82,
            breathingEnergy: 0.78,
            chestPosition: 0.74,
            chestMotion: 0.86,
            fingerprintSeed: 0xEEEE
        )

        let first = composer.compose(
            .init(
                seed: calm.fingerprintSeed,
                influence: .init(grooveDensity: .steady, breathingExpression: 0.5),
                bodyProfile: calm
            )
        )
        let second = composer.compose(
            .init(
                seed: active.fingerprintSeed,
                influence: .init(grooveDensity: .steady, breathingExpression: 0.5),
                bodyProfile: active
            )
        )

        XCTAssertNotEqual(
            first.events.filter { $0.track == .percussion },
            second.events.filter { $0.track == .percussion }
        )
        XCTAssertNotEqual(
            first.events.filter { $0.track == .keys },
            second.events.filter { $0.track == .keys }
        )
        XCTAssertNotEqual(
            first.events.filter { $0.track == .bass },
            second.events.filter { $0.track == .bass }
        )
    }

    func testBodyDrivenCompositionRemainsDeterministicForSameAcceptedSignals() {
        let composer = AfroGrooveComposer()
        let profile = BodyDrivenMusicalProfile(
            pulseEnergy: 0.63,
            breathingEnergy: 0.41,
            chestPosition: 0.67,
            chestMotion: 0.52,
            fingerprintSeed: 0xB0D1
        )
        let request = CompositionRequest(
            seed: profile.fingerprintSeed,
            influence: .init(grooveDensity: .steady, breathingExpression: 0.5),
            bodyProfile: profile
        )

        XCTAssertEqual(composer.compose(request), composer.compose(request))
    }

    func testAdaptiveBarRoundTripsEventsWithoutChangingOtherBars() {
        let composer = AfroGrooveComposer()
        let base = composer.compose(.init(seed: 1, bars: 8,
            influence: .init(grooveDensity: .steady, breathingExpression: 0.5)))
        let other = composer.compose(.init(seed: 2, bars: 8,
            influence: .init(grooveDensity: .driving, breathingExpression: 0.9),
            bassArrangement: .run))
        let bar = other.rebasedBar(at: 3)
        let saved = base.replacingBar(at: 3, with: bar)
        XCTAssertEqual(bar.bars, 1)
        XCTAssertTrue(bar.events.allSatisfy { $0.bar == 0 })
        XCTAssertEqual(saved.rebasedBar(at: 3).events, bar.events)
        XCTAssertEqual(saved.events.filter { $0.bar != 3 }, base.events.filter { $0.bar != 3 })
        XCTAssertNotEqual(saved.rebasedBar(at: 3).events, base.rebasedBar(at: 3).events)
    }

    func testAfroGrooveCompositionAssignsExplicitDrumAndInstrumentVoices() {
        let composition = AfroGrooveComposer().compose(
            CompositionRequest(
                seed: 41,
                influence: .init(grooveDensity: .steady, breathingExpression: 0.5),
                commands: [.init(command: .spark, bar: 3)]
            )
        )

        let drumVoices = Set(
            composition.events
                .filter { $0.track == .percussion }
                .compactMap(\.voice)
        )
        XCTAssertTrue(drumVoices.isSuperset(of: [.kick, .clap, .closedHat, .openHat, .shaker, .congaLow, .congaHigh]))
        XCTAssertTrue(composition.events.filter { $0.track == .bass }.allSatisfy { $0.voice == .bassFoundation })
        XCTAssertTrue(composition.events.filter { $0.track == .keys }.allSatisfy { $0.voice == .keysLead })
        XCTAssertTrue(composition.events.allSatisfy { $0.voice?.track == $0.track })
    }

    func testLegacyMusicalEventJSONWithoutVoiceStillDecodes() throws {
        let legacyJSON = #"{"track":"percussion","bar":0,"step":0,"midiNote":36,"velocity":100,"durationSteps":1}"#
        let event = try JSONDecoder().decode(MusicalEvent.self, from: Data(legacyJSON.utf8))

        XCTAssertEqual(event.track, .percussion)
        XCTAssertNil(event.voice)
        XCTAssertEqual(InstrumentVoice.legacyVoice(for: event.midiNote, track: event.track), .kick)
    }

    func testLoFiRoomAndNightDriveHaveDistinctDeterministicAuthoredGrammars() {
        let request = CompositionRequest(
            seed: 0xA11CE,
            bars: 8,
            tempoBPM: 96,
            influence: .init(grooveDensity: .steady, breathingExpression: 0.58),
            bodyProfile: .init(
                pulseEnergy: 0.64,
                breathingEnergy: 0.58,
                chestPosition: 0.62,
                chestMotion: 0.44,
                fingerprintSeed: 0xA11CE
            )
        )

        let loFi = LoFiRoomComposer().compose(request)
        let loFiAgain = LoFiRoomComposer().compose(request)
        let night = NightDriveComposer().compose(request)
        let nightAgain = NightDriveComposer().compose(request)

        XCTAssertEqual(loFi, loFiAgain)
        XCTAssertEqual(night, nightAgain)
        XCTAssertNotEqual(loFi.events, night.events)

        let loFiVoices = Set(loFi.events.compactMap(\.voice))
        XCTAssertTrue(loFiVoices.isSuperset(of: [
            .kick, .snare, .rim, .closedHat, .openHat, .shaker,
            .bassFoundation, .bassSub, .keysChord, .keysPad, .keysPluck, .keysLead
        ]))
        XCTAssertFalse(loFiVoices.contains(.congaLow))
        XCTAssertFalse(loFiVoices.contains(.metallicAccent))

        let nightVoices = Set(night.events.compactMap(\.voice))
        XCTAssertTrue(nightVoices.isSuperset(of: [
            .kick, .snare, .rim, .closedHat, .openHat, .metallicAccent,
            .bassSub, .bassSynth, .keysPad, .keysPluck, .keysLead
        ]))
        XCTAssertFalse(nightVoices.contains(.congaLow))
        XCTAssertFalse(nightVoices.contains(.shaker))

        XCTAssertTrue(loFi.events.allSatisfy { $0.voice?.track == $0.track })
        XCTAssertTrue(night.events.allSatisfy { $0.voice?.track == $0.track })
    }

    func testBodyProfileChangesLoFiAndNightDriveMusicalEventSequences() {
        let low = BodyDrivenMusicalProfile(
            pulseEnergy: 0.15, breathingEnergy: 0.2,
            chestPosition: 0.25, chestMotion: 0.2, fingerprintSeed: 11
        )
        let high = BodyDrivenMusicalProfile(
            pulseEnergy: 0.9, breathingEnergy: 0.88,
            chestPosition: 0.85, chestMotion: 0.8, fingerprintSeed: 99
        )
        func request(_ profile: BodyDrivenMusicalProfile) -> CompositionRequest {
            .init(
                seed: profile.fingerprintSeed,
                bars: 8,
                tempoBPM: 96,
                influence: .init(
                    grooveDensity: profile.pulseEnergy < 0.34 ? .sparse : .driving,
                    breathingExpression: profile.breathingEnergy
                ),
                bodyProfile: profile
            )
        }

        XCTAssertNotEqual(
            LoFiRoomComposer().compose(request(low)).events,
            LoFiRoomComposer().compose(request(high)).events
        )
        XCTAssertNotEqual(
            NightDriveComposer().compose(request(low)).events,
            NightDriveComposer().compose(request(high)).events
        )
    }

    func testThreePaletteCatalogueKeepsUnimplementedKitsUnavailable() throws {
        XCTAssertEqual(SoundPaletteDefinition.all.map(\.id), [.afroGroove, .loFiRoom, .nightDrive])
        let afro = try XCTUnwrap(SoundPaletteDefinition.definition(for: .afroGroove))
        let loFi = try XCTUnwrap(SoundPaletteDefinition.definition(for: .loFiRoom))
        let night = try XCTUnwrap(SoundPaletteDefinition.definition(for: .nightDrive))

        XCTAssertTrue(afro.isPlayable)
        XCTAssertFalse(loFi.isPlayable)
        XCTAssertFalse(night.isPlayable)
        XCTAssertNotEqual(afro.percussionVoices, loFi.percussionVoices)
        XCTAssertNotEqual(loFi.keysVoices, night.keysVoices)
        for palette in SoundPaletteDefinition.all {
            XCTAssertTrue(palette.percussionVoices.allSatisfy { $0.track == .percussion })
            XCTAssertTrue(palette.bassVoices.allSatisfy { $0.track == .bass })
            XCTAssertTrue(palette.keysVoices.allSatisfy { $0.track == .keys })
        }
    }

    func testInstrumentVoiceIdentityMapsToOneTopLevelRole() {
        XCTAssertEqual(InstrumentVoice.kick.track, .percussion)
        XCTAssertEqual(InstrumentVoice.shaker.track, .percussion)
        XCTAssertEqual(InstrumentVoice.bassSub.track, .bass)
        XCTAssertEqual(InstrumentVoice.keysChord.track, .keys)
    }

    func testBreathingExpressionSelectsDistinctAuthoredKeysArrangements() {
        let composer = AfroGrooveComposer()
        let soft = composer.compose(
            .init(
                seed: 1,
                influence: .init(grooveDensity: .steady, breathingExpression: 0.15)
            )
        )
        let open = composer.compose(
            .init(
                seed: 1,
                influence: .init(grooveDensity: .steady, breathingExpression: 0.5)
            )
        )
        let lifted = composer.compose(
            .init(
                seed: 1,
                influence: .init(grooveDensity: .steady, breathingExpression: 0.9)
            )
        )

        let softKeys = soft.events.filter { $0.track == .keys }
        let openKeys = open.events.filter { $0.track == .keys }
        let liftedKeys = lifted.events.filter { $0.track == .keys }

        XCTAssertNotEqual(softKeys, openKeys)
        XCTAssertNotEqual(openKeys, liftedKeys)
        XCTAssertLessThan(softKeys.count, openKeys.count)
        XCTAssertLessThan(openKeys.count, liftedKeys.count)
        XCTAssertEqual(soft.events.filter { $0.track != .keys }, open.events.filter { $0.track != .keys })
        XCTAssertEqual(open.events.filter { $0.track != .keys }, lifted.events.filter { $0.track != .keys })
    }

    func testBassArrangementsProduceDistinctChordSafePhrasesAndLeaveOtherTracksIntact() {
        let composer = AfroGrooveComposer()
        let roots = [45, 41, 48, 43]
        let variants = BassArrangement.allCases.map { arrangement in
            composer.compose(.init(seed: 42,
                influence: .init(grooveDensity: .steady, breathingExpression: 0.5),
                bassArrangement: arrangement))
        }
        for variant in variants {
            XCTAssertEqual(variant.events.filter { $0.track != .bass },
                           variants[0].events.filter { $0.track != .bass })
            XCTAssertTrue(variant.events.filter { $0.track == .bass }.allSatisfy { event in
                let root = roots[event.bar % roots.count]
                return [root, root + 7, root + 12].contains(event.midiNote)
            })
            XCTAssertEqual(variant.tempoBPM, 96)
            XCTAssertEqual(variant.bars, 8)
        }
        let distinct = variants.map { $0.events.filter { $0.track == .bass } }
        XCTAssertNotEqual(distinct[0], distinct[1])
        XCTAssertNotEqual(distinct[1], distinct[2])
        XCTAssertNotEqual(distinct[0], distinct[2])
        XCTAssertTrue(distinct[0].allSatisfy { $0.durationSteps >= 4 })
        XCTAssertTrue(distinct[2].allSatisfy { $0.durationSteps == 1 })
    }

    func testPulseDensityChangesEachPrimaryDrumVoiceAndPreservesBackbeat() {
        let composer = AfroGrooveComposer()
        let light = composer.compose(.init(seed: 1, influence: .init(grooveDensity: .sparse, breathingExpression: 0.5)))
        let full = composer.compose(.init(seed: 1, influence: .init(grooveDensity: .driving, breathingExpression: 0.5)))
        for voice in [InstrumentVoice.kick, .clap, .closedHat, .openHat] {
            XCTAssertNotEqual(light.events.filter { $0.voice == voice }, full.events.filter { $0.voice == voice })
        }
        for bar in 0..<full.bars {
            let events = full.events.filter { $0.bar == bar }
            let clap = Set(events.filter { $0.voice == .clap }.map(\.step))
            XCTAssertTrue(clap.isSuperset(of: [4, 12]))
            let open = Set(events.filter { $0.voice == .openHat }.map(\.step))
            let closed = Set(events.filter { $0.voice == .closedHat }.map(\.step))
            XCTAssertTrue(open.isDisjoint(with: closed))
        }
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

    func testOriginalGrooveRemixReturnsTheExactComposition() {
        let source = makeRemixSourceComposition()
        let remix = CompositionRemixer().remix(source, feel: .original)

        XCTAssertEqual(remix, source)
    }

    func testLighterGrooveRemixPreservesMelodyAutomationAndSignalEvents() {
        let source = makeRemixSourceComposition()
        let remix = CompositionRemixer().remix(source, feel: .lighter)

        XCTAssertEqual(remix.seed, source.seed)
        XCTAssertEqual(remix.bars, source.bars)
        XCTAssertEqual(remix.tempoBPM, source.tempoBPM)
        XCTAssertEqual(remix.meterNumerator, source.meterNumerator)
        XCTAssertEqual(remix.meterDenominator, source.meterDenominator)
        XCTAssertEqual(
            remix.events.filter { $0.track == .keys },
            source.events.filter { $0.track == .keys }
        )
        XCTAssertEqual(remix.automation, source.automation)
        XCTAssertEqual(
            remix.events.filter { $0.track == .percussion && $0.midiNote == 46 },
            source.events.filter { $0.track == .percussion && $0.midiNote == 46 }
        )
        XCTAssertLessThan(
            remix.events.filter { $0.track == .percussion }.count,
            source.events.filter { $0.track == .percussion }.count
        )
        XCTAssertLessThan(
            remix.events.filter { $0.track == .bass }.count,
            source.events.filter { $0.track == .bass }.count
        )
    }

    func testFullerGrooveRemixUsesOnlyAuthoredSupportVocabulary() {
        let source = makeRemixSourceComposition()
        let remix = CompositionRemixer().remix(source, feel: .fuller)

        XCTAssertEqual(
            remix.events.filter { $0.track == .keys },
            source.events.filter { $0.track == .keys }
        )
        XCTAssertEqual(remix.automation, source.automation)

        let added = remix.events.filter { !source.events.contains($0) }
        XCTAssertFalse(added.isEmpty)

        for event in added {
            switch event.track {
            case .percussion:
                XCTAssertEqual(event.midiNote, 42)
                XCTAssertTrue([2, 3, 6, 7, 10, 11, 14, 15].contains(event.step))
            case .bass:
                XCTAssertTrue([6, 14].contains(event.step))
                let sourceRoots = source.events
                    .filter { $0.track == .bass && $0.bar == event.bar }
                    .map(\.midiNote)
                XCTAssertTrue(sourceRoots.contains(event.midiNote))
            case .keys:
                XCTFail("Fuller remix must not invent melodic events.")
            }
        }
    }

    func testGrooveRemixIsDeterministicAndLeavesSourceUnchanged() {
        let source = makeRemixSourceComposition()
        let sourceCopy = source
        let remixer = CompositionRemixer()

        let first = remixer.remix(source, feel: .fuller)
        let second = remixer.remix(source, feel: .fuller)

        XCTAssertEqual(first, second)
        XCTAssertEqual(source, sourceCopy)
    }

    func testGrooveRemixEventsRemainValidAndDeterministicallySorted() {
        let source = makeRemixSourceComposition()

        for feel in GrooveRemixFeel.allCases {
            let remix = CompositionRemixer().remix(source, feel: feel)

            XCTAssertTrue(
                remix.events.allSatisfy {
                    $0.bar >= 0
                        && $0.bar < remix.bars
                        && $0.step >= 0
                        && $0.step < Composition.stepsPerBar
                        && (0...127).contains($0.midiNote)
                        && (0...127).contains($0.velocity)
                        && $0.durationSteps > 0
                }
            )

            let sorted = remix.events.sorted(by: MusicalEvent.canonicalOrder)
            XCTAssertEqual(remix.events, sorted)
        }
    }

    private func makeRemixSourceComposition() -> Composition {
        AfroGrooveComposer().compose(
            CompositionRequest(
                seed: 43,
                bars: 8,
                tempoBPM: 96,
                influence: MusicalInfluence(
                    grooveDensity: .steady,
                    breathingExpression: 0.72
                ),
                commands: [
                    JamCommandEvent(command: .lift, bar: 2),
                    JamCommandEvent(command: .spark, bar: 5)
                ]
            )
        )
    }

    func testBreathingTraceNormalizesUnitlessWaveformAndSmoothsTheMusicalControl() {
        var interpreter = BreathingTraceInterpreter()
        let samples = (0...300).map { index -> TimedSignalSample<Double> in
            let timestamp = Double(index) / 30
            let value = sin(2 * Double.pi * timestamp / 5 + .pi / 2)
            return TimedSignalSample(value: value, timestamp: timestamp, stable: true)
        }
        let rate = TimedSignalSample(value: 12.0, timestamp: 10, confidence: 90, stable: true)

        let result = interpreter.consume(samples, breathingRate: rate, now: 10)

        XCTAssertEqual(interpreter.status, .ready)
        XCTAssertNotNil(result)
        XCTAssertGreaterThan(result ?? 0, 0.55)
        XCTAssertLessThanOrEqual(result ?? 1, 1)
    }

    func testBreathingTraceNormalizationIsInvariantToUnitlessOffsetAndScale() {
        let source = (0...300).map { index -> TimedSignalSample<Double> in
            let timestamp = Double(index) / 30
            let value = sin(2 * Double.pi * timestamp / 5 + .pi / 2)
            return TimedSignalSample(value: value, timestamp: timestamp, stable: true)
        }
        let transformed = source.map {
            TimedSignalSample(
                value: ($0.value * 37) + 420,
                timestamp: $0.timestamp,
                stable: $0.stable
            )
        }
        let rate = TimedSignalSample(value: 12.0, timestamp: 10, confidence: 90, stable: true)
        var first = BreathingTraceInterpreter()
        var second = BreathingTraceInterpreter()

        let firstValue = first.consume(source, breathingRate: rate, now: 10)
        let secondValue = second.consume(transformed, breathingRate: rate, now: 10)

        XCTAssertEqual(firstValue ?? -1, secondValue ?? -2, accuracy: 0.000_001)
    }

    func testBreathingTraceRequiresFreshStableTraceAndConfidentBreathingRate() {
        let rate = TimedSignalSample(value: 12.0, timestamp: 10, confidence: 90, stable: true)
        let freshSamples = (0...300).map { index -> TimedSignalSample<Double> in
            let timestamp = Double(index) / 30
            return TimedSignalSample(
                value: sin(2 * Double.pi * timestamp / 5),
                timestamp: timestamp,
                stable: true
            )
        }

        var stale = BreathingTraceInterpreter()
        let staleSamples = freshSamples.map {
            TimedSignalSample(value: $0.value, timestamp: $0.timestamp - 2, stable: true)
        }
        XCTAssertNil(stale.consume(staleSamples, breathingRate: rate, now: 10))
        XCTAssertEqual(stale.status, .stale)

        var lowConfidence = BreathingTraceInterpreter()
        let weakRate = TimedSignalSample(value: 12.0, timestamp: 10, confidence: 20, stable: true)
        XCTAssertNil(lowConfidence.consume(freshSamples, breathingRate: weakRate, now: 10))
        XCTAssertEqual(lowConfidence.status, .blocked)

        var unstable = BreathingTraceInterpreter()
        var unstableSamples = freshSamples
        let last = try! XCTUnwrap(unstableSamples.last)
        unstableSamples.append(
            TimedSignalSample(value: last.value, timestamp: last.timestamp + 0.01, stable: false)
        )
        let currentRate = TimedSignalSample(
            value: 12.0,
            timestamp: 10.01,
            confidence: 90,
            stable: true
        )
        XCTAssertNil(unstable.consume(unstableSamples, breathingRate: currentRate, now: 10.01))
        XCTAssertEqual(unstable.status, .blocked)

        var future = BreathingTraceInterpreter()
        let futureSample = TimedSignalSample(value: 0.7, timestamp: 10.1, stable: true)
        XCTAssertNil(future.consume([futureSample], breathingRate: rate, now: 10))
        XCTAssertEqual(future.status, .invalidSignal)
    }

    func testBreathingTraceRejectsFlatAndInsufficientWaveforms() {
        let rate = TimedSignalSample(value: 12.0, timestamp: 10, confidence: 90, stable: true)
        var flat = BreathingTraceInterpreter()
        let flatSamples = (0...300).map { index in
            TimedSignalSample(value: 0.25, timestamp: Double(index) / 30, stable: true)
        }
        XCTAssertNil(flat.consume(flatSamples, breathingRate: rate, now: 10))
        XCTAssertEqual(flat.status, .invalidSignal)

        var warming = BreathingTraceInterpreter()
        let shortSamples = (0...20).map { index in
            TimedSignalSample(
                value: sin(Double(index) / 3),
                timestamp: 9 + Double(index) / 30,
                stable: true
            )
        }
        XCTAssertNil(warming.consume(shortSamples, breathingRate: rate, now: 10))
        XCTAssertEqual(warming.status, .warmingUp)
    }

    func testBreathingTraceResetCanPreserveTheConsumedTimestamp() {
        var interpreter = BreathingTraceInterpreter()
        let rate = TimedSignalSample(value: 12.0, timestamp: 10, confidence: 90, stable: true)
        let samples = (0...300).map { index in
            TimedSignalSample(
                value: sin(Double(index) / 8),
                timestamp: Double(index) / 30,
                stable: true
            )
        }
        _ = interpreter.consume(samples, breathingRate: rate, now: 10)
        let lastTimestamp = interpreter.lastProcessedSampleTimestamp

        interpreter.reset(preservingTimestamp: true)

        XCTAssertEqual(interpreter.lastProcessedSampleTimestamp, lastTimestamp)
        XCTAssertEqual(interpreter.status, .warmingUp)
    }

}
