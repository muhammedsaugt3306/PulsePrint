import Foundation

/// Authored Lo‑Fi Room grammar. It intentionally uses softer/snappier
/// percussion, layered rounded bass and chord/pad voices instead of reusing
/// Afro Groove's conga/clap vocabulary.
public struct LoFiRoomComposer: Sendable {
    public init() {}

    public func compose(_ request: CompositionRequest) -> Composition {
        let density = request.influence.grooveDensity ?? .steady
        let breath = min(max(request.influence.breathingExpression ?? 0.5, 0), 1)
        let variant = Int(request.seed % 4)
        var events: [MusicalEvent] = []
        var automation: [MusicalAutomationEvent] = []

        for bar in 0..<request.bars {
            events += drums(bar: bar, density: density, variant: variant, body: request.bodyProfile)
            events += bass(bar: bar, density: density, variant: variant, body: request.bodyProfile)
            events += keys(bar: bar, breath: breath, variant: variant, body: request.bodyProfile)
            automation.append(
                .init(
                    track: .keys,
                    bar: bar,
                    step: 0,
                    parameter: .keysFilterOpenness,
                    value: 0.28 + breath * 0.34
                )
            )
        }

        return Composition(
            seed: request.seed,
            bars: request.bars,
            tempoBPM: request.tempoBPM,
            meterNumerator: 4,
            meterDenominator: 4,
            events: events.sorted(by: MusicalEvent.canonicalOrder),
            automation: automation
        )
    }

    private func drums(
        bar: Int,
        density: GrooveDensity,
        variant: Int,
        body: BodyDrivenMusicalProfile?
    ) -> [MusicalEvent] {
        let phrase = bar % 4
        var kickSteps: [Int]
        switch density {
        case .sparse:
            kickSteps = phrase.isMultiple(of: 2) ? [0, 9] : [0, 10]
        case .steady:
            kickSteps = phrase.isMultiple(of: 2) ? [0, 7, 10] : [0, 6, 11]
        case .driving:
            kickSteps = [0, 5, 8, 11, 14]
        }
        if variant.isMultiple(of: 2), phrase == 3 { kickSteps.append(15) }
        if let body, body.pulseEnergy > 0.72 { kickSteps.append(13) }

        let kickVelocity = body.map { 72 + Int($0.pulseEnergy * 24) } ?? 84
        var result = Array(Set(kickSteps)).sorted().map {
            MusicalEvent(
                track: .percussion, bar: bar, step: $0,
                midiNote: 36, velocity: kickVelocity, voice: .kick
            )
        }

        for step in [4, 12] {
            result.append(
                .init(
                    track: .percussion, bar: bar, step: step,
                    midiNote: 38, velocity: 66, voice: .snare
                )
            )
        }

        let rimSteps = phrase.isMultiple(of: 2) ? [6, 14] : [2, 10]
        for step in rimSteps {
            result.append(
                .init(
                    track: .percussion, bar: bar, step: step,
                    midiNote: 37, velocity: 38, voice: .rim
                )
            )
        }

        let hatSteps: [Int]
        switch density {
        case .sparse: hatSteps = [2, 6, 10, 14]
        case .steady: hatSteps = [2, 6, 7, 10, 14, 15]
        case .driving: hatSteps = [1, 2, 5, 6, 9, 10, 13, 14]
        }
        for step in hatSteps {
            result.append(
                .init(
                    track: .percussion, bar: bar, step: step,
                    midiNote: 42, velocity: 34, voice: .closedHat
                )
            )
        }

        if phrase == 3 {
            result.append(
                .init(
                    track: .percussion, bar: bar, step: 15,
                    midiNote: 46, velocity: 40, voice: .openHat
                )
            )
        }
        if density != .sparse {
            for step in [3, 7, 11, 15] {
                result.append(
                    .init(
                        track: .percussion, bar: bar, step: step,
                        midiNote: 70, velocity: 24, voice: .shaker
                    )
                )
            }
        }
        return result
    }

    private func bass(
        bar: Int,
        density: GrooveDensity,
        variant: Int,
        body: BodyDrivenMusicalProfile?
    ) -> [MusicalEvent] {
        let roots = variant.isMultiple(of: 2)
            ? [48, 44, 41, 46]
            : [48, 43, 41, 46]
        let root = roots[bar % roots.count]
        var steps = density == .sparse ? [0, 10] : [0, 8, 14]
        if density == .driving { steps.append(6) }
        if let body, body.breathingEnergy > 0.7 { steps.append(12) }

        var result: [MusicalEvent] = []
        for step in Array(Set(steps)).sorted() {
            result.append(
                .init(
                    track: .bass, bar: bar, step: step,
                    midiNote: root, velocity: 66, durationSteps: 3,
                    voice: .bassFoundation
                )
            )
        }
        if bar.isMultiple(of: 2) {
            result.append(
                .init(
                    track: .bass, bar: bar, step: 0,
                    midiNote: max(root - 12, 24), velocity: 44,
                    durationSteps: 6, voice: .bassSub
                )
            )
        }
        return result
    }

    private func keys(
        bar: Int,
        breath: Double,
        variant: Int,
        body: BodyDrivenMusicalProfile?
    ) -> [MusicalEvent] {
        let roots = variant.isMultiple(of: 2)
            ? [60, 56, 53, 58]
            : [60, 55, 53, 58]
        let root = roots[bar % roots.count]
        let register = body.map { $0.breathingEnergy > 0.72 ? 12 : 0 } ?? 0
        let chord = [root, root + 3, root + 7].map { $0 + register }
        var result: [MusicalEvent] = []

        for step in [0, 8] {
            for note in chord {
                result.append(
                    .init(
                        track: .keys, bar: bar, step: step,
                        midiNote: note, velocity: 50,
                        durationSteps: breath < 0.34 ? 7 : 5,
                        voice: .keysChord
                    )
                )
            }
        }

        result.append(
            .init(
                track: .keys, bar: bar, step: 0,
                midiNote: root + 12 + register, velocity: 32,
                durationSteps: 16, voice: .keysPad
            )
        )

        let pluckSteps = breath < 0.34 ? [6, 14] : (breath < 0.67 ? [3, 7, 11, 15] : [2, 5, 9, 13, 15])
        let motif = [root + 12, root + 15, root + 19, root + 17, root + 15]
        for (index, step) in pluckSteps.enumerated() {
            result.append(
                .init(
                    track: .keys, bar: bar, step: step,
                    midiNote: motif[index % motif.count] + register,
                    velocity: 42 + Int(breath * 20), durationSteps: 2,
                    voice: .keysPluck
                )
            )
        }

        if bar % 4 == 3 {
            for (step, note) in zip([10, 13, 15], [root + 19, root + 17, root + 15]) {
                result.append(
                    .init(
                        track: .keys, bar: bar, step: step,
                        midiNote: note + register, velocity: 54,
                        durationSteps: 2, voice: .keysLead
                    )
                )
            }
        }
        return result
    }
}

/// Authored Night Drive grammar. It uses electronic/snare/metallic percussion,
/// sub + synth bass and a pad/arpeggio/lead stack for a clearly different
/// musical identity from Afro Groove and Lo‑Fi Room.
public struct NightDriveComposer: Sendable {
    public init() {}

    public func compose(_ request: CompositionRequest) -> Composition {
        let density = request.influence.grooveDensity ?? .steady
        let breath = min(max(request.influence.breathingExpression ?? 0.5, 0), 1)
        let variant = Int(request.seed % 4)
        var events: [MusicalEvent] = []
        var automation: [MusicalAutomationEvent] = []

        for bar in 0..<request.bars {
            events += drums(bar: bar, density: density, variant: variant, body: request.bodyProfile)
            events += bass(bar: bar, density: density, variant: variant, body: request.bodyProfile)
            events += keys(bar: bar, breath: breath, variant: variant, body: request.bodyProfile)
            automation.append(
                .init(
                    track: .keys,
                    bar: bar,
                    step: 0,
                    parameter: .keysFilterOpenness,
                    value: 0.46 + breath * 0.46
                )
            )
        }

        return Composition(
            seed: request.seed,
            bars: request.bars,
            tempoBPM: request.tempoBPM,
            meterNumerator: 4,
            meterDenominator: 4,
            events: events.sorted(by: MusicalEvent.canonicalOrder),
            automation: automation
        )
    }

    private func drums(
        bar: Int,
        density: GrooveDensity,
        variant: Int,
        body: BodyDrivenMusicalProfile?
    ) -> [MusicalEvent] {
        let phrase = bar % 4
        var kickSteps: [Int]
        switch density {
        case .sparse: kickSteps = [0, 8]
        case .steady: kickSteps = phrase.isMultiple(of: 2) ? [0, 6, 8, 14] : [0, 7, 10, 14]
        case .driving: kickSteps = [0, 4, 7, 8, 12, 14]
        }
        if let body, body.pulseEnergy > 0.7 { kickSteps.append(11) }
        let velocity = body.map { 84 + Int($0.pulseEnergy * 30) } ?? 102
        var result = Array(Set(kickSteps)).sorted().map {
            MusicalEvent(
                track: .percussion, bar: bar, step: $0,
                midiNote: 36, velocity: velocity, voice: .kick
            )
        }

        for step in [4, 12] {
            result.append(
                .init(
                    track: .percussion, bar: bar, step: step,
                    midiNote: 38, velocity: 88, voice: .snare
                )
            )
        }

        let hats = density == .sparse
            ? [2, 6, 10, 14]
            : (density == .steady ? [2, 3, 6, 7, 10, 11, 14, 15] : Array(0..<16).filter { !$0.isMultiple(of: 4) })
        for step in hats {
            result.append(
                .init(
                    track: .percussion, bar: bar, step: step,
                    midiNote: 42, velocity: 48, voice: .closedHat
                )
            )
        }

        if density != .sparse {
            for step in [7, 15] {
                result.append(
                    .init(
                        track: .percussion, bar: bar, step: step,
                        midiNote: 46, velocity: 54, voice: .openHat
                    )
                )
            }
        }
        if phrase == 3 || (variant == 3 && phrase == 1) {
            result.append(
                .init(
                    track: .percussion, bar: bar, step: 15,
                    midiNote: 81, velocity: 62, voice: .metallicAccent
                )
            )
        }
        for step in [3, 11] {
            result.append(
                .init(
                    track: .percussion, bar: bar, step: step,
                    midiNote: 37, velocity: 36, voice: .rim
                )
            )
        }
        return result
    }

    private func bass(
        bar: Int,
        density: GrooveDensity,
        variant: Int,
        body: BodyDrivenMusicalProfile?
    ) -> [MusicalEvent] {
        let roots = variant.isMultiple(of: 2)
            ? [36, 43, 39, 46]
            : [36, 41, 39, 43]
        let root = roots[bar % roots.count]
        let pulse = body?.pulseEnergy ?? 0.5
        let synthSteps = density == .sparse ? [0, 8] : (density == .steady ? [0, 4, 8, 12] : [0, 3, 6, 8, 11, 14])
        var result: [MusicalEvent] = [
            .init(
                track: .bass, bar: bar, step: 0,
                midiNote: root, velocity: 72,
                durationSteps: 16, voice: .bassSub
            )
        ]
        for step in synthSteps {
            let octave = pulse > 0.72 && step >= 8 ? 12 : 0
            result.append(
                .init(
                    track: .bass, bar: bar, step: step,
                    midiNote: root + 12 + octave,
                    velocity: 62 + Int(pulse * 22),
                    durationSteps: 2, voice: .bassSynth
                )
            )
        }
        return result
    }

    private func keys(
        bar: Int,
        breath: Double,
        variant: Int,
        body: BodyDrivenMusicalProfile?
    ) -> [MusicalEvent] {
        let roots = variant.isMultiple(of: 2)
            ? [60, 67, 63, 70]
            : [60, 65, 63, 67]
        let root = roots[bar % roots.count]
        let chestLift = body.map { $0.chestPosition > 0.7 ? 12 : 0 } ?? 0
        var result: [MusicalEvent] = []

        let padChord = [root, root + 3, root + 7]
        for note in padChord {
            result.append(
                .init(
                    track: .keys, bar: bar, step: 0,
                    midiNote: note + chestLift, velocity: 44,
                    durationSteps: 16, voice: .keysPad
                )
            )
        }

        let arp = [root + 12, root + 15, root + 19, root + 22]
        let arpSteps = breath < 0.34
            ? [0, 4, 8, 12]
            : (breath < 0.67 ? [0, 2, 4, 6, 8, 10, 12, 14] : Array(0..<16))
        for (index, step) in arpSteps.enumerated() {
            result.append(
                .init(
                    track: .keys, bar: bar, step: step,
                    midiNote: arp[index % arp.count] + chestLift,
                    velocity: 40 + Int(breath * 26),
                    durationSteps: 1, voice: .keysPluck
                )
            )
        }

        if bar % 4 == 3 {
            for (step, note) in zip([8, 11, 14], [root + 24, root + 27, root + 31]) {
                result.append(
                    .init(
                        track: .keys, bar: bar, step: step,
                        midiNote: note + chestLift, velocity: 70,
                        durationSteps: 2, voice: .keysLead
                    )
                )
            }
        }
        return result
    }
}
