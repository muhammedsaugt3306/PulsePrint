import Foundation
import LoopLabCore

struct SavedLoopRecord: Identifiable, Equatable, Sendable {
    let id: UUID
    let title: String
    let selectedKit: SoundKit
    let composition: Composition
    let createdAt: Date
    let savedAt: Date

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

    var summary: LoopSummary {
        LoopSummary(
            id: id,
            title: title,
            kitName: selectedKit.rawValue,
            duration: durationSeconds,
            createdAt: createdAt
        )
    }
}
