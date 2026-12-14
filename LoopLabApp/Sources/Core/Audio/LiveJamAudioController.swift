import Foundation
import LoopLabCore
import Observation

@MainActor
@Observable
final class LiveJamAudioController {
    enum State: Equatable {
        case idle
        case preparing
        case playing
        case paused
        case interrupted
        case failed
    }

    private(set) var state: State = .idle
    private(set) var transportPosition: LoopTransportPosition?
    private(set) var activeComposition: Composition?
    private(set) var lastFailureMessage: String?
    private(set) var mutedTracks: Set<InstrumentTrack> = []
    private(set) var soloedTrack: InstrumentTrack?
    private(set) var activePulseDensity: GrooveDensity?
    private(set) var lastSignalEffectMessage: String?
    private(set) var signalAffectedTrack: InstrumentTrack?

    @ObservationIgnored private var playback: (any LoopFullAudioPlayback)?
    @ObservationIgnored private let ownsPlayback: Bool
    @ObservationIgnored private var projectionTask: Task<Void, Never>?
    @ObservationIgnored private var generation = UUID()
    @ObservationIgnored private var signalTrackGains: [InstrumentTrack: Float] = [:]
    @ObservationIgnored private var pendingPulseDensity: GrooveDensity?
    @ObservationIgnored private var lastPulseTimestamp: TimeInterval = -.infinity
    @ObservationIgnored private var lastBreathTimestamp: TimeInterval = -.infinity
    @ObservationIgnored private var breathingEnergyBand: Int?

    private let projectionInterval: Duration
    private let signalMapper = SignalToMusicMapper(
        configuration: SignalMappingConfiguration(
            lowerPulseBPM: 55,
            upperPulseBPM: 120,
            maximumSampleAge: 3,
            minimumPulseConfidence: 40,
            minimumBreathingConfidence: 40
        )
    )
    private(set) var activeSessionID: UUID?
    let totalBars = 8

    init(
        playback: (any LoopFullAudioPlayback)? = nil,
        projectionInterval: Duration = .milliseconds(100)
    ) {
        self.playback = playback
        ownsPlayback = playback == nil
        self.projectionInterval = projectionInterval
    }

    var barNumber: Int? {
        transportPosition.map { $0.barIndex + 1 }
    }

    var beatNumber: Int? {
        transportPosition.map { $0.beatIndex + 1 }
    }

    var stepNumber: Int? {
        transportPosition.map { $0.stepIndex + 1 }
    }

    func patternSteps(for track: InstrumentTrack) -> [Int] {
        guard let composition = activeComposition else { return [] }

        let barIndex = min(
            max(transportPosition?.barIndex ?? 0, 0),
            max(composition.bars - 1, 0)
        )

        return Array(
            Set(
                composition.events
                    .filter { $0.track == track && $0.bar == barIndex }
                    .map(\.step)
            )
        ).sorted()
    }

    func start(
        sessionID: UUID,
        selectedKit: SoundKit,
        profile: AfroGrooveProfile = .bounce
    ) async {
        if activeSessionID == sessionID, state == .playing || state == .preparing {
            return
        }

        stop()

        guard selectedKit == .afroGroove else {
            state = .failed
            lastFailureMessage = "This sound kit is not available for playback."
            return
        }

        let requestID = UUID()
        generation = requestID
        activeSessionID = sessionID
        state = .preparing
        lastFailureMessage = nil

        let composition = profile.makeComposition(
            seed: compositionSeed(for: sessionID),
            bars: totalBars,
            density: .steady,
            breathingExpression: 0.5
        )
        let percussionVariants = Dictionary(
            uniqueKeysWithValues: GrooveDensity.allCases.map { density in
                (
                    density,
                    percussionVariantComposition(
                        from: composition,
                        density: density
                    )
                )
            }
        )
        activeComposition = composition

        do {
            let audio = playbackService
            audio.onPlaybackInterrupted = { [weak self] in
                self?.handleInterruption()
            }
            try await audio.prepareLiveJam(
                composition,
                percussionVariants: percussionVariants
            )
            guard generation == requestID else { return }

            mutedTracks.removeAll()
            soloedTrack = nil
            activePulseDensity = .steady
            audio.setPercussionDensity(.steady)
            applyTrackGains(using: audio)

            try await audio.play()
            guard generation == requestID else {
                audio.stop()
                return
            }

            state = .playing
            refreshTransport()
            startProjection()
        } catch is CancellationError {
            guard generation == requestID else { return }
            playback?.stop()
            state = .idle
        } catch {
            guard generation == requestID else { return }
            playback?.stop()
            state = .failed
            lastFailureMessage = "The groove couldn't start. Try again."
        }
    }

    func pause() {
        guard state == .playing else { return }
        refreshTransport()
        projectionTask?.cancel()
        projectionTask = nil
        playback?.pause()
        state = .paused
    }

    func resume() async {
        guard state == .paused else { return }

        do {
            try await playback?.resume()
            state = .playing
            refreshTransport()
            startProjection()
        } catch {
            playback?.stop()
            state = .failed
            lastFailureMessage = "The groove couldn't resume. Try again."
        }
    }

    func applySensingSnapshot(
        _ snapshot: SensingSignalSnapshot,
        now: TimeInterval = Date().timeIntervalSince1970
    ) {
        guard state == .playing,
              snapshot.validation?.code == .ok else {
            return
        }

        if let pulse = snapshot.pulseRate,
           pulse.timestamp > lastPulseTimestamp {
            let influence = signalMapper.map(
                LiveSignalFrame(
                    now: now,
                    pulseRate: pulse,
                    breathingExpression: nil
                )
            )
            if let density = influence.grooveDensity,
               density != activePulseDensity,
               density != pendingPulseDensity {
                pendingPulseDensity = density
            }
            lastPulseTimestamp = pulse.timestamp
        }

        if let breath = snapshot.breathingRate,
           breath.timestamp > lastBreathTimestamp,
           breath.value.isFinite,
           breath.isUsable(
               at: now,
               maximumAge: 3,
               minimumConfidence: 40
           ) {
            let normalized = min(max((breath.value - 6) / 18, 0), 1)
            let band: Int
            let gain: Float
            let message: String

            switch normalized {
            case ..<0.34:
                band = 0
                gain = 0.42
                message = "Breath pulled the Keys back."
            case ..<0.67:
                band = 1
                gain = 0.72
                message = "Breath opened the Keys."
            default:
                band = 2
                gain = 1.0
                message = "Breath lifted the Keys."
            }

            if breathingEnergyBand != band {
                breathingEnergyBand = band
                signalTrackGains[.keys] = gain
                applyTrackGains()
                if isTrackAudible(.keys) {
                    lastSignalEffectMessage = message
                    signalAffectedTrack = .keys
                }
            }
            lastBreathTimestamp = breath.timestamp
        }
    }

    var drumPatternLabel: String {
        switch activePulseDensity ?? .steady {
        case .sparse: return "Light"
        case .steady: return "Steady"
        case .driving: return "Full"
        }
    }

    var keysEnergyLabel: String {
        switch breathingEnergyBand {
        case 0: return "Soft"
        case 2: return "Lifted"
        default: return "Open"
        }
    }

    func selectDrumPattern(_ density: GrooveDensity) {
        guard state == .playing || state == .paused,
              density != activePulseDensity else { return }

        pendingPulseDensity = nil
        activePulseDensity = density
        playback?.setPercussionDensity(density)

        if let composition = activeComposition {
            activeComposition = percussionVariantComposition(
                from: composition,
                density: density
            )
        }

        let message: String
        switch density {
        case .sparse: message = "You switched Drums to Light."
        case .steady: message = "You switched Drums to Steady."
        case .driving: message = "You switched Drums to Full."
        }
        lastSignalEffectMessage = message
        signalAffectedTrack = .percussion
    }

    func isTrackMuted(_ track: InstrumentTrack) -> Bool {
        mutedTracks.contains(track)
    }

    func toggleMute(_ track: InstrumentTrack) {
        guard state == .playing || state == .paused else { return }

        if mutedTracks.contains(track) {
            mutedTracks.remove(track)
        } else {
            mutedTracks.insert(track)
        }
        applyTrackGains()
    }

    func isTrackSoloed(_ track: InstrumentTrack) -> Bool {
        soloedTrack == track
    }

    func toggleSolo(_ track: InstrumentTrack) {
        guard state == .playing || state == .paused else { return }

        soloedTrack = soloedTrack == track ? nil : track
        applyTrackGains()
    }

    func suspendForBackground() {
        switch state {
        case .playing:
            pause()
        case .preparing:
            generation = UUID()
            projectionTask?.cancel()
            projectionTask = nil
            playback?.stop()
            transportPosition = nil
            state = .interrupted
            lastFailureMessage = "Playback stopped when Loop Lab left the foreground. Tap Restart groove."
        case .idle, .paused, .interrupted, .failed:
            break
        }
    }

    func stop() {
        generation = UUID()
        projectionTask?.cancel()
        projectionTask = nil
        playback?.stop()
        activeSessionID = nil
        activeComposition = nil
        transportPosition = nil
        lastFailureMessage = nil
        mutedTracks.removeAll()
        soloedTrack = nil
        activePulseDensity = nil
        lastSignalEffectMessage = nil
        signalAffectedTrack = nil
        signalTrackGains.removeAll()
        pendingPulseDensity = nil
        lastPulseTimestamp = -.infinity
        lastBreathTimestamp = -.infinity
        breathingEnergyBand = nil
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

        let engine = LoopAudioEngine()
        playback = engine
        return engine
    }

    private func startProjection() {
        projectionTask?.cancel()
        let interval = projectionInterval
        projectionTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self, self.state == .playing else { return }
                self.refreshTransport()

                do {
                    try await Task.sleep(for: interval)
                } catch {
                    return
                }
            }
        }
    }

    private func refreshTransport() {
        guard let position = playback?.currentTransportPosition() else { return }
        let previousBar = transportPosition?.barIndex
        transportPosition = position

        if let previousBar, previousBar != position.barIndex {
            applyPendingPulseDensity()
        }
    }

    private func applyTrackGains() {
        guard let playback else { return }
        applyTrackGains(using: playback)
    }

    private func applyTrackGains(using playback: any LoopFullAudioPlayback) {
        for track in InstrumentTrack.allCases {
            let isAudible = isTrackAudible(track)
            let signalGain = signalTrackGains[track] ?? 1
            playback.setTrackGain(isAudible ? signalGain : 0, for: track)
        }
    }

    private func isTrackAudible(_ track: InstrumentTrack) -> Bool {
        let passesSolo = soloedTrack == nil || soloedTrack == track
        return passesSolo && !mutedTracks.contains(track)
    }

    private func applyPendingPulseDensity() {
        guard let density = pendingPulseDensity,
              density != activePulseDensity else {
            pendingPulseDensity = nil
            return
        }
        pendingPulseDensity = nil
        activePulseDensity = density
        playback?.setPercussionDensity(density)

        if let composition = activeComposition {
            activeComposition = percussionVariantComposition(
                from: composition,
                density: density
            )
        }

        let message: String
        switch density {
        case .sparse:
            message = "Pulse opened a lighter drum pattern."
        case .steady:
            message = "Pulse returned the steady drum pattern."
        case .driving:
            message = "Pulse added a fuller drum pattern."
        }

        if isTrackAudible(.percussion) {
            lastSignalEffectMessage = message
            signalAffectedTrack = .percussion
        }
    }

    private func percussionVariantComposition(
        from base: Composition,
        density: GrooveDensity
    ) -> Composition {
        let authoredVariant = AfroGrooveComposer().compose(
            CompositionRequest(
                seed: base.seed,
                bars: base.bars,
                tempoBPM: base.tempoBPM,
                influence: MusicalInfluence(
                    grooveDensity: density,
                    breathingExpression: 0.5
                )
            )
        )

        let preservedEvents = base.events.filter { $0.track != .percussion }
        let percussionEvents = authoredVariant.events.filter {
            $0.track == .percussion
        }
        let events = (preservedEvents + percussionEvents).sorted { lhs, rhs in
            if lhs.bar != rhs.bar { return lhs.bar < rhs.bar }
            if lhs.step != rhs.step { return lhs.step < rhs.step }
            return lhs.track.rawValue < rhs.track.rawValue
        }

        return Composition(
            seed: base.seed,
            bars: base.bars,
            tempoBPM: base.tempoBPM,
            meterNumerator: base.meterNumerator,
            meterDenominator: base.meterDenominator,
            events: events,
            automation: base.automation
        )
    }

    private func handleInterruption() {
        guard state == .playing || state == .preparing || state == .paused else { return }
        generation = UUID()
        projectionTask?.cancel()
        projectionTask = nil
        playback?.stop()
        transportPosition = nil
        state = .interrupted
        lastFailureMessage = "Playback stopped after an audio interruption. Tap Restart groove."
    }

    private func compositionSeed(for sessionID: UUID) -> UInt64 {
        let hex = sessionID.uuidString.replacingOccurrences(of: "-", with: "")
        return UInt64(hex.prefix(16), radix: 16) ?? 0
    }
}
