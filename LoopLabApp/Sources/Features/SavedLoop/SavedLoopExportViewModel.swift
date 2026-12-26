import Foundation
import Observation

struct SavedLoopExportFile: Identifiable, Equatable {
    let url: URL

    var id: String {
        url.absoluteString
    }
}

@MainActor
@Observable
final class SavedLoopExportViewModel {
    enum State: Equatable {
        case idle
        case preparing
        case readyToShare
        case failed
    }

    private(set) var state: State = .idle
    private(set) var errorMessage: String?
    private(set) var shareFile: SavedLoopExportFile?

    private let exporter: any SavedLoopAudioExporting
    private var generation = 0
    private var exportTask: Task<Void, Never>?

    init(exporter: any SavedLoopAudioExporting) {
        self.exporter = exporter
    }

    func export(record: SavedLoopRecord) {
        guard state != .preparing, state != .readyToShare, shareFile == nil else {
            return
        }

        generation += 1
        let requestGeneration = generation
        state = .preparing
        errorMessage = nil

        let exporter = self.exporter
        exportTask = Task { [weak self] in
            do {
                let url = try await exporter.export(record: record)
                guard let self,
                      self.generation == requestGeneration,
                      !Task.isCancelled else {
                    await exporter.removeExport(at: url)
                    return
                }

                self.shareFile = SavedLoopExportFile(url: url)
                self.state = .readyToShare
                self.exportTask = nil
            } catch is CancellationError {
                guard let self, self.generation == requestGeneration else { return }
                self.state = .idle
                self.exportTask = nil
            } catch {
                guard let self,
                      self.generation == requestGeneration,
                      !Task.isCancelled else {
                    return
                }
                self.state = .failed
                self.errorMessage = "This loop couldn't be exported. Try again."
                self.exportTask = nil
            }
        }
    }

    func cancelPendingExport() {
        guard state == .preparing else { return }
        generation += 1
        exportTask?.cancel()
        exportTask = nil
        state = .idle
        errorMessage = nil
    }

    func finishSharing() {
        guard let shareFile else { return }
        self.shareFile = nil
        state = .idle
        errorMessage = nil

        let exporter = self.exporter
        Task {
            await exporter.removeExport(at: shareFile.url)
        }
    }
}
