import Foundation
import Observation
import LoopLabCore

@MainActor
@Observable
final class SoundKitPreviewController {
    enum State: Equatable {
        case idle
        case preparing(InstrumentTrack)
        case playing(InstrumentTrack)
        case failed(InstrumentTrack)
    }

    private(set) var state: State = .idle

    @ObservationIgnored private var playback: (any LoopAudioPlayback)?
    @ObservationIgnored private var previewTask: Task<Void, Never>?
    @ObservationIgnored private var generation = UUID()

    private let previewDuration: Duration

    init(
        playback: (any LoopAudioPlayback)? = nil,
        previewDuration: Duration = .milliseconds(2_500)
    ) {
        self.playback = playback
        self.previewDuration = previewDuration
        playback?.onPlaybackInterrupted = { [weak self] in
            self?.stop()
        }
    }

    func togglePreview(_ track: InstrumentTrack) async {
        switch state {
        case .preparing(let activeTrack) where activeTrack == track:
            stop()
            return
        case .playing(let activeTrack) where activeTrack == track:
            stop()
            return
        default:
            break
        }

        stop()
        let requestID = UUID()
        generation = requestID
        state = .preparing(track)
        let composition = makePreviewComposition()

        do {
            let audio = playbackService
            try await audio.prepare(composition)
            guard generation == requestID else { return }

            try audio.playPreview(track)
            guard generation == requestID else {
                audio.stop()
                return
            }

            state = .playing(track)
            let duration = previewDuration
            previewTask = Task { [weak self] in
                try? await Task.sleep(for: duration)
                guard !Task.isCancelled,
                      let self,
                      self.generation == requestID else {
                    return
                }
                self.playback?.stop()
                self.state = .idle
                self.previewTask = nil
            }
        } catch is CancellationError {
            guard generation == requestID else { return }
            state = .idle
        } catch {
            guard generation == requestID else { return }
            playback?.stop()
            state = .failed(track)
        }
    }

    func stop() {
        generation = UUID()
        previewTask?.cancel()
        previewTask = nil
        playback?.stop()
        state = .idle
    }

    func shutdown() {
        stop()
        playback?.shutdown()
        playback = nil
    }

    private var playbackService: any LoopAudioPlayback {
        if let playback { return playback }
        let engine = LoopAudioEngine()
        engine.onPlaybackInterrupted = { [weak self] in self?.stop() }
        playback = engine
        return engine
    }

    private func makePreviewComposition() -> Composition {
        AfroGrooveComposer().compose(
            CompositionRequest(
                seed: 0,
                bars: 1,
                tempoBPM: 96,
                influence: MusicalInfluence(
                    grooveDensity: .steady,
                    breathingExpression: 0.5
                )
            )
        )
    }
}
