import LoopLabCore

/// App-lifetime, lazy owner of Loop Lab's single AVAudioEngine service.
///
/// Creating this owner does not create or activate AVAudioEngine. The concrete
/// engine is allocated only when an explicit preview or Live Jam playback
/// request needs it.
@MainActor
final class LoopAudioEngineOwner: LoopAudioPlayback, LoopFullAudioPlayback {
    private var engine: LoopAudioEngine?
    private var interruptionHandler: (@MainActor () -> Void)?

    var onPlaybackInterrupted: (@MainActor () -> Void)? {
        get { interruptionHandler }
        set {
            interruptionHandler = newValue
            engine?.onPlaybackInterrupted = newValue
        }
    }

    func prepare(_ composition: Composition) async throws {
        try await service.prepare(composition)
    }

    func prepareLiveJam(
        _ composition: Composition,
        percussionVariants: [GrooveDensity: Composition],
        keysVariants: [KeysArrangement: Composition],
        bassVariants: [BassArrangement: Composition]
    ) async throws {
        try await service.prepareLiveJam(
            composition,
            percussionVariants: percussionVariants,
            keysVariants: keysVariants,
            bassVariants: bassVariants
        )
    }

    var supportsAdaptiveLiveJam: Bool { true }

    func prepareAdaptiveLiveJam(_ composition: Composition) async throws {
        try await service.prepareAdaptiveLiveJam(composition)
    }

    func enqueueAdaptiveBar(_ bar: Composition, absoluteBar: Int64) async -> Bool {
        guard let engine else { return false }
        return await engine.enqueueAdaptiveBar(bar, absoluteBar: absoluteBar)
    }

    func scheduledAdaptiveBar(at absoluteBar: Int64) -> Composition? {
        engine?.scheduledAdaptiveBar(at: absoluteBar)
    }

    func playPreview(
        _ track: InstrumentTrack,
        onCompletion: (@MainActor () -> Void)?
    ) async throws {
        try await service.playPreview(track, onCompletion: onCompletion)
    }

    func play() async throws {
        try await service.play()
    }

    func pause() {
        engine?.pause()
    }

    func resume() async throws {
        guard let engine else {
            throw LoopAudioEngine.PlaybackError.compositionNotPrepared
        }
        try await engine.resume()
    }

    func stop() {
        engine?.stop()
    }

    func currentTransportPosition() -> LoopTransportPosition? {
        engine?.currentTransportPosition()
    }

    func setTrackGain(_ gain: Float, for track: InstrumentTrack) {
        engine?.setTrackGain(gain, for: track)
    }

    func setPercussionDensity(_ density: GrooveDensity) {
        engine?.setPercussionDensity(density)
    }

    func setKeysArrangement(_ arrangement: KeysArrangement) {
        engine?.setKeysArrangement(arrangement)
    }

    func setBassArrangement(_ arrangement: BassArrangement) {
        engine?.setBassArrangement(arrangement)
    }

    func setKeysFilterOpenness(_ openness: Double) {
        engine?.setKeysFilterOpenness(openness)
    }

    func shutdown() {
        engine?.shutdown()
        engine = nil
        interruptionHandler = nil
    }

    var hasCreatedEngine: Bool {
        engine != nil
    }

    private var service: LoopAudioEngine {
        if let engine {
            return engine
        }

        let engine = LoopAudioEngine()
        engine.onPlaybackInterrupted = interruptionHandler
        self.engine = engine
        return engine
    }
}
