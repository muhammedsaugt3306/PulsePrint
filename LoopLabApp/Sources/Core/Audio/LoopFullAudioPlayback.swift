import LoopLabCore

@MainActor
protocol LoopFullAudioPlayback: AnyObject {
    var onPlaybackInterrupted: (@MainActor () -> Void)? { get set }

    func prepare(_ composition: Composition) async throws
    func prepareLiveJam(
        _ composition: Composition,
        percussionVariants: [GrooveDensity: Composition]
    ) async throws
    func play() async throws
    func pause()
    func resume() async throws
    func stop()
    func currentTransportPosition() -> LoopTransportPosition?
    func setTrackGain(_ gain: Float, for track: InstrumentTrack)
    func setPercussionDensity(_ density: GrooveDensity)
    func shutdown()
}

extension LoopFullAudioPlayback {
    func prepareLiveJam(
        _ composition: Composition,
        percussionVariants: [GrooveDensity: Composition]
    ) async throws {
        try await prepare(composition)
    }

    func setPercussionDensity(_ density: GrooveDensity) {}
}
