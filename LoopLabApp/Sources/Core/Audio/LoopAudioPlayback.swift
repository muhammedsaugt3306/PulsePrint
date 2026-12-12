import LoopLabCore

@MainActor
protocol LoopAudioPlayback: AnyObject {
    var onPlaybackInterrupted: (@MainActor () -> Void)? { get set }

    func prepare(_ composition: Composition) async throws
    func playPreview(_ track: InstrumentTrack, onCompletion: (@MainActor () -> Void)?) async throws
    func stop()
    func shutdown()
}
