import Foundation
import LoopLabCore
import Observation

@MainActor
@Observable
final class SavedLoopReplayController {
    enum State: Equatable {
        case idle
        case preparing
        case playing
        case paused
        case interrupted
        case failed
    }

    private(set) var state: State = .idle
    private(set) var activeLoopID: UUID?
    private(set) var activeComposition: Composition?
    private(set) var lastFailureMessage: String?

    @ObservationIgnored private var playback: (any LoopFullAudioPlayback)?
    @ObservationIgnored private let ownsPlayback: Bool
    @ObservationIgnored private var generation = UUID()

    init(playback: (any LoopFullAudioPlayback)? = nil) {
        self.playback = playback
        ownsPlayback = playback == nil
    }

    func start(record: SavedLoopRecord) async {
        if activeLoopID == record.id,
           state == .playing || state == .preparing {
            return
        }

        stop()

        let requestID = UUID()
        generation = requestID
        activeLoopID = record.id
        activeComposition = record.composition
        state = .preparing
        lastFailureMessage = nil

        do {
            let audio = playbackService
            audio.onPlaybackInterrupted = { [weak self] in
                self?.handleInterruption()
            }

            try await audio.prepare(record.composition)
            guard generation == requestID else { return }

            try await audio.play()
            guard generation == requestID else {
                audio.stop()
                return
            }

            state = .playing
        } catch is CancellationError {
            guard generation == requestID else { return }
            playback?.stop()
            state = .idle
        } catch {
            guard generation == requestID else { return }
            playback?.stop()
            state = .failed
            lastFailureMessage = "This loop couldn't play. Try again."
        }
    }

    func pause() {
        guard state == .playing else { return }
        playback?.pause()
        state = .paused
    }

    func resume() async {
        guard state == .paused else { return }

        do {
            try await playback?.resume()
            state = .playing
        } catch {
            playback?.stop()
            state = .failed
            lastFailureMessage = "This loop couldn't resume. Try again."
        }
    }

    func suspendForBackground() {
        switch state {
        case .playing:
            pause()
        case .preparing:
            generation = UUID()
            playback?.stop()
            state = .interrupted
            lastFailureMessage = "Playback stopped when Loop Lab left the foreground."
        case .idle, .paused, .interrupted, .failed:
            break
        }
    }

    func stop() {
        generation = UUID()
        playback?.stop()
        playback?.onPlaybackInterrupted = nil
        activeLoopID = nil
        activeComposition = nil
        lastFailureMessage = nil
        state = .idle
    }

    func shutdown() {
        stop()
        if ownsPlayback {
            playback?.shutdown()
            playback = nil
        }
    }

    private var playbackService: any LoopFullAudioPlayback {
        if let playback {
            return playback
        }

        let owner = LoopAudioEngineOwner()
        playback = owner
        return owner
    }

    private func handleInterruption() {
        guard state == .playing || state == .preparing || state == .paused else {
            return
        }

        generation = UUID()
        playback?.stop()
        state = .interrupted
        lastFailureMessage = "Playback stopped after an audio interruption."
    }
}
