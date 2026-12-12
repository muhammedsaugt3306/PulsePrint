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
        case interrupted(InstrumentTrack)
        case failed(InstrumentTrack)
    }

    private(set) var state: State = .idle

    @ObservationIgnored private var playback: (any LoopAudioPlayback)?
    @ObservationIgnored private let ownsPlayback: Bool
    @ObservationIgnored private var generation = UUID()

    init(playback: (any LoopAudioPlayback)? = nil) {
        self.playback = playback
        ownsPlayback = playback == nil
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
            audio.onPlaybackInterrupted = { [weak self] in
                self?.handlePlaybackInterruption()
            }
            try await audio.prepare(composition)
            guard !Task.isCancelled, generation == requestID else { return }

            try await audio.playPreview(track, onCompletion: { [weak self] in
                guard let self, generation == requestID else { return }
                state = .idle
            })

            guard generation == requestID else {
                audio.stop()
                return
            }

            state = .playing(track)
        } catch is CancellationError {
            guard generation == requestID else { return }
            playback?.stop()
            state = .idle
        } catch {
            guard generation == requestID else { return }
            playback?.stop()
            state = .failed(track)
        }
    }

    func stop() {
        generation = UUID()
        playback?.stop()
        state = .idle
    }

    func shutdown() {
        stop()
        if ownsPlayback {
            playback?.shutdown()
            playback = nil
        }
    }

    var statusMessage: String? {
        switch state {
        case .interrupted:
            return "Preview stopped after an audio interruption. Tap Preview to hear it again."
        case .failed:
            return "That preview couldn't start. Tap Retry to try again."
        default:
            return nil
        }
    }

    private var playbackService: any LoopAudioPlayback {
        if let playback { return playback }
        let engine = LoopAudioEngine()
        playback = engine
        return engine
    }

    private func handlePlaybackInterruption() {
        let interruptedTrack: InstrumentTrack
        switch state {
        case .preparing(let track), .playing(let track):
            interruptedTrack = track
        default:
            return
        }

        generation = UUID()
        state = .interrupted(interruptedTrack)
        playback?.stop()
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
