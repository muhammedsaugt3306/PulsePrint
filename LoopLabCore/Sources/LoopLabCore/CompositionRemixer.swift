import Foundation

public enum GrooveRemixFeel: String, Codable, Sendable, CaseIterable {
    case lighter
    case original
    case fuller
}

/// Deterministic, authored remix transform for the first V1 editing slice.
///
/// The transform deliberately leaves melodic events and automation untouched.
/// It only changes supportive percussion/bass density using the same safe event
/// vocabulary already rendered by Afro Groove.
public struct CompositionRemixer: Sendable {
    public init() {}

    public func remix(
        _ composition: Composition,
        feel: GrooveRemixFeel
    ) -> Composition {
        switch feel {
        case .original:
            return composition
        case .lighter:
            return lighter(composition)
        case .fuller:
            return fuller(composition)
        }
    }

    private func lighter(_ composition: Composition) -> Composition {
        let retained = composition.events.filter { event in
            switch event.track {
            case .keys:
                return true

            case .percussion:
                // Preserve kick, clap and signal-driven open-hat/Spark events.
                // Thin only the closed-hat support layer.
                guard event.midiNote == 42 else { return true }
                return [2, 6, 10, 14].contains(event.step)

            case .bass:
                // Keep one chord-safe root anchor per bar. The existing event
                // already carries the correct authored note for that bar.
                let firstStep = composition.events
                    .filter { $0.track == .bass && $0.bar == event.bar }
                    .map(\.step)
                    .min()
                return event.step == firstStep
            }
        }

        return replacingEvents(in: composition, with: retained)
    }

    private func fuller(_ composition: Composition) -> Composition {
        var events = composition.events

        for bar in 0..<composition.bars {
            addClosedHatsIfNeeded(bar: bar, to: &events)
            addBassSupportIfNeeded(bar: bar, to: &events)
        }

        return replacingEvents(in: composition, with: events)
    }

    private func addClosedHatsIfNeeded(
        bar: Int,
        to events: inout [MusicalEvent]
    ) {
        for step in [2, 3, 6, 7, 10, 11, 14, 15] {
            let alreadyPresent = events.contains {
                $0.track == .percussion
                    && $0.bar == bar
                    && $0.step == step
                    && $0.midiNote == 42
            }
            guard !alreadyPresent else { continue }

            events.append(
                MusicalEvent(
                    track: .percussion,
                    bar: bar,
                    step: step,
                    midiNote: 42,
                    velocity: 50,
                    voice: .closedHat
                )
            )
        }
    }

    private func addBassSupportIfNeeded(
        bar: Int,
        to events: inout [MusicalEvent]
    ) {
        let authoredBass = events
            .filter { $0.track == .bass && $0.bar == bar }
            .sorted(by: eventOrdering)

        guard let authoredRoot = authoredBass.first else {
            return
        }

        for step in [6, 14] {
            let alreadyPresent = events.contains {
                $0.track == .bass
                    && $0.bar == bar
                    && $0.step == step
            }
            guard !alreadyPresent else { continue }

            events.append(
                MusicalEvent(
                    track: .bass,
                    bar: bar,
                    step: step,
                    midiNote: authoredRoot.midiNote,
                    velocity: min(authoredRoot.velocity, 78),
                    durationSteps: authoredRoot.durationSteps,
                    voice: .bassFoundation
                )
            )
        }
    }

    private func replacingEvents(
        in composition: Composition,
        with events: [MusicalEvent]
    ) -> Composition {
        Composition(
            seed: composition.seed,
            bars: composition.bars,
            tempoBPM: composition.tempoBPM,
            meterNumerator: composition.meterNumerator,
            meterDenominator: composition.meterDenominator,
            events: events.sorted(by: eventOrdering),
            automation: composition.automation
        )
    }

    private func eventOrdering(
        _ lhs: MusicalEvent,
        _ rhs: MusicalEvent
    ) -> Bool {
        if lhs.bar != rhs.bar { return lhs.bar < rhs.bar }
        if lhs.step != rhs.step { return lhs.step < rhs.step }
        if lhs.track != rhs.track { return lhs.track.rawValue < rhs.track.rawValue }
        if lhs.voice != rhs.voice { return (lhs.voice?.rawValue ?? "") < (rhs.voice?.rawValue ?? "") }
        if lhs.midiNote != rhs.midiNote { return lhs.midiNote < rhs.midiNote }
        if lhs.velocity != rhs.velocity { return lhs.velocity < rhs.velocity }
        return lhs.durationSteps < rhs.durationSteps
    }
}
