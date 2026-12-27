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
        case chest
        case abdomen
        case expression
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
    private(set) var activeBassArrangement: BassArrangement?
    private(set) var pendingBassArrangement: BassArrangement?
    @ObservationIgnored private var lastAbdomenPhraseBand: BassArrangement?
    private(set) var activeKeysFilterOpenness = 0.5
    private(set) var chestTraceStatus: BreathingTraceInterpretationStatus = .warmingUp
    private(set) var abdomenTraceStatus: BreathingTraceInterpretationStatus = .warmingUp
    private(set) var activeBassExpressionGain: Float = 1
    private(set) var lastExpressionCommand: ExpressionCommand?
    private(set) var lastSignalEffectMessage: String?
    private(set) var signalAffectedTrack: InstrumentTrack?
    private(set) var lastChangeSource: ChangeSource?
    private(set) var reactionSequence = 0
    private(set) var bodyDrivenProfile: BodyDrivenMusicalProfile?
    private(set) var adaptiveStreaming = false
    private(set) var isSignalDrivenBar = false
    private struct AdaptiveDecision {
        let density: GrooveDensity
        let keys: KeysArrangement
        let bass: BassArrangement
        let profile: BodyDrivenMusicalProfile?
        let touch: Bool
        let expression: ExpressionCommand?
        var pulseChanged = false
        var breathChanged = false
        var abdomenChanged = false
    }
    @ObservationIgnored private var adaptiveBaseline: AdaptiveDecision?
    @ObservationIgnored private var adaptiveDecisions: [Int64: AdaptiveDecision] = [:]
    @ObservationIgnored private var adaptiveProfile: BodyDrivenMusicalProfile?
    @ObservationIgnored private var adaptiveProfileAt: TimeInterval = -.infinity
    // Only the accepted normalized musical profile; never retain raw camera samples.
    @ObservationIgnored private var adaptiveLastAuthoredProfile: BodyDrivenMusicalProfile?
    @ObservationIgnored private var adaptiveRenderTask: Task<Void, Never>?
    @ObservationIgnored private var adaptiveCurrentBar: Int64?
    @ObservationIgnored private var adaptiveTouchDensity: GrooveDensity?
    @ObservationIgnored private var adaptiveTouchKeys: KeysArrangement?
    @ObservationIgnored private var adaptiveTouchBass: BassArrangement?


    @ObservationIgnored private var startingProfile: AfroGrooveProfile = .bounce
    @ObservationIgnored private var playback: (any LoopFullAudioPlayback)?
    @ObservationIgnored private let ownsPlayback: Bool
    @ObservationIgnored private var projectionTask: Task<Void, Never>?
    @ObservationIgnored private var generation = UUID()
    @ObservationIgnored private var signalTrackGains: [InstrumentTrack: Float] = [:]
    @ObservationIgnored private var pendingPulseDensity: GrooveDensity?
    @ObservationIgnored private var pendingKeysArrangement: KeysArrangement?
    @ObservationIgnored private var pulseDrivenDensity: GrooveDensity?
    @ObservationIgnored private var breathDrivenArrangement: KeysArrangement?
    @ObservationIgnored private var pendingExpressionCommand: ExpressionCommand?
    @ObservationIgnored private var pendingExpressionVariation = 0
    @ObservationIgnored private var nextSmileVariation = 0
    @ObservationIgnored private var expressionOverrideBarsRemaining = 0
    @ObservationIgnored private var expressionTrackGains: [InstrumentTrack: Float] = [:]
    @ObservationIgnored private var lastPulseTimestamp: TimeInterval = -.infinity
    @ObservationIgnored private var livePulseReference: Double?
    @ObservationIgnored private var liveBreathReference: Double?
    @ObservationIgnored private var lastBreathTimestamp: TimeInterval = -.infinity
    @ObservationIgnored private var chestTraceInterpreter = BreathingTraceInterpreter(
        configuration: .init(smoothingTimeConstant: 0.45)
    )
    @ObservationIgnored private var abdomenTraceInterpreter = BreathingTraceInterpreter(
        configuration: .init(smoothingTimeConstant: 0.55)
    )
    @ObservationIgnored private var expressionCommandGate = ExpressionCommandGate(
        configuration: .init(minimumConfidence: 75, cooldown: 1.5)
    )
    @ObservationIgnored private var targetKeysFilterOpenness = 0.5
    @ObservationIgnored private var lastKeysFilterUpdateAt: TimeInterval?

    private let projectionInterval: Duration
    private let startsProjectionAutomatically: Bool
    private let keysFilterSmoothingTimeConstant: TimeInterval = 0.25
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
        projectionInterval: Duration = .milliseconds(100),
        startsProjectionAutomatically: Bool = true
    ) {
        self.playback = playback
        ownsPlayback = playback == nil
        self.projectionInterval = projectionInterval
        self.startsProjectionAutomatically = startsProjectionAutomatically
    }

    var barNumber: Int? {
        transportPosition.map { $0.barIndex + 1 }
    }

    var beatNumber: Int? {
        transportPosition.map { $0.beatIndex + 1 }
    }

    var lastProcessedChestTraceTimestamp: TimeInterval? {
        chestTraceInterpreter.lastProcessedSampleTimestamp
    }

    var lastProcessedAbdomenTraceTimestamp: TimeInterval? {
        abdomenTraceInterpreter.lastProcessedSampleTimestamp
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

        let events = projectedEvents(composition: composition, barIndex: barIndex)
        return events
            .filter { $0.track == track }
            .sorted { lhs, rhs in
                if lhs.step != rhs.step { return lhs.step < rhs.step }
                return lhs.midiNote < rhs.midiNote
            }
    }

    func patternSteps(for track: InstrumentTrack) -> [Int] {
        Array(Set(patternEvents(for: track).map(\.step))).sorted()
    }

    /// Current-bar events for one semantic sound voice (Kick, Clap, Hat, etc.).
    /// Legacy saved events without a voice are projected through their original
    /// track/MIDI mapping so older loops remain visible in the focused editor.
    func patternEvents(for voice: InstrumentVoice) -> [MusicalEvent] {
        guard let composition = activeComposition else { return [] }
        let barIndex = min(
            max(transportPosition?.barIndex ?? 0, 0),
            max(composition.bars - 1, 0)
        )

        let events = projectedEvents(composition: composition, barIndex: barIndex)
        return events
            .filter { event in
                guard event.track == voice.track else { return false }
                let eventVoice = event.voice
                    ?? InstrumentVoice.legacyVoice(for: event.midiNote, track: event.track)
                return eventVoice == voice
            }
            .sorted { lhs, rhs in
                if lhs.step != rhs.step { return lhs.step < rhs.step }
                return lhs.midiNote < rhs.midiNote
            }
    }

    func patternSteps(for voice: InstrumentVoice) -> [Int] {
        Array(Set(patternEvents(for: voice).map(\.step))).sorted()
    }

    private func projectedEvents(composition: Composition, barIndex: Int) -> [MusicalEvent] {
        if adaptiveStreaming, let position = transportPosition,
           let actualBar = playback?.scheduledAdaptiveBar(at: position.loopIteration * Int64(totalBars) + Int64(position.barIndex)) {
            return actualBar.events.map {
                MusicalEvent(track: $0.track, bar: barIndex, step: $0.step,
                             midiNote: $0.midiNote, velocity: $0.velocity,
                             durationSteps: $0.durationSteps, voice: $0.voice)
            }
        }
        return composition.events.filter { $0.bar == barIndex }
    }

    func start(
        sessionID: UUID,
        selectedKit: SoundKit,
        profile: AfroGrooveProfile = .bounce,
        bodyProfile: BodyDrivenMusicalProfile? = nil,
        adaptiveSensing: Bool = false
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

        // In sensing mode the composition identity comes from accepted body
        // signals. The UUID seed remains only for touch-only sessions.
        let compositionSeed = bodyProfile?.fingerprintSeed
            ?? compositionSeed(for: sessionID)
        let initialDensity = bodyProfile.map { profile -> GrooveDensity in
            switch profile.pulseEnergy {
            case ..<0.34: return .sparse
            case ..<0.67: return .steady
            default: return .driving
            }
        } ?? profile.startingDensity
        startingProfile = profile
        let initialBreathing = bodyProfile?.breathingEnergy ?? 0.5
        let initialKeys = keysArrangement(for: initialBreathing)
        let initialBass = bassArrangement(for: bodyProfile?.abdomenPosition ?? 0.5, previous: nil)
        let composition = profile.makeComposition(
            seed: compositionSeed,
            bars: totalBars,
            density: initialDensity,
            breathingExpression: initialKeys.breathingExpression,
            bodyProfile: bodyProfile,
            bassArrangement: initialBass
        )
        bodyDrivenProfile = bodyProfile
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
        let bassVariants = Dictionary(
            uniqueKeysWithValues: BassArrangement.allCases.map { arrangement in
                (arrangement, bassVariantComposition(from: composition, arrangement: arrangement))
            }
        )
        activeComposition = composition

        do {
            let audio = playbackService
            audio.onPlaybackInterrupted = { [weak self] in
                self?.handleInterruption()
            }
            adaptiveStreaming = adaptiveSensing && audio.supportsAdaptiveLiveJam
            if adaptiveStreaming {
                adaptiveBaseline = AdaptiveDecision(density: initialDensity, keys: initialKeys, bass: initialBass,
                                                    profile: bodyProfile, touch: false, expression: nil)
                adaptiveProfile = bodyProfile
                adaptiveLastAuthoredProfile = bodyProfile
                adaptiveProfileAt = Date().timeIntervalSince1970
                try await audio.prepareAdaptiveLiveJam(composition)
            } else {
                try await audio.prepareLiveJam(
                    composition,
                    percussionVariants: percussionVariants,
                    keysVariants: keysVariants,
                    bassVariants: bassVariants
                )
            }
            guard generation == requestID else { return }

            mutedTracks.removeAll()
            soloedTrack = nil
            activePulseDensity = initialDensity
            pulseDrivenDensity = initialDensity
            activeKeysArrangement = initialKeys
            breathDrivenArrangement = initialKeys
            activeBassArrangement = initialBass
            pendingBassArrangement = nil
            lastAbdomenPhraseBand = bodyProfile == nil ? nil : initialBass
            activeKeysFilterOpenness = 0.5
            targetKeysFilterOpenness = 0.5
            lastKeysFilterUpdateAt = nil
            chestTraceInterpreter.reset()
            chestTraceStatus = .warmingUp
            abdomenTraceInterpreter.reset()
            abdomenTraceStatus = .warmingUp
            activeBassExpressionGain = 1
            signalTrackGains[.bass] = nil
            expressionTrackGains.removeAll()
            expressionOverrideBarsRemaining = 0
            pendingExpressionCommand = nil
            lastExpressionCommand = nil
            expressionCommandGate = ExpressionCommandGate(
                configuration: .init(minimumConfidence: 75, cooldown: 1.5)
            )
            audio.setPercussionDensity(initialDensity)
            audio.setKeysArrangement(initialKeys)
            audio.setBassArrangement(initialBass)
            audio.setKeysFilterOpenness(0.5)
            applyTrackGains(using: audio)

            try await audio.play()
            guard generation == requestID else {
                audio.stop()
                return
            }

            state = .playing
            refreshTransport()
            if startsProjectionAutomatically {
                startProjection()
            }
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
            if startsProjectionAutomatically {
                startProjection()
            }
        } catch {
            playback?.stop()
            state = .failed
            lastFailureMessage = "The groove couldn't resume. Try again."
        }
    }

    /// Signal history stays transient. Each upcoming bar uses the latest accepted
    /// profile, never a synthetic measurement or a stale earlier profile.
    func updateAdaptiveProfile(_ profile: BodyDrivenMusicalProfile?, now: TimeInterval) {
        guard adaptiveStreaming else { return }
        adaptiveProfile = profile
        adaptiveProfileAt = now
    }

    func applySensingSnapshot(
        _ snapshot: SensingSignalSnapshot,
        chestTraceSamples: [TimedSignalSample<Double>] = [],
        abdomenTraceSamples: [TimedSignalSample<Double>] = [],
        now: TimeInterval = Date().timeIntervalSince1970
    ) {
        guard state == .playing else { return }

        // CHEST_NOT_VISIBLE blocks breathing measurements and waveforms, but it
        // does not invalidate an otherwise usable face/pulse sample. Pending
        // bar-boundary decisions are canceled as soon as the latest signal is
        // blocked or no longer fresh enough to justify that decision.
        if snapshot.validation?.blocks(.pulseRate) == false,
           let pulse = snapshot.pulseRate,
           pulse.value.isFinite,
           pulse.isUsable(
               at: now,
               maximumAge: 3,
               minimumConfidence: 40
           ) {
            if pulse.timestamp > lastPulseTimestamp {
                let influence = signalMapper.map(
                    LiveSignalFrame(
                        now: now,
                        pulseRate: pulse,
                        breathingExpression: nil
                    )
                )
                if let absoluteDensity = influence.grooveDensity {
                    // Personalize the adaptive jam to the first accepted pulse.
                    // A meaningful change within a normal range can alter the
                    // groove even when it never crosses an absolute BPM band.
                    let density = adaptiveStreaming
                        ? relativePulseDensity(pulse.value, fallback: absoluteDensity)
                        : absoluteDensity
                    pulseDrivenDensity = density
                    if expressionOverrideBarsRemaining == 0,
                       pendingExpressionCommand == nil,
                       density != activePulseDensity {
                        pendingPulseDensity = density
                    } else if density == activePulseDensity {
                        pendingPulseDensity = nil
                    }
                } else {
                    pendingPulseDensity = nil
                }
                lastPulseTimestamp = pulse.timestamp
            }
        } else {
            pendingPulseDensity = nil
        }

        if snapshot.validation?.blocks(.breathingRate) == false,
           let breath = snapshot.breathingRate,
           breath.value.isFinite,
           breath.isUsable(
               at: now,
               maximumAge: 3,
               minimumConfidence: 40
           ) {
            if breath.timestamp > lastBreathTimestamp {
                let normalized = min(max((breath.value - 6) / 18, 0), 1)
                let absoluteArrangement = keysArrangement(for: normalized)
                let arrangement = adaptiveStreaming
                    ? relativeBreathArrangement(breath.value, fallback: absoluteArrangement)
                    : absoluteArrangement

                breathDrivenArrangement = arrangement
                if expressionOverrideBarsRemaining == 0,
                   pendingExpressionCommand == nil {
                    pendingKeysArrangement = arrangement == activeKeysArrangement
                        ? nil
                        : arrangement
                } else if arrangement == activeKeysArrangement {
                    pendingKeysArrangement = nil
                }
                lastBreathTimestamp = breath.timestamp
            }
        } else {
            pendingKeysArrangement = nil
        }

        applyChestTrace(
            snapshot,
            samples: chestTraceSamples,
            now: now
        )
        applyAbdomenTrace(
            snapshot,
            samples: abdomenTraceSamples,
            now: now
        )
        consumeExpression(snapshot, now: now)
    }

    private func applyChestTrace(
        _ snapshot: SensingSignalSnapshot,
        samples: [TimedSignalSample<Double>],
        now: TimeInterval
    ) {
        guard snapshot.validation?.blocks(.chestBreathing) == false,
              snapshot.validation?.blocks(.breathingRate) == false else {
            // Consume/discard the current batch while validation is closed so
            // samples collected during an invalid capture are never replayed
            // into the music after the camera recovers.
            _ = chestTraceInterpreter.consume(
                samples,
                breathingRate: nil,
                now: now
            )
            chestTraceStatus = chestTraceInterpreter.status
            setKeysFilterOpenness(0.5, qualityReady: false)
            return
        }

        let interpreted = chestTraceInterpreter.consume(
            samples,
            breathingRate: snapshot.breathingRate,
            now: now
        )
        chestTraceStatus = chestTraceInterpreter.status

        switch chestTraceStatus {
        case .ready:
            guard let interpreted else { return }
            // Use a much wider audible tone sweep. The raw trace still never
            // reaches AVAudioUnitEQ, and the control is smoothed twice.
            setKeysFilterOpenness(0.05 + interpreted * 0.90, qualityReady: true)
        case .warmingUp:
            break
        case .blocked, .stale, .invalidSignal:
            setKeysFilterOpenness(0.5, qualityReady: false)
        }
    }

    private func applyAbdomenTrace(
        _ snapshot: SensingSignalSnapshot,
        samples: [TimedSignalSample<Double>],
        now: TimeInterval
    ) {
        guard snapshot.validation?.blocks(.abdomenBreathing) == false,
              snapshot.validation?.blocks(.breathingRate) == false else {
            _ = abdomenTraceInterpreter.consume(
                samples,
                breathingRate: nil,
                now: now
            )
            abdomenTraceStatus = abdomenTraceInterpreter.status
            pendingBassArrangement = nil
            lastAbdomenPhraseBand = nil
            setBassExpressionGain(1, qualityReady: false)
            return
        }

        let interpreted = abdomenTraceInterpreter.consume(
            samples,
            breathingRate: snapshot.breathingRate,
            now: now
        )
        abdomenTraceStatus = abdomenTraceInterpreter.status

        switch abdomenTraceStatus {
        case .ready:
            guard let interpreted else { return }
            // The lower-abdominal waveform is unitless. Its own recent range is
            // normalized and smoothed before it reaches this bounded gain map.
            // Mute/Solo remains authoritative in applyTrackGains().
            setBassExpressionGain(Float(0.52 + interpreted * 0.48), qualityReady: true)
            // A smoothed, normalized waveform chooses a real Bass phrase.
            // Hysteresis prevents noisy crossings and touch remains selected
            // until the accepted waveform actually changes band.
            let arrangement = bassArrangement(for: interpreted, previous: lastAbdomenPhraseBand)
            if arrangement != lastAbdomenPhraseBand {
                lastAbdomenPhraseBand = arrangement
                pendingBassArrangement = arrangement == activeBassArrangement ? nil : arrangement
            }
        case .warmingUp:
            pendingBassArrangement = nil
            lastAbdomenPhraseBand = nil
        case .blocked, .stale, .invalidSignal:
            pendingBassArrangement = nil
            lastAbdomenPhraseBand = nil
            setBassExpressionGain(1, qualityReady: false)
        }
    }

    private func setBassExpressionGain(_ gain: Float, qualityReady: Bool) {
        let bounded = min(max(gain, 0.52), 1)
        let previous = activeBassExpressionGain
        activeBassExpressionGain = qualityReady ? bounded : 1

        if qualityReady {
            signalTrackGains[.bass] = activeBassExpressionGain
        } else {
            signalTrackGains[.bass] = nil
        }
        applyTrackGains()

        guard abs(previous - activeBassExpressionGain) >= 0.025 else { return }
        if qualityReady, isTrackAudible(.bass) {
            lastSignalEffectMessage = "Abdominal movement shaped the Bass expression."
            signalAffectedTrack = .bass
            lastChangeSource = .abdomen
            reactionSequence += 1
        } else if !qualityReady, previous < 0.999 {
            lastSignalEffectMessage = "Abdominal signal paused; the Bass returned to neutral."
            signalAffectedTrack = .bass
            lastChangeSource = nil
        }
    }

    private func consumeExpression(
        _ snapshot: SensingSignalSnapshot,
        now: TimeInterval
    ) {
        guard snapshot.validation?.blocks(.expressions) == false,
              let observation = snapshot.expression,
              observation.timestamp.isFinite,
              observation.timestamp <= now,
              now - observation.timestamp <= 2 else {
            pendingExpressionCommand = nil
            return
        }

        if let command = expressionCommandGate.consume(observation) {
            pendingExpressionCommand = command
            pendingExpressionVariation = command == .lift ? nextSmileVariation : 0
            if command == .lift { nextSmileVariation = (nextSmileVariation + 1) % 3 }
        }
    }

    private func setKeysFilterOpenness(_ openness: Double, qualityReady: Bool) {
        let bounded = min(max(openness, 0), 1)
        guard abs(bounded - targetKeysFilterOpenness) >= 0.015 else { return }
        targetKeysFilterOpenness = bounded

        guard isTrackAudible(.keys) else { return }
        signalAffectedTrack = .keys
        if qualityReady {
            lastSignalEffectMessage = "Chest movement shaped the Keys tone."
            lastChangeSource = .chest
            reactionSequence += 1
        } else {
            lastSignalEffectMessage = "Chest signal paused; the Keys tone returned to neutral."
            lastChangeSource = nil
        }
    }

    /// The existing 10 Hz transport projection also ramps the Keys filter.
    /// Parameter changes stay on the control actor and never enter the render
    /// callback, avoiding audible one-second zipper steps from sensor polling.
    func advanceKeysFilterSmoothing(
        at now: TimeInterval = Date().timeIntervalSince1970
    ) {
        guard now.isFinite else { return }
        let elapsed = lastKeysFilterUpdateAt.map {
            min(max(now - $0, 0), 0.5)
        } ?? 0.1
        lastKeysFilterUpdateAt = now

        let smoothing = 1 - exp(-elapsed / keysFilterSmoothingTimeConstant)
        let next = activeKeysFilterOpenness
            + (targetKeysFilterOpenness - activeKeysFilterOpenness) * smoothing
        guard abs(next - activeKeysFilterOpenness) >= 0.001 else {
            if abs(targetKeysFilterOpenness - activeKeysFilterOpenness) < 0.001 {
                activeKeysFilterOpenness = targetKeysFilterOpenness
            }
            return
        }

        activeKeysFilterOpenness = next
        playback?.setKeysFilterOpenness(next)
    }

    var drumPatternLabel: String {
        label(for: activePulseDensity ?? .steady)
    }

    var pendingDrumPatternLabel: String? {
        (adaptiveTouchDensity ?? pendingPulseDensity).map { label(for: $0) }
    }

    var keysEnergyLabel: String {
        label(for: activeKeysArrangement ?? .open)
    }

    var pendingKeysEnergyLabel: String? {
        (adaptiveTouchKeys ?? pendingKeysArrangement).map { label(for: $0) }
    }

    var bassPhraseLabel: String {
        (activeBassArrangement ?? .groove).title
    }

    var pendingBassPhraseLabel: String? {
        (adaptiveTouchBass ?? pendingBassArrangement)?.title
    }

    func selectBassArrangement(_ arrangement: BassArrangement) {
        if adaptiveStreaming {
            guard state == .playing || state == .paused else { return }
            adaptiveTouchBass = arrangement
            lastSignalEffectMessage = "Bass will change in an upcoming bar."
            lastChangeSource = .touch
            signalAffectedTrack = nil
            return
        }
        guard state == .playing || state == .paused,
              arrangement != activeBassArrangement else { return }
        pendingBassArrangement = nil
        applyBassArrangement(arrangement, source: .touch)
    }

    private func applyBassArrangement(_ arrangement: BassArrangement, source: ChangeSource) {
        guard arrangement != activeBassArrangement else { return }
        activeBassArrangement = arrangement
        playback?.setBassArrangement(arrangement)
        if let composition = activeComposition {
            activeComposition = bassVariantComposition(
                from: composition, arrangement: arrangement,
                effectiveFromBar: transportPosition?.barIndex ?? 0,
                effectiveFromStep: transportPosition?.stepIndex ?? 0
            )
        }
        if isTrackAudible(.bass) {
            lastSignalEffectMessage = source == .touch
                ? "You selected the \(arrangement.title) Bass phrase."
                : "Abdominal movement changed Bass to \(arrangement.title)."
            signalAffectedTrack = .bass
            lastChangeSource = source
            reactionSequence += 1
        }
    }

    func selectKeysArrangement(_ arrangement: KeysArrangement) {
        if adaptiveStreaming {
            guard state == .playing || state == .paused else { return }
            adaptiveTouchKeys = arrangement
            lastSignalEffectMessage = "Keys will change in an upcoming bar."
            lastChangeSource = .touch
            signalAffectedTrack = nil
            return
        }
        guard state == .playing || state == .paused,
              arrangement != activeKeysArrangement else { return }

        pendingKeysArrangement = nil
        activeKeysArrangement = arrangement
        playback?.setKeysArrangement(arrangement)

        if let composition = activeComposition {
            activeComposition = keysVariantComposition(
                from: composition,
                arrangement: arrangement,
                effectiveFromBar: transportPosition?.barIndex ?? 0,
                effectiveFromStep: transportPosition?.stepIndex ?? 0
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
        if adaptiveStreaming {
            guard state == .playing || state == .paused else { return }
            adaptiveTouchDensity = density
            lastSignalEffectMessage = "Drums will change in an upcoming bar."
            lastChangeSource = .touch
            signalAffectedTrack = nil
            return
        }
        guard state == .playing || state == .paused,
              density != activePulseDensity else { return }

        pendingPulseDensity = nil
        activePulseDensity = density
        playback?.setPercussionDensity(density)

        if let composition = activeComposition {
            activeComposition = percussionVariantComposition(
                from: composition,
                density: density,
                effectiveFromBar: transportPosition?.barIndex ?? 0,
                effectiveFromStep: transportPosition?.stepIndex ?? 0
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
        // Restore the last accepted arrangement while the player nodes still
        // exist; never switch buffers after stop() has released the transport.
        if expressionOverrideBarsRemaining > 0, state == .playing || state == .paused {
            restoreAfterExpressionCommand()
        }
        clearSensingInfluenceForLifecycleStop()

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

    private func clearSensingInfluenceForLifecycleStop() {
        adaptiveProfile = nil
        adaptiveLastAuthoredProfile = nil
        adaptiveProfileAt = -.infinity
        adaptiveRenderTask?.cancel()
        adaptiveRenderTask = nil
        isSignalDrivenBar = false
        pendingPulseDensity = nil
        pendingKeysArrangement = nil
        pendingBassArrangement = nil
        lastAbdomenPhraseBand = nil
        pendingExpressionCommand = nil
        pendingExpressionVariation = 0
        nextSmileVariation = 0
        expressionOverrideBarsRemaining = 0
        expressionTrackGains.removeAll()
        pulseDrivenDensity = activePulseDensity
        breathDrivenArrangement = activeKeysArrangement
        lastPulseTimestamp = -.infinity
        lastBreathTimestamp = -.infinity
        livePulseReference = nil
        liveBreathReference = nil
        chestTraceInterpreter.reset()
        chestTraceStatus = .warmingUp
        abdomenTraceInterpreter.reset()
        abdomenTraceStatus = .warmingUp
        activeBassExpressionGain = 1
        signalTrackGains[.bass] = nil
        expressionCommandGate = ExpressionCommandGate(
            configuration: .init(minimumConfidence: 75, cooldown: 1.5)
        )
        lastExpressionCommand = nil
        activeKeysFilterOpenness = 0.5
        targetKeysFilterOpenness = 0.5
        lastKeysFilterUpdateAt = nil
        playback?.setKeysFilterOpenness(0.5)
        applyTrackGains()
        lastSignalEffectMessage = nil
        signalAffectedTrack = nil
        lastChangeSource = nil
        reactionSequence = 0
    }

    func stop() {
        generation = UUID()
        projectionTask?.cancel()
        projectionTask = nil
        playback?.stop()
        clearSensingInfluenceForLifecycleStop()
        adaptiveStreaming = false
        adaptiveBaseline = nil
        adaptiveDecisions.removeAll()
        adaptiveCurrentBar = nil
        adaptiveTouchDensity = nil
        adaptiveTouchKeys = nil
        adaptiveTouchBass = nil
        activeSessionID = nil
        activeComposition = nil
        transportPosition = nil
        lastFailureMessage = nil
        mutedTracks.removeAll()
        soloedTrack = nil
        activePulseDensity = nil
        activeKeysArrangement = nil
        activeBassArrangement = nil
        bodyDrivenProfile = nil
        lastChangeSource = nil
        reactionSequence = 0
        signalTrackGains.removeAll()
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
                self.advanceKeysFilterSmoothing()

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
        if adaptiveStreaming {
            refreshAdaptiveTransport(position)
            return
        }

        if let previousBar, previousBar != position.barIndex {
            if let arrangement = pendingBassArrangement {
                pendingBassArrangement = nil
                applyBassArrangement(arrangement, source: .abdomen)
            }
            if expressionOverrideBarsRemaining > 0 {
                expressionOverrideBarsRemaining -= 1
                if expressionOverrideBarsRemaining == 0 {
                    restoreAfterExpressionCommand()
                }
            }

            if let command = pendingExpressionCommand {
                pendingExpressionCommand = nil
                applyExpressionCommand(command)
            } else if expressionOverrideBarsRemaining == 0 {
                applyPendingPulseDensity()
                applyPendingKeysArrangement()
            }
        }
    }

    private func refreshAdaptiveTransport(_ position: LoopTransportPosition) {
        guard let audio = playback, let base = activeComposition else { return }
        let absoluteBar = position.loopIteration * Int64(totalBars) + Int64(position.barIndex)
        if adaptiveCurrentBar != absoluteBar {
            adaptiveCurrentBar = absoluteBar
            if let actual = audio.scheduledAdaptiveBar(at: absoluteBar) {
                activeComposition = base.replacingBar(at: position.barIndex, with: actual)
            }
            let appliedDecision = adaptiveDecisions[absoluteBar]
                ?? (absoluteBar == 0 ? adaptiveBaseline : nil)
            let decision = appliedDecision ?? adaptiveBaseline
            isSignalDrivenBar = appliedDecision?.profile != nil
            if let decision {
                let previousDensity = activePulseDensity
                let previousKeys = activeKeysArrangement
                let previousBass = activeBassArrangement
                activePulseDensity = decision.density
                activeKeysArrangement = decision.keys
                activeBassArrangement = decision.bass
                if pendingPulseDensity == decision.density { pendingPulseDensity = nil }
                if pendingKeysArrangement == decision.keys { pendingKeysArrangement = nil }
                if pendingBassArrangement == decision.bass { pendingBassArrangement = nil }
                // Report only audible, applied decisions from the actual
                // scheduled bar, never merely because a sensor sample arrived.
                if appliedDecision == nil {
                    lastSignalEffectMessage = nil
                    lastChangeSource = nil
                    signalAffectedTrack = nil
                } else if decision.touch {
                    lastSignalEffectMessage = "Your instrument selection is now playing."
                    lastChangeSource = .touch
                    signalAffectedTrack = nil
                } else if let command = decision.expression {
                    let track: InstrumentTrack = command == .spark ? .percussion : .keys
                    lastExpressionCommand = command
                    if isTrackAudible(track) {
                        lastSignalEffectMessage = command == .spark
                            ? "Surprise added a drum accent."
                            : "Smile lifted the keys phrase."
                        lastChangeSource = .expression
                        signalAffectedTrack = track
                        reactionSequence += 1
                    }
                } else if isSignalDrivenBar {
                    if decision.pulseChanged, previousDensity != decision.density, isTrackAudible(.percussion) {
                        lastSignalEffectMessage = "Pulse changed drums to \(label(for: decision.density).lowercased())."
                        lastChangeSource = .pulse
                        signalAffectedTrack = .percussion
                        reactionSequence += 1
                    } else if decision.breathChanged, previousKeys != decision.keys, isTrackAudible(.keys) {
                        lastSignalEffectMessage = "Breath changed keys to \(label(for: decision.keys).lowercased())."
                        lastChangeSource = .breath
                        signalAffectedTrack = .keys
                        reactionSequence += 1
                    } else if decision.abdomenChanged, previousBass != decision.bass, isTrackAudible(.bass) {
                        lastSignalEffectMessage = "Abdominal movement changed the bass phrase."
                        lastChangeSource = .abdomen
                        signalAffectedTrack = .bass
                        reactionSequence += 1
                    }
                    // Preserve recent real trace feedback if the bar retained
                    // the same bands. Don't replace it with a generic message.
                }

            }
            adaptiveDecisions = adaptiveDecisions.filter { $0.key >= absoluteBar - 16 }
        }

        let next = absoluteBar + 1
        guard adaptiveRenderTask == nil, audio.scheduledAdaptiveBar(at: next) == nil else { return }
        let now = Date().timeIntervalSince1970
        let fresh = now >= adaptiveProfileAt && now - adaptiveProfileAt <= 2.5 ? adaptiveProfile : nil
        let touch = adaptiveTouchDensity != nil || adaptiveTouchKeys != nil || adaptiveTouchBass != nil
        let expression = pendingExpressionCommand
        let density = adaptiveTouchDensity ?? (expression == .spark ? .driving : nil)
            ?? pendingPulseDensity ?? (adaptiveDecisions[absoluteBar]?.expression == .spark ? pulseDrivenDensity : nil)
            ?? activePulseDensity ?? startingProfile.startingDensity
        let keys = adaptiveTouchKeys ?? (expression == .lift ? .lifted : nil)
            ?? pendingKeysArrangement ?? (adaptiveDecisions[absoluteBar]?.expression == .lift ? breathDrivenArrangement : nil)
            ?? activeKeysArrangement ?? .open
        let bass = adaptiveTouchBass ?? pendingBassArrangement ?? activeBassArrangement ?? .groove
        let appliedExpression: ExpressionCommand? = {
            if expression == .spark, adaptiveTouchDensity == nil { return .spark }
            if expression == .lift, adaptiveTouchKeys == nil { return .lift }
            return nil
        }()
        let phraseBar = Int(next % Int64(totalBars))
        let expressionVariation = pendingExpressionVariation
        let commands = appliedExpression.map {
            [JamCommandEvent(command: $0, bar: phraseBar, variation: expressionVariation)]
        } ?? []
        // The authored progression still advances across bars. Its musical
        // identity no longer changes merely because a wall-clock bar elapsed.
        // Keep the last accepted musical shape when input goes stale, but do
        // not mark the upcoming bar as live-driven without a fresh profile.
        let renderProfile = fresh ?? adaptiveLastAuthoredProfile
        let authored = startingProfile.makeResolvedComposition(
            seed: base.seed, bars: totalBars, density: density,
            breathingExpression: keys.breathingExpression, bodyProfile: renderProfile,
            bassArrangement: bass, commands: commands
        )
        let bar = authored.rebasedBar(at: phraseBar)
        let decision = AdaptiveDecision(density: density, keys: keys, bass: bass,
                                        profile: fresh, touch: touch, expression: appliedExpression,
                                        pulseChanged: adaptiveTouchDensity == nil && appliedExpression != .spark && pendingPulseDensity != nil,
                                        breathChanged: adaptiveTouchKeys == nil && appliedExpression != .lift && pendingKeysArrangement != nil,
                                        abdomenChanged: adaptiveTouchBass == nil && pendingBassArrangement != nil)
        let currentGeneration = generation
        adaptiveRenderTask = Task { [weak self] in
            let queued = await audio.enqueueAdaptiveBar(bar, absoluteBar: next)
            guard let self, self.generation == currentGeneration, self.adaptiveStreaming else { return }
            self.adaptiveRenderTask = nil
            if queued {
                self.adaptiveDecisions[next] = decision
                if let fresh { self.adaptiveLastAuthoredProfile = fresh }
                if self.adaptiveTouchDensity == density { self.adaptiveTouchDensity = nil }
                if self.adaptiveTouchKeys == keys { self.adaptiveTouchKeys = nil }
                if self.adaptiveTouchBass == bass { self.adaptiveTouchBass = nil }
                if self.pendingExpressionCommand == expression,
                   self.pendingExpressionVariation == expressionVariation {
                    self.pendingExpressionCommand = nil
                }
            }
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
            let expressionGain = expressionTrackGains[track] ?? 1
            let combinedGain = min(max(signalGain * expressionGain, 0), 1)
            playback.setTrackGain(isAudible ? combinedGain : 0, for: track)
        }
    }

    private func isTrackAudible(_ track: InstrumentTrack) -> Bool {
        let passesSolo = soloedTrack == nil || soloedTrack == track
        return passesSolo && !mutedTracks.contains(track)
    }

    private func applyExpressionCommand(_ command: ExpressionCommand) {
        expressionOverrideBarsRemaining = 1
        lastExpressionCommand = command
        expressionTrackGains.removeAll()

        switch command {
        case .lift:
            // A one-bar melodic lift. If Keys are already Lifted, the relative
            // mix change still makes the accepted expression event audible.
            expressionTrackGains[.percussion] = 0.90
            expressionTrackGains[.bass] = 0.92
            if activeKeysArrangement != .lifted {
                activeKeysArrangement = .lifted
                playback?.setKeysArrangement(.lifted)
                if let composition = activeComposition {
                    activeComposition = keysVariantComposition(
                        from: composition,
                        arrangement: .lifted,
                        effectiveFromBar: transportPosition?.barIndex ?? 0,
                        effectiveFromStep: 0
                    )
                }
            }
            applyTrackGains()
            if isTrackAudible(.keys) {
                lastSignalEffectMessage = "Expression LIFT brought the Keys forward for this bar."
                signalAffectedTrack = .keys
                lastChangeSource = .expression
                reactionSequence += 1
            }

        case .spark:
            // SPARK is a short rhythmic event, not a new biometric state. Bring
            // the authored Full drum voice forward for one bar, then restore
            // the latest accepted pulse/breath state at the next boundary.
            expressionTrackGains[.bass] = 0.86
            expressionTrackGains[.keys] = 0.86
            if activePulseDensity != .driving {
                activePulseDensity = .driving
                playback?.setPercussionDensity(.driving)
                if let composition = activeComposition {
                    activeComposition = percussionVariantComposition(
                        from: composition,
                        density: .driving,
                        effectiveFromBar: transportPosition?.barIndex ?? 0,
                        effectiveFromStep: 0
                    )
                }
            }
            applyTrackGains()
            if isTrackAudible(.percussion) {
                lastSignalEffectMessage = "Expression SPARK brought the Drums forward for this bar."
                signalAffectedTrack = .percussion
                lastChangeSource = .expression
                reactionSequence += 1
            }
        }
    }

    private func restoreAfterExpressionCommand() {
        expressionTrackGains.removeAll()

        if let pulseDrivenDensity, pulseDrivenDensity != activePulseDensity {
            activePulseDensity = pulseDrivenDensity
            playback?.setPercussionDensity(pulseDrivenDensity)
            if let composition = activeComposition {
                activeComposition = percussionVariantComposition(
                    from: composition,
                    density: pulseDrivenDensity,
                    effectiveFromBar: transportPosition?.barIndex ?? 0,
                    effectiveFromStep: 0
                )
            }
        }
        if let breathDrivenArrangement, breathDrivenArrangement != activeKeysArrangement {
            activeKeysArrangement = breathDrivenArrangement
            playback?.setKeysArrangement(breathDrivenArrangement)
            if let composition = activeComposition {
                activeComposition = keysVariantComposition(
                    from: composition,
                    arrangement: breathDrivenArrangement,
                    effectiveFromBar: transportPosition?.barIndex ?? 0,
                    effectiveFromStep: 0
                )
            }
        }
        pendingPulseDensity = nil
        pendingKeysArrangement = nil
        applyTrackGains()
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
                density: density,
                effectiveFromBar: transportPosition?.barIndex ?? 0,
                effectiveFromStep: transportPosition?.stepIndex ?? 0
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
                arrangement: arrangement,
                effectiveFromBar: transportPosition?.barIndex ?? 0,
                effectiveFromStep: transportPosition?.stepIndex ?? 0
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

    private func relativePulseDensity(_ value: Double, fallback: GrooveDensity) -> GrooveDensity {
        guard let reference = livePulseReference else {
            livePulseReference = value
            return fallback
        }
        let delta = value - reference
        if delta >= 6 { return .driving }
        if delta <= -6 { return .sparse }
        if pulseDrivenDensity == .driving && delta > 3 { return .driving }
        if pulseDrivenDensity == .sparse && delta < -3 { return .sparse }
        return fallback
    }

    private func relativeBreathArrangement(_ value: Double, fallback: KeysArrangement) -> KeysArrangement {
        guard let reference = liveBreathReference else {
            liveBreathReference = value
            return fallback
        }
        let delta = value - reference
        if delta >= 3 { return .lifted }
        if delta <= -3 { return .soft }
        if breathDrivenArrangement == .lifted && delta > 1.5 { return .lifted }
        if breathDrivenArrangement == .soft && delta < -1.5 { return .soft }
        return fallback
    }

    private func bassArrangement(for position: Double, previous: BassArrangement?) -> BassArrangement {
        switch previous {
        case .some(.hold) where position < 0.40: return .hold
        case .some(.run) where position > 0.60: return .run
        default: break
        }
        if position < 0.30 { return .hold }
        if position > 0.70 { return .run }
        return .groove
    }

    private func keysArrangement(for breathingEnergy: Double) -> KeysArrangement {
        switch breathingEnergy {
        case ..<0.34: return .soft
        case ..<0.67: return .open
        default: return .lifted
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
        arrangement: KeysArrangement,
        effectiveFromBar: Int = 0,
        effectiveFromStep: Int = 0
    ) -> Composition {
        let authoredVariant = startingProfile.makeResolvedComposition(
            seed: base.seed,
            bars: base.bars,
            density: activePulseDensity ?? startingProfile.startingDensity,
            breathingExpression: arrangement.breathingExpression,
            bodyProfile: bodyDrivenProfile
        )

        let boundary = compositionBoundary(
            bars: base.bars,
            bar: effectiveFromBar,
            step: effectiveFromStep
        )
        let preservedEvents = base.events.filter { event in
            event.track != .keys || !isAtOrAfter(event, boundary: boundary)
        }
        let keysEvents = authoredVariant.events.filter { event in
            event.track == .keys && isAtOrAfter(event, boundary: boundary)
        }
        let events = (preservedEvents + keysEvents)
            .sorted(by: MusicalEvent.canonicalOrder)

        let preservedAutomation = base.automation.filter { event in
            event.track != .keys || !isAtOrAfter(event, boundary: boundary)
        }
        let keysAutomation = authoredVariant.automation.filter { event in
            event.track == .keys && isAtOrAfter(event, boundary: boundary)
        }
        let automation = (preservedAutomation + keysAutomation).sorted { lhs, rhs in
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
            automation: automation
        )
    }

    private func percussionVariantComposition(
        from base: Composition,
        density: GrooveDensity,
        effectiveFromBar: Int = 0,
        effectiveFromStep: Int = 0
    ) -> Composition {
        let authoredVariant = startingProfile.makeResolvedComposition(
            seed: base.seed,
            bars: base.bars,
            density: density,
            breathingExpression: activeKeysArrangement?.breathingExpression ?? 0.5,
            bodyProfile: bodyDrivenProfile
        )

        let boundary = compositionBoundary(
            bars: base.bars,
            bar: effectiveFromBar,
            step: effectiveFromStep
        )
        let preservedEvents = base.events.filter { event in
            event.track != .percussion || !isAtOrAfter(event, boundary: boundary)
        }
        let percussionEvents = authoredVariant.events.filter { event in
            event.track == .percussion && isAtOrAfter(event, boundary: boundary)
        }
        let events = (preservedEvents + percussionEvents)
            .sorted(by: MusicalEvent.canonicalOrder)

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

    private func bassVariantComposition(
        from base: Composition,
        arrangement: BassArrangement,
        effectiveFromBar: Int = 0,
        effectiveFromStep: Int = 0
    ) -> Composition {
        let authored = startingProfile.makeResolvedComposition(
            seed: base.seed,
            bars: base.bars,
            density: .steady,
            breathingExpression: 0.5,
            bodyProfile: bodyDrivenProfile,
            bassArrangement: arrangement
        )
        let boundary = compositionBoundary(
            bars: base.bars, bar: effectiveFromBar, step: effectiveFromStep
        )
        let events = (
            base.events.filter { $0.track != .bass || !isAtOrAfter($0, boundary: boundary) }
            + authored.events.filter { $0.track == .bass && isAtOrAfter($0, boundary: boundary) }
        ).sorted(by: MusicalEvent.canonicalOrder)
        return Composition(
            seed: base.seed, bars: base.bars, tempoBPM: base.tempoBPM,
            meterNumerator: base.meterNumerator, meterDenominator: base.meterDenominator,
            events: events, automation: base.automation
        )
    }

    private typealias CompositionBoundary = (bar: Int, step: Int)

    private func compositionBoundary(
        bars: Int,
        bar: Int,
        step: Int
    ) -> CompositionBoundary {
        let maximumBar = max(bars - 1, 0)
        return (
            bar: min(max(bar, 0), maximumBar),
            step: min(max(step, 0), Composition.stepsPerBar - 1)
        )
    }

    private func isAtOrAfter(
        _ event: MusicalEvent,
        boundary: CompositionBoundary
    ) -> Bool {
        event.bar > boundary.bar
            || (event.bar == boundary.bar && event.step >= boundary.step)
    }

    private func isAtOrAfter(
        _ event: MusicalAutomationEvent,
        boundary: CompositionBoundary
    ) -> Bool {
        event.bar > boundary.bar
            || (event.bar == boundary.bar && event.step >= boundary.step)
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
