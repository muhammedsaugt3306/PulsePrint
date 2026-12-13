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

enum JamResultSaveState: Equatable, Sendable {
    case notSaved
    case saving
    case saved(loopID: UUID)
    case failed
}

@MainActor
@Observable
final class JamResultStore {
    private var results: [UUID: FinishedJamSnapshot] = [:]
    private var saveStates: [UUID: JamResultSaveState] = [:]

    func store(_ snapshot: FinishedJamSnapshot) {
        results[snapshot.id] = snapshot
        saveStates[snapshot.id] = .notSaved
    }

    func result(id: UUID) -> FinishedJamSnapshot? {
        results[id]
    }

    func saveState(id: UUID) -> JamResultSaveState? {
        saveStates[id]
    }

    @discardableResult
    func beginSaving(id: UUID) -> Bool {
        guard results[id] != nil else {
            return false
        }

        switch saveStates[id] ?? .notSaved {
        case .notSaved, .failed:
            saveStates[id] = .saving
            return true
        case .saving, .saved:
            return false
        }
    }

    @discardableResult
    func markSaved(resultID: UUID, loopID: UUID) -> Bool {
        guard results[resultID] != nil,
              saveStates[resultID] == .saving else {
            return false
        }

        saveStates[resultID] = .saved(loopID: loopID)
        return true
    }

    @discardableResult
    func markSaveFailed(resultID: UUID) -> Bool {
        guard results[resultID] != nil,
              saveStates[resultID] == .saving else {
            return false
        }

        saveStates[resultID] = .failed
        return true
    }

    func discard(id: UUID) {
        results[id] = nil
        saveStates[id] = nil
    }
}
