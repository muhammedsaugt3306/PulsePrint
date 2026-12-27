import LoopLabCore

enum KeysArrangement: String, CaseIterable, Sendable {
    case soft
    case open
    case lifted

    var breathingExpression: Double {
        switch self {
        case .soft: return 0.15
        case .open: return 0.5
        case .lifted: return 0.9
        }
    }
}

@MainActor
protocol LoopFullAudioPlayback: AnyObject {
    var onPlaybackInterrupted: (@MainActor () -> Void)? { get set }

    func prepare(_ composition: Composition) async throws
    func prepareLiveJam(
        _ composition: Composition,
        percussionVariants: [GrooveDensity: Composition],
        keysVariants: [KeysArrangement: Composition],
        bassVariants: [BassArrangement: Composition]
    ) async throws
    var supportsAdaptiveLiveJam: Bool { get }
    func prepareAdaptiveLiveJam(_ composition: Composition) async throws
    func enqueueAdaptiveBar(_ bar: Composition, absoluteBar: Int64) async -> Bool
    func scheduledAdaptiveBar(at absoluteBar: Int64) -> Composition?
    func play() async throws
    func pause()
    func resume() async throws
    func stop()
    func currentTransportPosition() -> LoopTransportPosition?
    func setTrackGain(_ gain: Float, for track: InstrumentTrack)
    func setPercussionDensity(_ density: GrooveDensity)
    func setKeysArrangement(_ arrangement: KeysArrangement)
    func setBassArrangement(_ arrangement: BassArrangement)
    func setKeysFilterOpenness(_ openness: Double)
    func shutdown()
}

extension LoopFullAudioPlayback {
    var supportsAdaptiveLiveJam: Bool { false }
    func prepareAdaptiveLiveJam(_ composition: Composition) async throws { try await prepare(composition) }
    func enqueueAdaptiveBar(_ bar: Composition, absoluteBar: Int64) async -> Bool { false }
    func scheduledAdaptiveBar(at absoluteBar: Int64) -> Composition? { nil }

    func prepareLiveJam(
        _ composition: Composition,
        percussionVariants: [GrooveDensity: Composition],
        keysVariants: [KeysArrangement: Composition],
        bassVariants: [BassArrangement: Composition]
    ) async throws {
        try await prepare(composition)
    }

    func setPercussionDensity(_ density: GrooveDensity) {}
    func setKeysArrangement(_ arrangement: KeysArrangement) {}
    func setBassArrangement(_ arrangement: BassArrangement) {}
    func setKeysFilterOpenness(_ openness: Double) {}
}
