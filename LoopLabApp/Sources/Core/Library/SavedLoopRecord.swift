import Foundation
import LoopLabCore

struct SavedLoopRecord: Identifiable, Equatable, Sendable {
    let id: UUID
    let title: String
    let selectedKit: SoundKit
    let composition: Composition
    let createdAt: Date
    let savedAt: Date

    /// Stable, non-biometric naming. Independent from the sound kit and seed.
    static func generatedTitle(for id: UUID, avoiding existingTitles: Set<String> = []) -> String {
        let first = ["Amber", "Blue", "Copper", "Dawn", "Golden", "Indigo", "Jade", "Lunar",
                     "Midnight", "Neon", "Ocean", "Pearl", "Silver", "Solar", "Velvet", "Wild"]
        let second = ["Afterglow", "Breeze", "Current", "Drift", "Echo", "Flow", "Harbor", "Horizon",
                      "Journey", "Motion", "Pulse", "Ripple", "Sky", "Tide", "Wave", "Wind"]
        let ending = ["Arc", "Beat", "Bloom", "Chord", "Dance", "Glow", "Groove", "Light",
                      "Loop", "Mix", "Note", "Rhythm", "Riff", "Rush", "Shimmer", "Verse"]
        // FNV-1a over the canonical UUID text; unlike Swift Hasher, stable across launches.
        let hash = id.uuidString.utf8.reduce(UInt64(14695981039346656037)) {
            ($0 ^ UInt64($1)) &* 1099511628211
        }
        let base = "\(first[Int(hash & 15)]) \(second[Int((hash >> 4) & 15)]) \(ending[Int((hash >> 8) & 15)])"
        var candidate = base
        var suffix = 2
        while existingTitles.contains(candidate) {
            candidate = "\(base) \(suffix)"
            suffix += 1
        }
        return candidate
    }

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
