import Foundation
import LoopLabCore
import Observation

@MainActor
@Observable
final class LiveJamAudioController {
    enum ChangeSource: Equatable {
        case touch
        case pulse
        case breath
    }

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
    private(set) var activeKeysArrangement: KeysArrangement?
    private(set) var lastSignalEffectMessage: String?
    private(set) var signalAffectedTrack: InstrumentTrack?
    private(set) var lastChangeSource: ChangeSource?
    private(set) var reactionSequence = 0

    @ObservationIgnored private var playback: (any LoopFullAudioPlayback)?
    @ObservationIgnored private let ownsPlayback: Bool
    @ObservationIgnored private var projectionTask: Task<Void, Never>?
    @ObservationIgnored private var generation = UUID()
    @ObservationIgnored private var signalTrackGains: [InstrumentTrack: Float] = [:]
    @ObservationIgnored private var pendingPulseDensity: GrooveDensity?
    @ObservationIgnored private var pendingKeysArrangement: KeysArrangement?
    @ObservationIgnored private var lastPulseTimestamp: TimeInterval = -.infinity
    @ObservationIgnored private var lastBreathTimestamp: TimeInterval = -.infinity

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

    func patternEvents(for track: InstrumentTrack) -> [MusicalEvent] {
        guard let composition = activeComposition else { return [] }

        let barIndex = min(
            max(transportPosition?.barIndex ?? 0, 0),
            max(composition.bars - 1, 0)
        )

        return composition.events
            .filter { $0.track == track && $0.bar == barIndex }
            .sorted { lhs, rhs in
                if lhs.step != rhs.step { return lhs.step < rhs.step }
                return lhs.midiNote < rhs.midiNote
            }
    }

    func patternSteps(for track: InstrumentTrack) -> [Int] {
        Array(Set(patternEvents(for: track).map(\.step))).sorted()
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
        let keysVariants = Dictionary(
            uniqueKeysWithValues: KeysArrangement.allCases.map { arrangement in
                (
                    arrangement,
                    keysVariantComposition(
                        from: composition,
                        arrangement: arrangement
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
                percussionVariants: percussionVariants,
                keysVariants: keysVariants
            )
            guard generation == requestID else { return }

            mutedTracks.removeAll()
            soloedTrack = nil
            activePulseDensity = .steady
            activeKeysArrangement = .open
            audio.setPercussionDensity(.steady)
            audio.setKeysArrangement(.open)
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
        } catch let error as LoopAudioEngine.PlaybackError {
            guard generation == requestID else { return }
            playback?.stop()
            state = .failed
            switch error {
            case .outputVolumeMuted:
                lastFailureMessage = "Turn up your iPhone volume, then tap Restart groove."
            case .noAudioOutput:
                lastFailureMessage = "No audio output is available. Check your speaker or headphones, then restart the groove."
            case .transportDidNotStart:
                lastFailureMessage = "Audio did not start on this device. Tap Restart groove."
            default:
                lastFailureMessage = "The groove couldn't start. Try again."
            }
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
            let arrangement: KeysArrangement
            switch normalized {
            case ..<0.34: arrangement = .soft
            case ..<0.67: arrangement = .open
            default: arrangement = .lifted
            }

            if arrangement != activeKeysArrangement,
               arrangement != pendingKeysArrangement {
                pendingKeysArrangement = arrangement
            }
            lastBreathTimestamp = breath.timestamp
        }
    }

    var drumPatternLabel: String {
        label(for: activePulseDensity ?? .steady)
    }

    var pendingDrumPatternLabel: String? {
        pendingPulseDensity.map { label(for: $0) }
    }

    var keysEnergyLabel: String {
        label(for: activeKeysArrangement ?? .open)
    }

    var pendingKeysEnergyLabel: String? {
        pendingKeysArrangement.map { label(for: $0) }
    }

    func selectKeysArrangement(_ arrangement: KeysArrangement) {
        guard state == .playing || state == .paused,
              arrangement != activeKeysArrangement else { return }

        pendingKeysArrangement = nil
        activeKeysArrangement = arrangement
        playback?.setKeysArrangement(arrangement)

        if let composition = activeComposition {
            activeComposition = keysVariantComposition(
                from: composition,
                arrangement: arrangement
            )
        }

        let message: String
        switch arrangement {
        case .soft: message = "You softened the Keys phrase."
        case .open: message = "You opened the Keys phrase."
        case .lifted: message = "You lifted the Keys phrase."
        }
        lastSignalEffectMessage = message
        signalAffectedTrack = .keys
        lastChangeSource = .touch
        reactionSequence += 1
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
        lastChangeSource = .touch
        reactionSequence += 1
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
        activeKeysArrangement = nil
        lastSignalEffectMessage = nil
        signalAffectedTrack = nil
        lastChangeSource = nil
        reactionSequence = 0
        signalTrackGains.removeAll()
        pendingPulseDensity = nil
        pendingKeysArrangement = nil
        lastPulseTimestamp = -.infinity
        lastBreathTimestamp = -.infinity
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
            applyPendingKeysArrangement()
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
            lastChangeSource = .pulse
            reactionSequence += 1
        }
    }

    private func applyPendingKeysArrangement() {
        guard let arrangement = pendingKeysArrangement,
              arrangement != activeKeysArrangement else {
            pendingKeysArrangement = nil
            return
        }
        pendingKeysArrangement = nil
        activeKeysArrangement = arrangement
        playback?.setKeysArrangement(arrangement)

        if let composition = activeComposition {
            activeComposition = keysVariantComposition(
                from: composition,
                arrangement: arrangement
            )
        }

        let message: String
        switch arrangement {
        case .soft:
            message = "Breath softened the Keys phrase."
        case .open:
            message = "Breath opened the Keys phrase."
        case .lifted:
            message = "Breath lifted the Keys phrase."
        }
        if isTrackAudible(.keys) {
            lastSignalEffectMessage = message
            signalAffectedTrack = .keys
            lastChangeSource = .breath
            reactionSequence += 1
        }
    }

    private func label(for density: GrooveDensity) -> String {
        switch density {
        case .sparse: return "Light"
        case .steady: return "Steady"
        case .driving: return "Full"
        }
    }

    private func label(for arrangement: KeysArrangement) -> String {
        switch arrangement {
        case .soft: return "Soft"
        case .open: return "Open"
        case .lifted: return "Lifted"
        }
    }

    private func keysVariantComposition(
        from base: Composition,
        arrangement: KeysArrangement
    ) -> Composition {
        let authoredVariant = AfroGrooveComposer().compose(
            CompositionRequest(
                seed: base.seed,
                bars: base.bars,
                tempoBPM: base.tempoBPM,
                influence: MusicalInfluence(
                    grooveDensity: activePulseDensity ?? .steady,
                    breathingExpression: arrangement.breathingExpression
                )
            )
        )

        let preservedEvents = base.events.filter { $0.track != .keys }
        let keysEvents = authoredVariant.events.filter { $0.track == .keys }
        let events = (preservedEvents + keysEvents).sorted { lhs, rhs in
            if lhs.bar != rhs.bar { return lhs.bar < rhs.bar }
            if lhs.step != rhs.step { return lhs.step < rhs.step }
            return lhs.track.rawValue < rhs.track.rawValue
        }
        let preservedAutomation = base.automation.filter { $0.track != .keys }
        let keysAutomation = authoredVariant.automation.filter { $0.track == .keys }
        let automation = (preservedAutomation + keysAutomation).sorted { lhs, rhs in
            if lhs.bar != rhs.bar { return lhs.bar < rhs.bar }
            return lhs.step < rhs.step
        }

        return Composition(
            seed: base.seed,
            bars: base.bars,
            tempoBPM: base.tempoBPM,
            meterNumerator: base.meterNumerator,
            meterDenominator: base.meterDenominator,
            events: events,
            automation: automation
        )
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
