import Foundation
import LoopLabCore

/// Three authored starting characters inside the Afro Groove kit.
///
/// A profile changes the whole jam coherently: tempo, tonal centre and authored
/// pattern seed stay synchronized across Drums, Bass and Keys. Live sensing can
/// still change the arrangement after playback starts.
enum AfroGrooveProfile: String, CaseIterable, Equatable, Sendable, Identifiable {
    case chill
    case bounce
    case drive

    var id: String { rawValue }

    var title: String {
        switch self {
        case .chill: return "Chill"
        case .bounce: return "Bounce"
        case .drive: return "Drive"
        }
    }

    var subtitle: String {
        "\(Int(tempoBPM)) BPM · \(keyName)"
    }

    var tempoBPM: Double {
        switch self {
        case .chill: return 90
        case .bounce: return 96
        case .drive: return 108
        }
    }

    var keyName: String {
        switch self {
        case .chill: return "A minor"
        case .bounce: return "C minor"
        case .drive: return "D minor"
        }
    }

    var startingDensity: GrooveDensity {
        switch self {
        case .chill: return .sparse
        case .bounce: return .steady
        case .drive: return .driving
        }
    }

    private var transposition: Int {
        switch self {
        case .chill: return 0
        case .bounce: return 3
        case .drive: return 5
        }
    }

    private var seedSalt: UInt64 {
        switch self {
        case .chill: return 0x1047
        case .bounce: return 0xB011CE
        case .drive: return 0xD21FE
        }
    }

    func makeComposition(
        seed: UInt64,
        bars: Int,
        density: GrooveDensity? = nil,
        breathingExpression: Double = 0.5,
        bodyProfile: BodyDrivenMusicalProfile? = nil,
        bassArrangement: BassArrangement? = nil,
        commands: [JamCommandEvent] = []
    ) -> Composition {
        makeResolvedComposition(
            seed: seed ^ seedSalt,
            bars: bars,
            density: density ?? startingDensity,
            breathingExpression: breathingExpression,
            bodyProfile: bodyProfile,
            bassArrangement: bassArrangement,
            commands: commands
        )
    }

    /// A variant's stored seed is already salted. Do not re-salt it or drop
    /// the selected key when preparing/merging a live replacement phrase.
    func makeResolvedComposition(
        seed: UInt64,
        bars: Int,
        density: GrooveDensity,
        breathingExpression: Double,
        bodyProfile: BodyDrivenMusicalProfile?,
        bassArrangement: BassArrangement? = nil,
        commands: [JamCommandEvent] = []
    ) -> Composition {
        let source = AfroGrooveComposer().compose(
            CompositionRequest(
                seed: seed,
                bars: bars,
                tempoBPM: tempoBPM,
                influence: MusicalInfluence(
                    grooveDensity: density,
                    breathingExpression: breathingExpression
                ),
                commands: commands,
                bodyProfile: bodyProfile,
                bassArrangement: bassArrangement
            )
        )

        guard transposition != 0 else { return source }

        let events = source.events.map { event in
            MusicalEvent(
                track: event.track,
                bar: event.bar,
                step: event.step,
                midiNote: event.track == .percussion
                    ? event.midiNote
                    : min(max(event.midiNote + transposition, 0), 127),
                velocity: event.velocity,
                durationSteps: event.durationSteps,
                voice: event.voice
            )
        }

        return Composition(
            seed: source.seed,
            bars: source.bars,
            tempoBPM: source.tempoBPM,
            meterNumerator: source.meterNumerator,
            meterDenominator: source.meterDenominator,
            events: events,
            automation: source.automation
        )
    }
}
