import Foundation
import Observation
import LoopLabCore

struct FinishedJamSnapshot: Identifiable, Equatable, Sendable {
    let id: UUID
    let sessionID: UUID
    let selectedKit: SoundKit
    let composition: Composition
    let mode: LiveJamMode
    let sessionCreatedAt: Date
    let finishedAt: Date

    var durationSeconds: TimeInterval {
        guard composition.tempoBPM.isFinite,
              composition.tempoBPM > 0,
              composition.meterNumerator > 0,
              composition.meterDenominator > 0 else {
            return 0
        }

        let quarterNoteBeatsPerBar = Double(composition.meterNumerator)
            * (4.0 / Double(composition.meterDenominator))
        return Double(composition.bars)
            * quarterNoteBeatsPerBar
            * (60.0 / composition.tempoBPM)
    }

    func steps(for track: InstrumentTrack, bar: Int) -> [Int] {
        Array(
            Set(
                composition.events
                    .filter { $0.track == track && $0.bar == bar }
                    .map(\.step)
            )
        )
        .sorted()
    }
}

@MainActor
@Observable
final class JamResultStore {
    private var results: [UUID: FinishedJamSnapshot] = [:]

    func store(_ snapshot: FinishedJamSnapshot) {
        results[snapshot.id] = snapshot
    }

    func result(id: UUID) -> FinishedJamSnapshot? {
        results[id]
    }

    func discard(id: UUID) {
        results[id] = nil
    }
}
