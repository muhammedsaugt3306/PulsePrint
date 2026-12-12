import LoopLabCore

@MainActor
protocol LoopFullAudioPlayback: AnyObject {
    var onPlaybackInterrupted: (@MainActor () -> Void)? { get set }

    func prepare(_ composition: Composition) async throws
    func play() throws
    func pause()
    func resume() throws
    func stop()
    func currentTransportPosition() -> LoopTransportPosition?
    func shutdown()
}
