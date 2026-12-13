import Foundation
import LoopLabCore

enum SavedLoopRemixBuilderError: Error, Equatable {
    case unchanged
    case sourceIdentityCollision
}

struct SavedLoopRemixBuilder {
    private let remixer = CompositionRemixer()

    func makeRemix(
        source: SavedLoopRecord,
        remixID: UUID,
        feel: GrooveRemixFeel,
        createdAt: Date
    ) throws -> SavedLoopRecord {
        guard feel != .original else {
            throw SavedLoopRemixBuilderError.unchanged
        }
        guard remixID != source.id else {
            throw SavedLoopRemixBuilderError.sourceIdentityCollision
        }

        return SavedLoopRecord(
            id: remixID,
            title: remixTitle(from: source.title),
            selectedKit: source.selectedKit,
            composition: remixer.remix(source.composition, feel: feel),
            createdAt: createdAt,
            savedAt: createdAt
        )
    }

    private func remixTitle(from sourceTitle: String) -> String {
        sourceTitle.hasSuffix(" Remix")
            ? sourceTitle
            : "\(sourceTitle) Remix"
    }
}
