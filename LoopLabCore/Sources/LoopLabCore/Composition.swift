import Foundation

public enum InstrumentTrack: String, Codable, Sendable, CaseIterable, Identifiable, Hashable {
    case percussion, bass, keys

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .percussion: return "Drums"
        case .bass: return "Bass"
        case .keys: return "Keys"
        }
    }
}

/// A semantic sound voice inside one of Loop Lab's three top-level tracks.
/// Voice identity is separate from MIDI pitch so the same note can use a
/// different sound source/envelope in another palette.
public enum InstrumentVoice: String, Codable, Sendable, CaseIterable, Identifiable, Hashable {
    // Drums / percussion
    case kick
    case clap
    case snare
    case closedHat
    case openHat
    case shaker
    case congaLow
    case congaHigh
    case rim
    case metallicAccent

    // Bass
    case bassFoundation
    case bassSub
    case bassSynth

    // Keys / melody
    case keysChord
    case keysPad
    case keysPluck
    case keysLead

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .kick: return "Kick"
        case .clap: return "Clap"
        case .snare: return "Snare"
        case .closedHat: return "Closed hat"
        case .openHat: return "Open hat"
        case .shaker: return "Shaker"
        case .congaLow: return "Low conga"
        case .congaHigh: return "High conga"
        case .rim: return "Rim"
        case .metallicAccent: return "Metallic accent"
        case .bassFoundation: return "Bass foundation"
        case .bassSub: return "Sub bass"
        case .bassSynth: return "Synth bass"
        case .keysChord: return "Chord bed"
        case .keysPad: return "Pad"
        case .keysPluck: return "Pluck"
        case .keysLead: return "Lead melody"
        }
    }

    public var track: InstrumentTrack {
        switch self {
        case .kick, .clap, .snare, .closedHat, .openHat, .shaker,
             .congaLow, .congaHigh, .rim, .metallicAccent:
            return .percussion
        case .bassFoundation, .bassSub, .bassSynth:
            return .bass
        case .keysChord, .keysPad, .keysPluck, .keysLead:
            return .keys
        }
    }

    /// Backward compatibility for older compositions that stored only MIDI
    /// note numbers. New authored events always provide an explicit voice.
    public static func legacyVoice(
        for midiNote: Int,
        track: InstrumentTrack
    ) -> InstrumentVoice? {
        switch track {
        case .percussion:
            switch midiNote {
            case 36: return .kick
            case 39: return .clap
            case 42: return .closedHat
            case 46: return .openHat
            default: return nil
            }
        case .bass:
            return .bassFoundation
        case .keys:
            return .keysLead
        }
    }
}

public enum SoundPaletteID: String, Codable, Sendable, CaseIterable, Identifiable, Hashable {
    case afroGroove
    case loFiRoom
    case nightDrive

    public var id: String { rawValue }
}

public enum SoundPaletteAvailability: String, Codable, Sendable, Equatable {
    case playable
    case planned
}

/// Palette catalogue shared by Sound Kit, composition and audio rendering.
/// Planned palettes are descriptive only and must not be offered for playback.
public struct SoundPaletteDefinition: Equatable, Sendable, Identifiable {
    public let id: SoundPaletteID
    public let displayName: String
    public let availability: SoundPaletteAvailability
    public let percussionVoices: [InstrumentVoice]
    public let bassVoices: [InstrumentVoice]
    public let keysVoices: [InstrumentVoice]

    public var isPlayable: Bool { availability == .playable }

    public static let all: [SoundPaletteDefinition] = [
        .init(
            id: .afroGroove,
            displayName: "Afro Groove",
            availability: .playable,
            percussionVoices: [.kick, .clap, .closedHat, .openHat, .shaker, .congaLow, .congaHigh],
            bassVoices: [.bassFoundation, .bassSub, .bassSynth],
            keysVoices: [.keysLead, .keysPad, .keysPluck]
        ),
        .init(
            id: .loFiRoom,
            displayName: "Lo-Fi Room",
            availability: .planned,
            percussionVoices: [.kick, .snare, .rim, .closedHat, .openHat, .shaker],
            bassVoices: [.bassFoundation, .bassSub],
            keysVoices: [.keysChord, .keysPad, .keysPluck, .keysLead]
        ),
        .init(
            id: .nightDrive,
            displayName: "Night Drive",
            availability: .planned,
            percussionVoices: [.kick, .snare, .closedHat, .openHat, .rim, .metallicAccent],
            bassVoices: [.bassSub, .bassSynth],
            keysVoices: [.keysPad, .keysPluck, .keysLead]
        )
    ]

    public var allVoices: [InstrumentVoice] {
        percussionVoices + bassVoices + keysVoices
    }

    public static func definition(for id: SoundPaletteID) -> SoundPaletteDefinition? {
        all.first { $0.id == id }
    }
}

public struct MusicalEvent: Equatable, Codable, Sendable {
    public let track: InstrumentTrack
    public let voice: InstrumentVoice?
    public let bar: Int
    public let step: Int
    public let midiNote: Int
    public let velocity: Int
    public let durationSteps: Int

    public init(
        track: InstrumentTrack,
        bar: Int,
        step: Int,
        midiNote: Int,
        velocity: Int,
        durationSteps: Int = 1,
        voice: InstrumentVoice? = nil
    ) {
        self.track = track
        self.voice = voice
        self.bar = bar
        self.step = step
        self.midiNote = midiNote
        self.velocity = velocity
        self.durationSteps = durationSteps
    }

    /// Stable canonical event order used by composition, remix and playback
    /// projections. Voice identity participates before pitch so two semantic
    /// sounds sharing a step never depend on insertion order.
    public static func canonicalOrder(_ lhs: MusicalEvent, _ rhs: MusicalEvent) -> Bool {
        if lhs.bar != rhs.bar { return lhs.bar < rhs.bar }
        if lhs.step != rhs.step { return lhs.step < rhs.step }
        if lhs.track != rhs.track { return lhs.track.rawValue < rhs.track.rawValue }
        if lhs.voice != rhs.voice { return (lhs.voice?.rawValue ?? "") < (rhs.voice?.rawValue ?? "") }
        if lhs.midiNote != rhs.midiNote { return lhs.midiNote < rhs.midiNote }
        if lhs.velocity != rhs.velocity { return lhs.velocity < rhs.velocity }
        return lhs.durationSteps < rhs.durationSteps
    }
}

public enum MusicalParameter: String, Codable, Sendable {
    case keysFilterOpenness
}

public struct MusicalAutomationEvent: Equatable, Codable, Sendable {
    public let track: InstrumentTrack
    public let bar: Int
    public let step: Int
    public let parameter: MusicalParameter
    /// Normalized value in 0...1. The audio renderer maps this to a safe DSP range.
    public let value: Double
}

public struct JamCommandEvent: Equatable, Sendable {
    public let command: ExpressionCommand
    public let bar: Int
    /// An authored gesture-response variation, not an expression confidence score.
    public let variation: Int
    public init(command: ExpressionCommand, bar: Int, variation: Int = 0) {
        self.command = command
        self.bar = bar
        self.variation = max(variation, 0) % 3
    }
}

public struct BodyDrivenMusicalProfile: Equatable, Sendable {
    /// Accepted and normalized SmartSpectra-derived controls. These values are
    /// intentionally musical, not medical: they describe how the current body
    /// session should shape the authored grammar.
    public let pulseEnergy: Double
    public let breathingEnergy: Double
    public let chestPosition: Double
    public let chestMotion: Double
    public let abdomenPosition: Double
    public let abdomenMotion: Double
    public let fingerprintSeed: UInt64

    public init(
        pulseEnergy: Double,
        breathingEnergy: Double,
        chestPosition: Double,
        chestMotion: Double,
        fingerprintSeed: UInt64,
        abdomenPosition: Double = 0.5,
        abdomenMotion: Double = 0
    ) {
        self.pulseEnergy = Self.clamp(pulseEnergy)
        self.breathingEnergy = Self.clamp(breathingEnergy)
        self.chestPosition = Self.clamp(chestPosition)
        self.chestMotion = Self.clamp(chestMotion)
        self.abdomenPosition = Self.clamp(abdomenPosition)
        self.abdomenMotion = Self.clamp(abdomenMotion)
        self.fingerprintSeed = fingerprintSeed
    }

    private static func clamp(_ value: Double) -> Double {
        guard value.isFinite else { return 0.5 }
        return min(max(value, 0), 1)
    }
}

/// Three authored Bass phrases; each keeps the current chord progression.
public enum BassArrangement: String, CaseIterable, Codable, Sendable, Hashable {
    case hold, groove, run

    public var title: String {
        switch self {
        case .hold: return "Hold"
        case .groove: return "Groove"
        case .run: return "Run"
        }
    }
}

public struct CompositionRequest: Equatable, Sendable {
    public let seed: UInt64
    public let bars: Int
    public let tempoBPM: Double
    public let influence: MusicalInfluence
    public let commands: [JamCommandEvent]
    public let bodyProfile: BodyDrivenMusicalProfile?
    public let bassArrangement: BassArrangement?

    public init(
        seed: UInt64,
        bars: Int = 8,
        tempoBPM: Double = 96,
        influence: MusicalInfluence,
        commands: [JamCommandEvent] = [],
        bodyProfile: BodyDrivenMusicalProfile? = nil,
        bassArrangement: BassArrangement? = nil
    ) {
        precondition(tempoBPM.isFinite && tempoBPM > 0)
        self.seed = seed
        self.bars = max(bars, 1)
        self.tempoBPM = tempoBPM
        self.influence = influence
        self.commands = commands
        self.bodyProfile = bodyProfile
        self.bassArrangement = bassArrangement
    }
}

public struct Composition: Equatable, Sendable {
    public static let stepsPerBar = 16

    public let seed: UInt64
    public let bars: Int
    public let tempoBPM: Double
    public let meterNumerator: Int
    public let meterDenominator: Int
    public let events: [MusicalEvent]
    public let automation: [MusicalAutomationEvent]

    public init(
        seed: UInt64,
        bars: Int,
        tempoBPM: Double,
        meterNumerator: Int,
        meterDenominator: Int,
        events: [MusicalEvent],
        automation: [MusicalAutomationEvent]
    ) {
        self.seed = seed
        self.bars = bars
        self.tempoBPM = tempoBPM
        self.meterNumerator = meterNumerator
        self.meterDenominator = meterDenominator
        self.events = events
        self.automation = automation
    }
}

public extension Composition {
    /// Rebase one real bar onto its own sample timeline for look-ahead rendering.
    func rebasedBar(at bar: Int) -> Composition {
        precondition((0..<bars).contains(bar))
        return Composition(
            seed: seed, bars: 1, tempoBPM: tempoBPM,
            meterNumerator: meterNumerator, meterDenominator: meterDenominator,
            events: events.filter { $0.bar == bar }.map {
                MusicalEvent(track: $0.track, bar: 0, step: $0.step,
                             midiNote: $0.midiNote, velocity: $0.velocity,
                             durationSteps: $0.durationSteps, voice: $0.voice)
            },
            automation: automation.filter { $0.bar == bar }.map {
                MusicalAutomationEvent(track: $0.track, bar: 0, step: $0.step,
                                       parameter: $0.parameter, value: $0.value)
            }
        )
    }

    /// Keep the heard bar's events, rather than substituting a later variant.
    func replacingBar(at bar: Int, with replacement: Composition) -> Composition {
        precondition((0..<bars).contains(bar) && replacement.bars == 1)
        let updatedEvents = events.filter { $0.bar != bar } + replacement.events.map {
            MusicalEvent(track: $0.track, bar: bar, step: $0.step,
                         midiNote: $0.midiNote, velocity: $0.velocity,
                         durationSteps: $0.durationSteps, voice: $0.voice)
        }
        let updatedAutomation = automation.filter { $0.bar != bar } + replacement.automation.map {
            MusicalAutomationEvent(track: $0.track, bar: bar, step: $0.step,
                                   parameter: $0.parameter, value: $0.value)
        }
        return Composition(seed: seed, bars: bars, tempoBPM: tempoBPM,
                           meterNumerator: meterNumerator, meterDenominator: meterDenominator,
                           events: updatedEvents.sorted(by: MusicalEvent.canonicalOrder),
                           automation: updatedAutomation.sorted { a, b in
                               if a.bar != b.bar { return a.bar < b.bar }
                               if a.step != b.step { return a.step < b.step }
                               return a.track.rawValue < b.track.rawValue
                           })
    }
}

/// First-pass authored Afro Groove grammar. The seed selects only among authored
/// alternatives; it never produces arbitrary pitches or unconstrained rhythms.
public struct AfroGrooveComposer: Sendable {
    public init() {}

    public func compose(_ request: CompositionRequest) -> Composition {
        let density = request.influence.grooveDensity ?? .steady
        let breath = request.influence.breathingExpression ?? 0.5
        let patternVariant = request.bodyProfile == nil
            ? Int(request.seed % 2)
            : Int(request.seed % 8)
        let commandsByBar = Dictionary(grouping: request.commands, by: \.bar)
        var events: [MusicalEvent] = []
        var automation: [MusicalAutomationEvent] = []

        for bar in 0..<request.bars {
            let barCommands = commandsByBar[bar, default: []]
            let commands = barCommands.map(\.command)
            events += percussionEvents(
                bar: bar,
                density: density,
                spark: commands.contains(.spark),
                variant: patternVariant,
                bodyProfile: request.bodyProfile
            )
            events += bassEvents(
                bar: bar,
                density: density,
                variant: patternVariant,
                bodyProfile: request.bodyProfile,
                arrangement: request.bassArrangement
            )
            events += keysEvents(
                bar: bar,
                lift: commands.contains(.lift),
                liftVariation: barCommands.first { $0.command == .lift }?.variation ?? 0,
                variant: patternVariant,
                breathingExpression: breath,
                bodyProfile: request.bodyProfile
            )
            automation.append(.init(track: .keys, bar: bar, step: 0,
                                     parameter: .keysFilterOpenness, value: min(max(breath, 0), 1)))
        }

        events.sort(by: MusicalEvent.canonicalOrder)
        automation.sort {
            if $0.bar != $1.bar { return $0.bar < $1.bar }
            return $0.step < $1.step
        }

        return Composition(seed: request.seed, bars: request.bars, tempoBPM: request.tempoBPM,
                           meterNumerator: 4, meterDenominator: 4,
                           events: events, automation: automation)
    }

    private func percussionEvents(
        bar: Int,
        density: GrooveDensity,
        spark: Bool,
        variant: Int,
        bodyProfile: BodyDrivenMusicalProfile?
    ) -> [MusicalEvent] {
        var result: [MusicalEvent] = []
        let phraseBar = bar % 4
        var kickSteps: [Int]
        if variant == 0 {
            switch phraseBar {
            case 0: kickSteps = [0, 8]
            case 1: kickSteps = [0, 7, 10]
            case 2: kickSteps = [0, 8, 11]
            default: kickSteps = [0, 6, 8, 14]
            }
        } else {
            switch phraseBar {
            case 0: kickSteps = [0, 7, 8]
            case 1: kickSteps = [0, 6, 10]
            case 2: kickSteps = [0, 8, 14]
            default: kickSteps = [0, 5, 8, 13]
            }
        }

        // Live pulse density must differ in more than the hat layer.
        // Keep the downbeat, breathe in Light, add a syncopated pickup in Full.
        switch density {
        case .sparse:
            kickSteps = Array(kickSteps.prefix(2))
        case .steady:
            break
        case .driving:
            kickSteps.append(phraseBar.isMultiple(of: 2) ? 12 : 15)
        }

        if let bodyProfile {
            // In sensing mode the accepted pulse changes the actual kick
            // syncopation, not just the number of hats. Small physiological
            // differences therefore create a different rhythmic identity.
            let rotation = Int((bodyProfile.pulseEnergy * 3).rounded())
            if rotation > 0 {
                kickSteps = kickSteps.map { step in
                    step == 0 ? 0 : (step + rotation) % Composition.stepsPerBar
                }
            }
            if bodyProfile.chestMotion > 0.7, phraseBar == 3 {
                kickSteps.append(15)
            }
        }

        var clapSteps = [4, 12] // preserve the backbeat
        if phraseBar == 3 && density != .sparse { clapSteps.append(15) }
        if phraseBar == 1 && density == .driving { clapSteps.append(15) }
        let hatSteps: [Int]
        switch density {
        case .sparse:
            hatSteps = phraseBar.isMultiple(of: 2) ? [2, 6, 10, 14] : [2, 7, 10, 15]
        case .steady:
            hatSteps = phraseBar.isMultiple(of: 2)
                ? [2, 3, 6, 10, 11, 14]
                : [2, 6, 7, 10, 14, 15]
        case .driving:
            hatSteps = phraseBar == 3
                ? [1, 2, 3, 5, 6, 7, 9, 10, 11, 13, 14, 15]
                : [2, 3, 4, 6, 7, 10, 11, 12, 14, 15]
        }

        // Full includes actual open hats; a Spark keeps its four-hit fill.
        let openHatSteps: [Int]
        if spark {
            openHatSteps = [12, 13, 14, 15]
        } else {
            switch density {
            case .sparse: openHatSteps = []
            case .steady: openHatSteps = phraseBar == 3 ? [14] : []
            case .driving: openHatSteps = phraseBar.isMultiple(of: 2) ? [6, 14] : [7, 15]
            }
        }

        let bodyKickVelocity = bodyProfile.map { profile in
            90 + Int((profile.pulseEnergy * 28).rounded())
        } ?? 105
        let bodyHatVelocity = bodyProfile.map { profile in
            42 + Int((profile.chestMotion * 26).rounded())
        } ?? 50

        for step in Array(Set(kickSteps)).sorted() {
            result.append(.init(
                track: .percussion, bar: bar, step: step, midiNote: 36,
                velocity: bodyKickVelocity, voice: .kick
            ))
        }
        for step in clapSteps {
            result.append(.init(
                track: .percussion, bar: bar, step: step, midiNote: 39,
                velocity: step == 15 ? 66 : (density == .driving ? 96 : 88), voice: .clap
            ))
        }
        for step in hatSteps where !openHatSteps.contains(step) {
            result.append(.init(
                track: .percussion, bar: bar, step: step, midiNote: 42,
                velocity: bodyHatVelocity, voice: .closedHat
            ))
        }

        // Afro Groove's shaker is an independent voice, not a timbre hidden
        // inside the closed-hat event. It fills the offbeat space differently
        // at each density while keeping the kick/clap grammar intact.
        let shakerSteps: [Int]
        switch density {
        case .sparse:
            shakerSteps = phraseBar.isMultiple(of: 2) ? [7, 15] : [3, 11]
        case .steady:
            shakerSteps = phraseBar.isMultiple(of: 2) ? [3, 7, 11, 15] : [1, 5, 9, 13]
        case .driving:
            shakerSteps = [1, 3, 5, 7, 9, 11, 13, 15]
        }
        for step in shakerSteps {
            result.append(.init(
                track: .percussion, bar: bar, step: step, midiNote: 70,
                velocity: bodyProfile.map { 28 + Int($0.chestMotion * 18) } ?? 34,
                voice: .shaker
            ))
        }

        // A small hand-percussion response makes the four-bar phrase turn
        // audible without turning every bar into a fill.
        if phraseBar == 1 || phraseBar == 3 {
            let isHigh = phraseBar == 3
            result.append(.init(
                track: .percussion, bar: bar, step: isHigh ? 14 : 6,
                midiNote: isHigh ? 62 : 60,
                velocity: isHigh ? 48 : 44,
                voice: isHigh ? .congaHigh : .congaLow
            ))
        }

        for step in openHatSteps {
            result.append(.init(
                track: .percussion, bar: bar, step: step, midiNote: 46,
                velocity: spark ? 76 : 64, voice: .openHat
            ))
        }
        return result
    }

    private func bassEvents(
        bar: Int,
        density: GrooveDensity,
        variant: Int,
        bodyProfile: BodyDrivenMusicalProfile?,
        arrangement: BassArrangement?
    ) -> [MusicalEvent] {
        // A-minor-centred prototype progression: Am7, Fmaj7, Cmaj7, G6.
        let roots = [45, 41, 48, 43]
        let root = roots[bar % roots.count]
        let phraseBar = bar % 4
        var steps: [Int]
        switch phraseBar {
        case 0: steps = [0, 8]
        case 1: steps = [0, 6, 10]
        case 2: steps = [0, 8, 14]
        default: steps = [0, 7, 12]
        }
        if let arrangement {
            switch arrangement {
            case .hold:
                steps = phraseBar == 3 ? [0, 12] : [0, 8]
            case .groove:
                if variant.isMultiple(of: 2) == false { steps.append(15) }
            case .run:
                steps = phraseBar.isMultiple(of: 2)
                    ? [0, 3, 7, 10, 14] : [0, 5, 8, 11, 15]
            }
        } else {
            // Preserve legacy behavior for callers without an explicit phrase.
            if density == .driving { steps += [6, 14] }
            if density == .sparse { steps = phraseBar == 3 ? [0, 12] : [0] }
            if variant == 1 && density != .sparse { steps.append(15) }
        }
        if let bodyProfile, arrangement != .hold {
            let shift = Int((bodyProfile.pulseEnergy * 2).rounded())
            if shift > 0 {
                steps = steps.map { step in step == 0 ? 0 : (step + shift) % Composition.stepsPerBar }
            }
            if bodyProfile.breathingEnergy > 0.68, phraseBar.isMultiple(of: 2) {
                steps.append(12)
            }
            // Lower-abdominal movement shapes the low-end without inventing a
            // medical meaning for the waveform. Higher accepted motion adds
            // one authored syncopation; position changes note length.
            if bodyProfile.abdomenMotion > 0.66, phraseBar == 1 || phraseBar == 3 {
                steps.append(14)
            }
        }
        let bodyVelocity = bodyProfile.map {
            min(max(64 + Int(($0.pulseEnergy * 18).rounded())
                + Int(($0.abdomenMotion * 18).rounded()), 58), 104)
        } ?? 82
        let bodyDuration = bodyProfile.map {
            $0.abdomenPosition > 0.66 ? 3 : ($0.abdomenPosition < 0.28 ? 1 : 2)
        } ?? 2
        return Array(Set(steps)).sorted().enumerated().map { index, step in
            // Roots/fifths/octaves are chord-safe across the entire progression.
            let note: Int
            let duration: Int
            let velocity: Int
            switch arrangement {
            case .some(.hold):
                note = root
                duration = 6
                velocity = max(bodyVelocity - 8, 50)
            case .some(.groove):
                note = step >= 12 && phraseBar.isMultiple(of: 2) == false ? root + 7 : root
                duration = bodyDuration
                velocity = bodyVelocity
            case .some(.run):
                note = index == 0 ? root : (index.isMultiple(of: 3) ? root + 12 : root + 7)
                duration = 1
                velocity = index.isMultiple(of: 2) ? bodyVelocity : max(bodyVelocity - 10, 50)
            case .none:
                note = root
                duration = bodyDuration
                velocity = bodyVelocity
            }
            return .init(
                track: .bass, bar: bar, step: step, midiNote: note,
                velocity: velocity, durationSteps: arrangement == nil ? duration : min(duration, Composition.stepsPerBar - step), voice: bodyProfile.map { profile in
                    profile.abdomenMotion > 0.55 ? .bassSynth
                        : (profile.abdomenPosition < 0.32 ? .bassSub : .bassFoundation)
                } ?? .bassFoundation
            )
        }
    }

    private func keysEvents(
        bar: Int,
        lift: Bool,
        liftVariation: Int,
        variant: Int,
        breathingExpression: Double,
        bodyProfile: BodyDrivenMusicalProfile?
    ) -> [MusicalEvent] {
        // Notes stay inside the authored A-minor pentatonic vocabulary. Breath
        // selects one of three real arrangements instead of only changing gain:
        // Soft = fewer, longer notes; Open = the base four-note phrase;
        // Lifted = a denser six-note phrase with a higher contour.
        let phraseA: [Int]
        let phraseB: [Int]
        let liftPhrase: [Int]
        if let bodyProfile {
            let motifs: [[Int]] = [
                [69, 72, 74, 76],
                [69, 74, 76, 72],
                [72, 76, 79, 74],
                [74, 72, 69, 76],
                [76, 74, 79, 72],
                [72, 79, 76, 74],
                [69, 76, 72, 79],
                [74, 79, 72, 76]
            ]
            let breathOffset = Int((bodyProfile.breathingEnergy * 5).rounded())
            let chestOffset = Int((bodyProfile.chestPosition * 3).rounded())
            let motifIndex = (variant + breathOffset + chestOffset) % motifs.count
            let responseIndex = (motifIndex + 3 + Int((bodyProfile.chestMotion * 2).rounded())) % motifs.count
            let registerShift = bodyProfile.breathingEnergy > 0.72
                ? 12
                : (bodyProfile.breathingEnergy < 0.28 ? -12 : 0)
            phraseA = motifs[motifIndex].map { $0 + registerShift }
            phraseB = motifs[responseIndex].reversed().map { $0 + registerShift }
            let liftRoot = phraseA[0]
            liftPhrase = [liftRoot, phraseA[1], phraseA[2], phraseA[3], liftRoot + 12, phraseA[2]]
        } else {
            phraseA = variant == 0 ? [69, 74, 72, 76] : [72, 76, 74, 79]
            phraseB = variant == 0 ? [76, 72, 74, 69] : [79, 74, 76, 72]
            liftPhrase = [72, 74, 76, 79, 81, 79]
        }

        if lift {
            // Each freshly rearmed smile answers with a different contour in
            // the same harmonic vocabulary. A held smile does not retrigger.
            let notes: [Int]
            switch liftVariation {
            case 1: notes = [liftPhrase[0], liftPhrase[2], liftPhrase[1], liftPhrase[3], liftPhrase[4], liftPhrase[1]]
            case 2: notes = [liftPhrase[0], liftPhrase[3], liftPhrase[2], liftPhrase[1], liftPhrase[4], liftPhrase[3]]
            default: notes = liftPhrase
            }
            return zip([0, 3, 6, 8, 11, 14], notes).map { step, note in
                .init(
                    track: .keys,
                    bar: bar,
                    step: step,
                    midiNote: min(max(note, 0), 127),
                    velocity: bodyProfile.map { 74 + Int(($0.breathingEnergy * 20).rounded()) } ?? 82,
                    durationSteps: 2,
                    voice: .keysLead
                )
            }
        }

        let normalizedBreath = min(max(breathingExpression, 0), 1)
        let phrase = bar.isMultiple(of: 2) ? phraseA : phraseB
        let steps: [Int]
        let notes: [Int]
        let velocity: Int
        let duration: Int

        switch normalizedBreath {
        case ..<0.34:
            steps = bar.isMultiple(of: 2) ? [0, 8, 12] : [2, 10, 14]
            notes = [phrase[0], phrase[2], phrase[3]]
            velocity = 56
            duration = 4
        case ..<0.67:
            steps = bar.isMultiple(of: 2) ? [0, 4, 8, 12] : [2, 6, 10, 14]
            notes = phrase
            velocity = 68
            duration = 3
        default:
            steps = [0, 3, 6, 8, 11, 14]
            if bodyProfile != nil {
                // Let the fuller arrangement retain the user's accepted motif
                // and register rather than replacing it with a generic phrase.
                notes = [phrase[0], phrase[1], phrase[2], phrase[3], phrase[0] + 12, phrase[2]]
            } else if variant == 0 {
                notes = bar.isMultiple(of: 2)
                    ? [69, 72, 74, 76, 79, 81]
                    : [76, 79, 81, 79, 76, 74]
            } else {
                notes = bar.isMultiple(of: 2)
                    ? [72, 74, 76, 79, 81, 84]
                    : [79, 81, 84, 81, 79, 76]
            }
            velocity = 76
            duration = 2
        }

        let shapedVelocity = bodyProfile.map { profile in
            min(max(velocity + Int((profile.chestMotion - 0.5) * 24)
                + Int(((profile.breathingEnergy - 0.5) * 32).rounded()), 42), 110)
        } ?? velocity
        let shapedDuration = bodyProfile.map { profile in
            profile.chestPosition > 0.7 ? max(duration - 1, 1) : duration
        } ?? duration

        return zip(steps, notes).map { step, note in
            .init(
                track: .keys,
                bar: bar,
                step: step,
                midiNote: min(max(note, 0), 127),
                velocity: shapedVelocity,
                durationSteps: shapedDuration,
                voice: bodyProfile.map { profile in
                    profile.chestMotion > 0.55 || profile.breathingEnergy > 0.70 ? .keysPluck
                        : (profile.breathingEnergy < 0.30 ? .keysPad : .keysLead)
                } ?? .keysLead
            )
        }
    }
}
