import AVFoundation
import Darwin
import LoopLabCore

@MainActor
final class LoopAudioEngine: LoopAudioPlayback, LoopFullAudioPlayback {
    enum State: Equatable {
        case idle
        case preparing
        case ready
        case playing
        case paused
        case interrupted
    }

    enum PlaybackError: Error {
        case compositionNotPrepared
        case bufferAllocationFailed
        case trackNotPrepared
        case playbackNotResumable
        case outputVolumeMuted
        case noAudioOutput
        case transportDidNotStart
    }

    private let engine = AVAudioEngine()
    private var keysEqualizers: [AVAudioUnitEQ] = []
    private(set) var keysFilterOpenness = 0.5
    private var playerNodes: [InstrumentTrack: AVAudioPlayerNode] = [:]
    private var buffers: [InstrumentTrack: AVAudioPCMBuffer] = [:]
    private var percussionVariantPlayers: [GrooveDensity: AVAudioPlayerNode] = [:]
    private var percussionVariantBuffers: [GrooveDensity: AVAudioPCMBuffer] = [:]
    private var keysVariantPlayers: [KeysArrangement: AVAudioPlayerNode] = [:]
    private var keysVariantBuffers: [KeysArrangement: AVAudioPCMBuffer] = [:]
    private var bassVariantPlayers: [BassArrangement: AVAudioPlayerNode] = [:]
    private var bassVariantBuffers: [BassArrangement: AVAudioPCMBuffer] = [:]
    private var trackGains: [InstrumentTrack: Float] = Dictionary(
        uniqueKeysWithValues: InstrumentTrack.allCases.map { ($0, 1) }
    )
    private var activePercussionDensity: GrooveDensity = .steady
    private var activeKeysArrangement: KeysArrangement = .open
    private var activeBassArrangement: BassArrangement = .groove
    private var notificationObservers: [NSObjectProtocol] = []
    private var preparationID = UUID()
    private var previewPlaybackID = UUID()
    private var previewCompletion: (@MainActor () -> Void)?
    private var transportConfiguration: LoopTransportConfiguration?
    private var pausedTransportPosition: LoopTransportPosition?
    private let audioSessionWorker: any AudioSessionWorking
    private var sessionOperationID = UUID()

    private(set) var state: State = .idle
    private(set) var activePreviewTrack: InstrumentTrack?
    var onPlaybackInterrupted: (@MainActor () -> Void)?

    init(audioSessionWorker: any AudioSessionWorking = AudioSessionWorker()) {
        self.audioSessionWorker = audioSessionWorker
        let format = AVAudioFormat(
            standardFormatWithSampleRate: CompositionAudioRenderer.defaultSampleRate,
            channels: 1
        )!

        let baseKeysEqualizer = AVAudioUnitEQ(numberOfBands: 1)
        keysEqualizers.append(baseKeysEqualizer)
        engine.attach(baseKeysEqualizer)
        engine.connect(baseKeysEqualizer, to: engine.mainMixerNode, format: format)
        configureKeysEqualizer(openness: 0.5)

        for track in InstrumentTrack.allCases {
            let player = AVAudioPlayerNode()
            engine.attach(player)
            if track == .keys {
                engine.connect(player, to: baseKeysEqualizer, format: format)
            } else {
                engine.connect(player, to: engine.mainMixerNode, format: format)
            }
            playerNodes[track] = player
        }

        for density in [GrooveDensity.sparse, .driving] {
            let player = AVAudioPlayerNode()
            engine.attach(player)
            engine.connect(player, to: engine.mainMixerNode, format: format)
            percussionVariantPlayers[density] = player
        }

        for arrangement in [KeysArrangement.soft, .lifted] {
            let equalizer = AVAudioUnitEQ(numberOfBands: 1)
            keysEqualizers.append(equalizer)
            engine.attach(equalizer)
            engine.connect(equalizer, to: engine.mainMixerNode, format: format)
            configureKeysEqualizer(openness: 0.5)

            let player = AVAudioPlayerNode()
            engine.attach(player)
            engine.connect(player, to: equalizer, format: format)
            keysVariantPlayers[arrangement] = player
        }

        for arrangement in [BassArrangement.hold, .run] {
            let player = AVAudioPlayerNode()
            engine.attach(player)
            engine.connect(player, to: engine.mainMixerNode, format: format)
            bassVariantPlayers[arrangement] = player
        }

        installAudioSessionObservers()
    }

    func prepare(_ composition: Composition) async throws {
        let currentPreparationID = UUID()
        preparationID = currentPreparationID
        sessionOperationID = UUID()
        previewPlaybackID = UUID()
        previewCompletion = nil
        transportConfiguration = nil
        pausedTransportPosition = nil

        allPlayerNodes.forEach { $0.stop() }
        engine.stop()
        buffers.removeAll()
        percussionVariantBuffers.removeAll()
        keysVariantBuffers.removeAll()
        bassVariantBuffers.removeAll()
        trackGains = Dictionary(
            uniqueKeysWithValues: InstrumentTrack.allCases.map { ($0, 1) }
        )
        activePercussionDensity = .steady
        activeKeysArrangement = .open
        activeBassArrangement = .groove
        configureKeysEqualizer(openness: 0.5)
        activePreviewTrack = nil
        state = .preparing

        await audioSessionWorker.deactivate()
        guard preparationID == currentPreparationID else {
            throw CancellationError()
        }

        let rendered: RenderedCompositionAudio
        do {
            rendered = try await Task.detached(priority: .userInitiated) {
                try CompositionAudioRenderer().render(composition)
            }.value
        } catch {
            if preparationID == currentPreparationID {
                state = .idle
            }
            throw error
        }

        guard !Task.isCancelled, preparationID == currentPreparationID else {
            if preparationID == currentPreparationID {
                state = .idle
            }
            throw CancellationError()
        }

        let format = AVAudioFormat(
            standardFormatWithSampleRate: rendered.sampleRate,
            channels: 1
        )!

        do {
            let preparedTransport = try LoopTransportConfiguration(
                composition: composition,
                sampleRate: rendered.sampleRate,
                frameCount: rendered.frameCount
            )
            var preparedBuffers: [InstrumentTrack: AVAudioPCMBuffer] = [:]
            for trackAudio in rendered.tracks {
                guard let buffer = AVAudioPCMBuffer(
                    pcmFormat: format,
                    frameCapacity: AVAudioFrameCount(rendered.frameCount)
                ), let channel = buffer.floatChannelData?.pointee else {
                    throw PlaybackError.bufferAllocationFailed
                }

                buffer.frameLength = AVAudioFrameCount(rendered.frameCount)
                trackAudio.samples.withUnsafeBufferPointer { samples in
                    guard let baseAddress = samples.baseAddress else { return }
                    channel.update(from: baseAddress, count: rendered.frameCount)
                }
                preparedBuffers[trackAudio.track] = buffer
            }

            buffers = preparedBuffers
            transportConfiguration = preparedTransport
            state = .ready
        } catch {
            if preparationID == currentPreparationID {
                state = .idle
            }
            throw error
        }
    }

    func prepareLiveJam(
        _ composition: Composition,
        percussionVariants: [GrooveDensity: Composition],
        keysVariants: [KeysArrangement: Composition],
        bassVariants: [BassArrangement: Composition]
    ) async throws {
        try await prepare(composition)
        let currentPreparationID = preparationID

        guard let transportConfiguration else {
            throw PlaybackError.compositionNotPrepared
        }

        let format = AVAudioFormat(
            standardFormatWithSampleRate: transportConfiguration.sampleRate,
            channels: 1
        )!

        // The base player is the canonical Steady/Open/Groove slot, not
        // whichever variant the body selected on startup. Build every slot
        // explicitly and publish only after the entire generation is ready.
        var baseBuffers = buffers
        var preparedPercussion: [GrooveDensity: AVAudioPCMBuffer] = [:]
        var preparedKeys: [KeysArrangement: AVAudioPCMBuffer] = [:]
        var preparedBass: [BassArrangement: AVAudioPCMBuffer] = [:]
        for density in GrooveDensity.allCases {
            guard let variant = percussionVariants[density] else { continue }
            let buffer = try await renderVariantBuffer(variant, track: .percussion,
                format: format, preparation: currentPreparationID)
            if density == .steady { baseBuffers[.percussion] = buffer }
            else { preparedPercussion[density] = buffer }
        }
        for arrangement in KeysArrangement.allCases {
            guard let variant = keysVariants[arrangement] else { continue }
            let buffer = try await renderVariantBuffer(variant, track: .keys,
                format: format, preparation: currentPreparationID)
            if arrangement == .open { baseBuffers[.keys] = buffer }
            else { preparedKeys[arrangement] = buffer }
        }
        for arrangement in BassArrangement.allCases {
            guard let variant = bassVariants[arrangement] else { continue }
            let buffer = try await renderVariantBuffer(variant, track: .bass,
                format: format, preparation: currentPreparationID)
            if arrangement == .groove { baseBuffers[.bass] = buffer }
            else { preparedBass[arrangement] = buffer }
        }

        guard !Task.isCancelled, preparationID == currentPreparationID else {
            throw CancellationError()
        }
        buffers = baseBuffers
        percussionVariantBuffers = preparedPercussion
        keysVariantBuffers = preparedKeys
        bassVariantBuffers = preparedBass
        activePercussionDensity = .steady
        activeKeysArrangement = .open
        activeBassArrangement = .groove
        applyTrackVolumes()
    }

    private func renderVariantBuffer(
        _ composition: Composition,
        track: InstrumentTrack,
        format: AVAudioFormat,
        preparation: UUID
    ) async throws -> AVAudioPCMBuffer {
        let rendered = try await Task.detached(priority: .userInitiated) {
            try CompositionAudioRenderer().render(composition, tracks: [track])
        }.value

        guard !Task.isCancelled, preparationID == preparation,
              let transportConfiguration else { throw CancellationError() }
        guard rendered.frameCount == Int(transportConfiguration.frameCount),
              abs(rendered.sampleRate - transportConfiguration.sampleRate) < 0.5,
              let audio = rendered.tracks.first(where: { $0.track == track }),
              let buffer = AVAudioPCMBuffer(
                pcmFormat: format,
                frameCapacity: AVAudioFrameCount(rendered.frameCount)
              ),
              let channel = buffer.floatChannelData?.pointee else {
            throw PlaybackError.bufferAllocationFailed
        }

        buffer.frameLength = AVAudioFrameCount(rendered.frameCount)
        audio.samples.withUnsafeBufferPointer { samples in
            guard let baseAddress = samples.baseAddress else { return }
            channel.update(from: baseAddress, count: rendered.frameCount)
        }
        return buffer
    }

    func play() async throws {
        guard !buffers.isEmpty else {
            throw PlaybackError.compositionNotPrepared
        }
        guard state != .playing || activePreviewTrack != nil else { return }

        let currentSessionOperationID = UUID()
        sessionOperationID = currentSessionOperationID
        previewPlaybackID = UUID()
        previewCompletion = nil
        pausedTransportPosition = nil
        allPlayerNodes.forEach { $0.stop() }

        try await audioSessionWorker.activatePlayback()
        guard sessionOperationID == currentSessionOperationID else {
            // The operation that invalidated this activation owns teardown.
            // Do not queue a stale deactivation behind newer playback.
            throw CancellationError()
        }

#if !targetEnvironment(simulator)
        let session = AVAudioSession.sharedInstance()
        guard !session.currentRoute.outputs.isEmpty else {
            throw PlaybackError.noAudioOutput
        }
        guard session.outputVolume > 0.01 else {
            throw PlaybackError.outputVolumeMuted
        }
#endif

        engine.mainMixerNode.outputVolume = 1
        engine.prepare()
        if !engine.isRunning {
            try engine.start()
        }

        let startTime = AVAudioTime(
            hostTime: mach_absolute_time() + AVAudioTime.hostTime(forSeconds: 0.05)
        )
        for track in InstrumentTrack.allCases {
            guard let player = playerNodes[track],
                  let buffer = buffers[track] else {
                continue
            }

            player.stop()
            player.scheduleBuffer(
                buffer,
                at: startTime,
                options: .loops,
                completionCallbackType: .dataConsumed
            ) { _ in
                // Looping playback has no terminal completion to surface.
            }
        }

        for (density, player) in percussionVariantPlayers {
            guard let buffer = percussionVariantBuffers[density] else { continue }
            player.stop()
            player.scheduleBuffer(
                buffer,
                at: startTime,
                options: .loops,
                completionCallbackType: .dataConsumed
            ) { _ in }
        }
        for (arrangement, player) in keysVariantPlayers {
            guard let buffer = keysVariantBuffers[arrangement] else { continue }
            player.stop()
            player.scheduleBuffer(
                buffer,
                at: startTime,
                options: .loops,
                completionCallbackType: .dataConsumed
            ) { _ in }
        }

        for (arrangement, player) in bassVariantPlayers {
            guard let buffer = bassVariantBuffers[arrangement] else { continue }
            player.stop()
            player.scheduleBuffer(
                buffer, at: startTime, options: .loops,
                completionCallbackType: .dataConsumed
            ) { _ in }
        }

        applyTrackVolumes()
        for track in InstrumentTrack.allCases {
            playerNodes[track]?.play(at: startTime)
        }
        for (density, player) in percussionVariantPlayers
            where percussionVariantBuffers[density] != nil {
            player.play(at: startTime)
        }
        for (arrangement, player) in keysVariantPlayers
            where keysVariantBuffers[arrangement] != nil {
            player.play(at: startTime)
        }

        for (arrangement, player) in bassVariantPlayers
            where bassVariantBuffers[arrangement] != nil {
            player.play(at: startTime)
        }

        activePreviewTrack = nil
        state = .playing

        var transportStarted = false
        for _ in 0..<12 {
            if currentTransportPosition() != nil {
                transportStarted = true
                break
            }
            try await Task.sleep(nanoseconds: 25_000_000)
        }

        guard transportStarted else {
            stop()
            throw PlaybackError.transportDidNotStart
        }
    }

    func playPreview(
        _ track: InstrumentTrack,
        onCompletion: (@MainActor () -> Void)? = nil
    ) async throws {
        guard let buffer = buffers[track], let player = playerNodes[track] else {
            throw PlaybackError.trackNotPrepared
        }

        let currentSessionOperationID = UUID()
        sessionOperationID = currentSessionOperationID
        allPlayerNodes.forEach { $0.stop() }

        try await audioSessionWorker.activatePlayback()
        guard sessionOperationID == currentSessionOperationID else {
            // The operation that invalidated this activation owns teardown.
            // Do not queue a stale deactivation behind newer playback.
            throw CancellationError()
        }

        engine.prepare()
        if !engine.isRunning { try engine.start() }

        let currentPlaybackID = UUID()
        previewPlaybackID = currentPlaybackID
        previewCompletion = onCompletion
        let startTime = AVAudioTime(
            hostTime: mach_absolute_time() + AVAudioTime.hostTime(forSeconds: 0.05)
        )
        player.scheduleBuffer(
            buffer,
            at: startTime,
            options: [],
            completionCallbackType: .dataPlayedBack
        ) { [weak self] _ in
            // Do not stop AVAudioPlayerNode from its completion callback.
            Task { @MainActor [weak self] in
                self?.finishPreview(playbackID: currentPlaybackID)
            }
        }
        player.play(at: startTime)
        activePreviewTrack = track
        state = .playing
    }

    func pause() {
        guard state == .playing, activePreviewTrack == nil else { return }
        pausedTransportPosition = currentTransportPosition()
        allPlayerNodes.forEach { $0.pause() }
        state = .paused
    }

    func resume() async throws {
        guard state == .paused else {
            throw PlaybackError.playbackNotResumable
        }

        let currentSessionOperationID = UUID()
        sessionOperationID = currentSessionOperationID
        try await audioSessionWorker.activatePlayback()
        guard sessionOperationID == currentSessionOperationID, state == .paused else {
            // The operation that invalidated this activation owns teardown.
            // Do not queue a stale deactivation behind newer playback.
            throw CancellationError()
        }

        if !engine.isRunning {
            try engine.start()
        }
        playerNodes.values.forEach { $0.play() }
        for (density, player) in percussionVariantPlayers
            where percussionVariantBuffers[density] != nil {
            player.play()
        }
        for (arrangement, player) in keysVariantPlayers
            where keysVariantBuffers[arrangement] != nil {
            player.play()
        }
        for (arrangement, player) in bassVariantPlayers
            where bassVariantBuffers[arrangement] != nil {
            player.play()
        }
        state = .playing
        pausedTransportPosition = nil
    }

    func stop() {
        preparationID = UUID()
        sessionOperationID = UUID()
        previewPlaybackID = UUID()
        previewCompletion = nil
        pausedTransportPosition = nil
        allPlayerNodes.forEach { $0.stop() }
        engine.stop()
        audioSessionWorker.scheduleDeactivation()
        activePreviewTrack = nil
        state = buffers.isEmpty ? .idle : .ready
    }

    func setTrackGain(_ gain: Float, for track: InstrumentTrack) {
        trackGains[track] = min(max(gain, 0), 1)
        applyTrackVolumes()
    }

    func setPercussionDensity(_ density: GrooveDensity) {
        activePercussionDensity = density
        applyTrackVolumes()
    }

    func setKeysArrangement(_ arrangement: KeysArrangement) {
        activeKeysArrangement = arrangement
        applyTrackVolumes()
    }

    func setBassArrangement(_ arrangement: BassArrangement) {
        activeBassArrangement = arrangement
        applyTrackVolumes()
    }

    func setKeysFilterOpenness(_ openness: Double) {
        configureKeysEqualizer(openness: openness)
    }

    private func configureKeysEqualizer(openness: Double) {
        let bounded = min(max(openness.isFinite ? openness : 0.5, 0), 1)
        keysFilterOpenness = bounded
        for equalizer in keysEqualizers {
            let band = equalizer.bands[0]
            band.filterType = .lowPass
            band.frequency = Float(900 + bounded * 4_100)
            band.bandwidth = 0.7
            band.bypass = false
        }
    }

    func setMasterGain(_ gain: Float) {
        engine.mainMixerNode.outputVolume = min(max(gain, 0), 1)
    }

    func currentTransportPosition() -> LoopTransportPosition? {
        guard let transportConfiguration else { return nil }

        if state == .paused {
            return pausedTransportPosition
        }

        guard state == .playing,
              activePreviewTrack == nil,
              let referencePlayer = playerNodes[.percussion],
              let nodeTime = referencePlayer.lastRenderTime,
              let playerTime = referencePlayer.playerTime(forNodeTime: nodeTime) else {
            return nil
        }

        return LoopTransportProjector.position(
            sampleTime: Int64(playerTime.sampleTime),
            configuration: transportConfiguration
        )
    }

    func shutdown() {
        stop()
        notificationObservers.forEach { NotificationCenter.default.removeObserver($0) }
        notificationObservers.removeAll()
    }

    private var allPlayerNodes: [AVAudioPlayerNode] {
        Array(playerNodes.values)
            + Array(percussionVariantPlayers.values)
            + Array(keysVariantPlayers.values)
            + Array(bassVariantPlayers.values)
    }

    private func applyTrackVolumes() {
        let bassGain = trackGains[.bass] ?? 1
        playerNodes[.bass]?.volume = activeBassArrangement == .groove ? bassGain : 0
        for (arrangement, player) in bassVariantPlayers {
            player.volume = activeBassArrangement == arrangement ? bassGain : 0
        }

        let percussionGain = trackGains[.percussion] ?? 1
        playerNodes[.percussion]?.volume =
            activePercussionDensity == .steady ? percussionGain : 0
        for (density, player) in percussionVariantPlayers {
            player.volume = activePercussionDensity == density ? percussionGain : 0
        }

        let keysGain = trackGains[.keys] ?? 1
        playerNodes[.keys]?.volume = activeKeysArrangement == .open ? keysGain : 0
        for (arrangement, player) in keysVariantPlayers {
            player.volume = activeKeysArrangement == arrangement ? keysGain : 0
        }
    }

#if DEBUG
    /// Inspection only: the PCM stored in the slot selected by the mixer.
    /// Production playback does not copy sample arrays.
    func preparedTrackSamples(for track: InstrumentTrack) -> [Float]? {
        let buffer: AVAudioPCMBuffer?
        switch track {
        case .percussion:
            buffer = activePercussionDensity == .steady ? buffers[track] : percussionVariantBuffers[activePercussionDensity]
        case .keys:
            buffer = activeKeysArrangement == .open ? buffers[track] : keysVariantBuffers[activeKeysArrangement]
        case .bass:
            buffer = activeBassArrangement == .groove ? buffers[track] : bassVariantBuffers[activeBassArrangement]
        }
        guard let buffer, let samples = buffer.floatChannelData?.pointee else { return nil }
        return Array(UnsafeBufferPointer(start: samples, count: Int(buffer.frameLength)))
    }
#endif

    private func finishPreview(playbackID: UUID) {
        guard previewPlaybackID == playbackID, activePreviewTrack != nil else { return }

        // This runs on the main actor, not inside AVAudioPlayerNode's completion callback.
        allPlayerNodes.forEach { $0.stop() }
        engine.stop()
        sessionOperationID = UUID()
        audioSessionWorker.scheduleDeactivation()
        activePreviewTrack = nil
        pausedTransportPosition = nil
        state = buffers.isEmpty ? .idle : .ready

        let completion = previewCompletion
        previewCompletion = nil
        previewPlaybackID = UUID()
        completion?()
    }

    private func installAudioSessionObservers() {
        let center = NotificationCenter.default

        notificationObservers.append(
            center.addObserver(
                forName: AVAudioSession.interruptionNotification,
                object: AVAudioSession.sharedInstance(),
                queue: .main
            ) { [weak self] notification in
                let rawType = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
                Task { @MainActor [weak self] in
                    self?.handleInterruption(rawType: rawType)
                }
            }
        )

        notificationObservers.append(
            center.addObserver(
                forName: AVAudioSession.routeChangeNotification,
                object: AVAudioSession.sharedInstance(),
                queue: .main
            ) { [weak self] notification in
                let rawReason = notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt
                Task { @MainActor [weak self] in
                    self?.handleRouteChange(rawReason: rawReason)
                }
            }
        )
    }

    private func handleInterruption(rawType: UInt?) {
        guard let rawType,
              let type = AVAudioSession.InterruptionType(rawValue: rawType) else {
            return
        }

        if type == .began {
            allPlayerNodes.forEach { $0.pause() }
            sessionOperationID = UUID()
            previewPlaybackID = UUID()
            previewCompletion = nil
            pausedTransportPosition = nil
            state = .interrupted
            onPlaybackInterrupted?()
        } else if type == .ended, state == .interrupted {
            // Do not resume audio unexpectedly. The next explicit Play starts a clean loop.
            allPlayerNodes.forEach { $0.stop() }
        }
    }

    private func handleRouteChange(rawReason: UInt?) {
        guard state == .playing || state == .paused else { return }
        guard let rawReason,
              let reason = AVAudioSession.RouteChangeReason(rawValue: rawReason) else {
            return
        }

        if reason == .oldDeviceUnavailable {
            allPlayerNodes.forEach { $0.pause() }
            sessionOperationID = UUID()
            previewPlaybackID = UUID()
            previewCompletion = nil
            pausedTransportPosition = nil
            state = .interrupted
            onPlaybackInterrupted?()
        }
    }
}
