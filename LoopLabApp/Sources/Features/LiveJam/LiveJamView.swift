import SwiftUI
import LoopLabCore

struct LiveJamView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @AppStorage(LoopLabInteractionPreferences.hapticsEnabledKey)
    private var hapticsEnabled = true
    @State private var signalNow = Date().timeIntervalSince1970
#if DEBUG
    @State private var showingSignalInspector = false
#endif
    @State private var selectionFeedbackToken = 0
    @State private var focusedTrack: InstrumentTrack?
    @State private var lightImpactFeedbackToken = 0
    @State private var mediumImpactFeedbackToken = 0

    @Bindable var sessionStore: JamSessionStore
    @Bindable var audioController: LiveJamAudioController
    @Bindable var sensingService: SmartSpectraSensingService

    let sessionID: UUID
    let mode: LiveJamMode
    let allowsSensingRestart: Bool
    let onSensingStopped: () -> Void
    let onRestartSensing: () async -> Bool
    let onFinish: () -> Void

    private var activeSession: JamSession? {
        guard let session = sessionStore.currentSession, session.id == sessionID else {
            return nil
        }
        return session
    }

    var body: some View {
        Group {
            if let session = activeSession, let selectedKit = session.selectedKit {
                let profile = session.selectedProfile ?? .bounce
                liveJamContent(selectedKit: selectedKit, profile: profile)
                    .task(id: sessionID) {
                        await startSelectedJam(selectedKit: selectedKit, profile: profile)
                    }
            } else {
                unavailableContent
            }
        }
        .navigationTitle("Live Jam")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $focusedTrack) { track in
            LiveJamInstrumentEditorSheet(
                audioController: audioController,
                track: track,
                paletteID: activeSession?.selectedKit?.paletteID ?? .afroGroove
            )
        }
#if DEBUG
        .sheet(isPresented: $showingSignalInspector) {
            NavigationStack {
                SignalInspectorView(sensingService: sensingService)
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
#endif
        .sensoryFeedback(trigger: selectionFeedbackToken) {
            hapticsEnabled ? .selection : nil
        }
        .sensoryFeedback(trigger: lightImpactFeedbackToken) {
            hapticsEnabled ? .impact(weight: .light) : nil
        }
        .sensoryFeedback(trigger: mediumImpactFeedbackToken) {
            hapticsEnabled ? .impact(weight: .medium) : nil
        }
        .task(id: "signal-freshness-\(sessionID.uuidString)") {
            guard mode == .sensing else { return }
            while !Task.isCancelled {
                let now = Date().timeIntervalSince1970
                signalNow = now
                let snapshot = sensingService.latestSnapshot()
                audioController.updateAdaptiveProfile(BodySessionMusicProfiler().makeProfile(
                    snapshot: snapshot, history: sensingService.signalHistorySnapshot(), now: now
                ).flatMap { hasFreshMusicalInput ? $0 : nil }, now: now)
                let chestSamples = sensingService.chestTraceSamples(
                    after: audioController.lastProcessedChestTraceTimestamp
                )
                let abdomenSamples = sensingService.abdomenTraceSamples(
                    after: audioController.lastProcessedAbdomenTraceTimestamp
                )
                audioController.applySensingSnapshot(
                    snapshot,
                    chestTraceSamples: chestSamples,
                    abdomenTraceSamples: abdomenSamples,
                    now: now
                )
                do {
                    try await Task.sleep(for: .seconds(1))
                } catch {
                    return
                }
            }
        }
        .onChange(of: sensingService.signalSnapshot) { _, _ in
            guard mode == .sensing else { return }
            let now = Date().timeIntervalSince1970
            signalNow = now
            let snapshot = sensingService.latestSnapshot()
            let chestSamples = sensingService.chestTraceSamples(
                after: audioController.lastProcessedChestTraceTimestamp
            )
            let abdomenSamples = sensingService.abdomenTraceSamples(
                after: audioController.lastProcessedAbdomenTraceTimestamp
            )
            audioController.applySensingSnapshot(
                snapshot,
                chestTraceSamples: chestSamples,
                abdomenTraceSamples: abdomenSamples,
                now: now
            )
        }
        .onDisappear {
            if audioController.activeSessionID == sessionID {
                audioController.stop()
            }
            if mode == .sensing, sensingService.phase != .configured {
                Task {
                    await sensingService.stop()
                    onSensingStopped()
                }
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                audioController.suspendForBackground()
                if mode == .sensing, sensingService.phase != .configured {
                    Task {
                        await sensingService.stop()
                        onSensingStopped()
                    }
                }
            }
        }
    }

    // The same start path serves first entry and an explicit restart. The
    // prepared audio bank can take time; never apply the pre-render snapshot
    // with its old clock to a newly playing session.
    private func startSelectedJam(
        selectedKit: SoundKit, profile: AfroGrooveProfile, waitForProfile: Bool = true
    ) async {
        var bodyProfile: BodyDrivenMusicalProfile?
        if mode == .sensing {
            let profiler = BodySessionMusicProfiler()
            for attempt in 0..<7 {
                let now = Date().timeIntervalSince1970
                bodyProfile = profiler.makeProfile(
                    snapshot: sensingService.latestSnapshot(),
                    history: sensingService.signalHistorySnapshot(),
                    now: now
                )
                if bodyProfile != nil || attempt == 6 || !waitForProfile { break }
                do {
                    try await Task.sleep(for: .milliseconds(250))
                } catch {
                    return
                }
            }
        }
        guard !Task.isCancelled else { return }
        await audioController.start(
            sessionID: sessionID, selectedKit: selectedKit,
            profile: profile, bodyProfile: bodyProfile, adaptiveSensing: mode == .sensing && sensingService.isCaptureActive
        )
        guard mode == .sensing, !Task.isCancelled,
              audioController.activeSessionID == sessionID,
              audioController.state == .playing else { return }
        let now = Date().timeIntervalSince1970
        signalNow = now
        audioController.applySensingSnapshot(
            sensingService.latestSnapshot(),
            chestTraceSamples: sensingService.chestTraceSamples(
                after: audioController.lastProcessedChestTraceTimestamp
            ),
            abdomenTraceSamples: sensingService.abdomenTraceSamples(
                after: audioController.lastProcessedAbdomenTraceTimestamp
            ),
            now: now
        )
    }

    private func liveJamContent(
        selectedKit: SoundKit,
        profile: AfroGrooveProfile
    ) -> some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    introduction
                    sessionSummary(selectedKit, profile: profile)
                    performanceSignalStage
                    latestMove
                    instrumentStage
                    compactRecovery
                }
                .frame(maxWidth: 560, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.top, 14)
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .background(AccessibleSemanticColors.background(for: colorScheme))
            }
            .frame(maxHeight: .infinity)
            .background(AccessibleSemanticColors.background(for: colorScheme))
            .scrollIndicators(.hidden)
            .accessibilityIdentifier("liveJam.scroll")
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            playbackControls
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AccessibleSemanticColors.background(for: colorScheme))
    }

    @ViewBuilder
    private var introduction: some View {
        if canFinish {
            HStack {
                Spacer(minLength: 0)
                finishAction
            }
        }
    }

    private var finishAction: some View {
        Button {
            mediumImpactFeedbackToken += 1
            onFinish()
        } label: {
            Text("Finish")
                .font(.body.weight(.semibold))
                .foregroundStyle(Color.white)
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .background(
                    LoopLabTheme.actionBlue,
                    in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                )
        }
        .buttonStyle(LoopLabPressButtonStyle())
        .contentShape(Rectangle())
        .accessibilityIdentifier("liveJam.finish")
        .accessibilityHint("Ends this jam and opens its temporary result.")
    }

    private var canFinish: Bool {
        guard activeSession != nil,
              audioController.activeSessionID == sessionID,
              audioController.activeComposition != nil else {
            return false
        }

        return audioController.state == .playing || audioController.state == .paused
    }

    @ViewBuilder
    private func sessionSummary(
        _ selectedKit: SoundKit,
        profile: AfroGrooveProfile
    ) -> some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 7) {
                selectedKitLabel(selectedKit, profile: profile)
                barPositionLabel
                playbackStatusBadge
                sensingStatusBadge
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            VStack(alignment: .leading, spacing: 8) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        selectedKitLabel(selectedKit, profile: profile)
                        Spacer(minLength: 8)
                        barPositionLabel
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        selectedKitLabel(selectedKit, profile: profile)
                        barPositionLabel
                    }
                }

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) {
                        playbackStatusBadge
                        Spacer(minLength: 8)
                        sensingStatusBadge
                    }

                    VStack(alignment: .leading, spacing: 5) {
                        playbackStatusBadge
                        sensingStatusBadge
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func selectedKitLabel(
        _ selectedKit: SoundKit,
        profile: AfroGrooveProfile
    ) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("\(selectedKit.rawValue) · \(profile.title)")
                .font(.headline.weight(.semibold))
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .accessibilityIdentifier("liveJam.selectedKit")
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(selectedKit.rawValue), \(profile.title), \(profile.subtitle)")
    }

    @ViewBuilder
    private var barPositionLabel: some View {
        if let barNumber = audioController.barNumber {
            Text("BAR \(barNumber) / \(audioController.totalBars)")
                .font(.subheadline.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(LoopLabTheme.interactiveBlue)
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.trailing)
                .accessibilityIdentifier("liveJam.barPosition")
        }
    }

    @ViewBuilder
    private var instrumentStage: some View {
        if audioController.activeComposition != nil {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .firstTextBaseline) {
                    sectionLabel("PLAYING NOW", identifier: "liveJam.grooveHeading")
                    Spacer(minLength: 8)

                    if let beatNumber = audioController.beatNumber {
                        Text("BEAT \(beatNumber) / 4")
                            .font(.caption.weight(.semibold))
                            .monospacedDigit()
                            .foregroundStyle(LoopLabTheme.interactiveBlue)
                            .accessibilityIdentifier("liveJam.beatPosition")
                    }
                }

                LiveJamTrackLane(
                    track: .percussion,
                    title: "Drums",
                    systemImage: "circle.grid.3x3.fill",
                    variationLabel: audioController.drumPatternLabel,
                    pendingVariationLabel: mode == .sensing
                        ? audioController.pendingDrumPatternLabel
                        : nil,
                    controlSourceLabel: nil,
                    events: audioController.patternEvents(for: .percussion),
                    currentStep: audioController.transportPosition?.stepIndex,
                    barNumber: audioController.barNumber,
                    totalBars: audioController.totalBars,
                    state: audioController.state,
                    isMuted: audioController.isTrackMuted(.percussion),
                    isSoloed: audioController.isTrackSoloed(.percussion),
                    isSilencedBySolo: audioController.soloedTrack != nil
                        && !audioController.isTrackSoloed(.percussion),
                    isSignalInfluenced: mode == .sensing
                        && (audioController.lastChangeSource == .pulse
                            || audioController.lastChangeSource == .expression)
                        && audioController.signalAffectedTrack == .percussion,
                    reactionToken: (audioController.lastChangeSource == .pulse
                        || audioController.lastChangeSource == .expression)
                        && audioController.signalAffectedTrack == .percussion
                        ? audioController.reactionSequence
                        : 0,
                    onToggleSolo: {
                        selectionFeedbackToken += 1
                        audioController.toggleSolo(.percussion)
                    },
                    onToggleMute: {
                        selectionFeedbackToken += 1
                        audioController.toggleMute(.percussion)
                    },
                    onOpenEditor: { focusedTrack = .percussion }
                )

                LiveJamTrackLane(
                    track: .bass,
                    title: "Bass",
                    systemImage: "waveform",
                    variationLabel: audioController.bassPhraseLabel,
                    pendingVariationLabel: mode == .sensing
                        ? audioController.pendingBassPhraseLabel
                        : nil,
                    controlSourceLabel: nil,
                    events: audioController.patternEvents(for: .bass),
                    currentStep: audioController.transportPosition?.stepIndex,
                    barNumber: audioController.barNumber,
                    totalBars: audioController.totalBars,
                    state: audioController.state,
                    isMuted: audioController.isTrackMuted(.bass),
                    isSoloed: audioController.isTrackSoloed(.bass),
                    isSilencedBySolo: audioController.soloedTrack != nil
                        && !audioController.isTrackSoloed(.bass),
                    isSignalInfluenced: mode == .sensing
                        && audioController.lastChangeSource == .abdomen
                        && audioController.signalAffectedTrack == .bass,
                    reactionToken: audioController.lastChangeSource == .abdomen
                        ? audioController.reactionSequence
                        : 0,
                    onToggleSolo: {
                        selectionFeedbackToken += 1
                        audioController.toggleSolo(.bass)
                    },
                    onToggleMute: {
                        selectionFeedbackToken += 1
                        audioController.toggleMute(.bass)
                    },
                    onOpenEditor: { focusedTrack = .bass }
                )

                LiveJamTrackLane(
                    track: .keys,
                    title: "Keys",
                    systemImage: "pianokeys",
                    variationLabel: audioController.keysEnergyLabel,
                    pendingVariationLabel: mode == .sensing
                        ? audioController.pendingKeysEnergyLabel
                        : nil,
                    controlSourceLabel: nil,
                    events: audioController.patternEvents(for: .keys),
                    currentStep: audioController.transportPosition?.stepIndex,
                    barNumber: audioController.barNumber,
                    totalBars: audioController.totalBars,
                    state: audioController.state,
                    isMuted: audioController.isTrackMuted(.keys),
                    isSoloed: audioController.isTrackSoloed(.keys),
                    isSilencedBySolo: audioController.soloedTrack != nil
                        && !audioController.isTrackSoloed(.keys),
                    isSignalInfluenced: mode == .sensing
                        && (audioController.lastChangeSource == .breath
                            || audioController.lastChangeSource == .chest
                            || audioController.lastChangeSource == .expression)
                        && audioController.signalAffectedTrack == .keys,
                    reactionToken: (audioController.lastChangeSource == .breath
                        || audioController.lastChangeSource == .chest
                        || audioController.lastChangeSource == .expression)
                        && audioController.signalAffectedTrack == .keys
                        ? audioController.reactionSequence
                        : 0,
                    onToggleSolo: {
                        selectionFeedbackToken += 1
                        audioController.toggleSolo(.keys)
                    },
                    onToggleMute: {
                        selectionFeedbackToken += 1
                        audioController.toggleMute(.keys)
                    },
                    onOpenEditor: { focusedTrack = .keys }
                )
            }
        }
    }

    @ViewBuilder
    private var performanceSignalStage: some View {
        if mode == .sensing {
            VStack(alignment: .leading, spacing: 7) {
#if DEBUG
                HStack(alignment: .center, spacing: 8) {
                    sectionLabel("LIVE INPUTS", identifier: "liveJam.connectionHeading")
                        .layoutPriority(1)
                    Spacer(minLength: 8)
                    signalInspectorButton
                }
#else
                sectionLabel("LIVE INPUTS", identifier: "liveJam.connectionHeading")
#endif
                ConsentedCameraPreview(service: sensingService, height: 148)
                Text(audioController.isSignalDrivenBar ? "Signal-shaped bar" : (hasFreshMusicalInput ? "Signals ready · shaping next bar" : "Local groove · waiting for valid signals"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(hasFreshMusicalInput ? LoopLabTheme.interactiveBlue
                                     : AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                    .accessibilityIdentifier("liveJam.sensingMode")
                LiveJamSignalStrip(
                    pulseValue: pulseChipValue,
                    breathValue: breathingChipValue,
                    chestValue: chestMovementChipValue,
                    abdomenValue: abdomenMovementChipValue
                )
            }
        }
    }

#if DEBUG
    private var signalInspectorButton: some View {
        Button {
            showingSignalInspector = true
        } label: {
            Image(systemName: "waveform.path.ecg")
                .font(.body.weight(.semibold))
                .foregroundStyle(LoopLabTheme.interactiveBlue)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Signal Inspector")
        .accessibilityHint("Opens local SmartSpectra sample diagnostics.")
        .accessibilityIdentifier("liveJam.signalInspector")
    }
#endif

    private var playbackStatusBadge: some View {
        HStack(spacing: 5) {
            Image(systemName: "speaker.wave.2.fill")
                .accessibilityHidden(true)
            Text(audioStatusText)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("liveJam.audioStatus")
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Audio \(audioStatusText)")
    }

    private var sensingStatusBadge: some View {
        HStack(spacing: 5) {
            Image(systemName: mode == .sensing ? "camera.fill" : "camera.slash.fill")
                .accessibilityHidden(true)
            Text(sensingStatusText)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("liveJam.cameraStatus")
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Camera sensing \(sensingStatusText)")
    }

    private var sensingConnectionFallback: String? {
        switch sensingService.phase {
        case .configured:
            return "Not connected"
        case .starting:
            return "Connecting"
        case .retrying:
            return "Reconnecting"
        case .stopping:
            return "Stopping"
        case .failed:
            return "Unavailable"
        case .running:
            return nil
        }
    }

    private var pulseChipValue: String {
        if let fallback = sensingConnectionFallback {
            return fallback
        }
        guard sensingService.signalSnapshot.validation?.blocks(.pulseRate) == false else {
            return "Position camera"
        }
        guard let sample = sensingService.signalSnapshot.pulseRate,
              sample.value.isFinite,
              sample.isUsable(at: signalNow, maximumAge: 3, minimumConfidence: 40) else {
            return sensingService.shouldShowSlowSignalNotice(at: signalNow)
                ? "Pulse warming up"
                : "Finding pulse"
        }
        return "\(Int(sample.value.rounded())) BPM"
    }

    private var breathingChipValue: String {
        if let fallback = sensingConnectionFallback {
            return fallback
        }
        guard sensingService.signalSnapshot.validation?.blocks(.breathingRate) == false else {
            return "Position camera"
        }
        guard let sample = sensingService.signalSnapshot.breathingRate,
              sample.value.isFinite,
              sample.isUsable(at: signalNow, maximumAge: 3, minimumConfidence: 40) else {
            return sensingService.shouldShowSlowSignalNotice(at: signalNow)
                ? "Breath warming up"
                : "Finding breath"
        }
        return "\(Int(sample.value.rounded())) / min"
    }

    private var chestMovementChipValue: String {
        if let fallback = sensingConnectionFallback {
            return fallback
        }
        guard sensingService.signalSnapshot.validation?.blocks(.chestBreathing) == false else {
            return "Position camera"
        }
        guard sensingService.signalSnapshot.validation?.blocks(.breathingRate) == false else {
            return "Breath needed"
        }
        switch audioController.chestTraceStatus {
        case .ready:
            guard let timestamp = audioController.lastProcessedChestTraceTimestamp,
                  timestamp.isFinite,
                  signalNow >= timestamp,
                  signalNow - timestamp <= 1.5 else {
                return "Finding movement"
            }
            return "Live"
        case .warmingUp:
            return "Movement warming up"
        case .blocked:
            return "Breath needed"
        case .stale:
            return "Finding movement"
        case .invalidSignal:
            return "Movement unavailable"
        }
    }

    private var abdomenMovementChipValue: String {
        if let fallback = sensingConnectionFallback {
            return fallback
        }
        guard sensingService.signalSnapshot.validation?.blocks(.abdomenBreathing) == false else {
            return "Position camera"
        }
        guard sensingService.signalSnapshot.validation?.blocks(.breathingRate) == false else {
            return "Breath needed"
        }
        switch audioController.abdomenTraceStatus {
        case .ready:
            guard let timestamp = audioController.lastProcessedAbdomenTraceTimestamp,
                  timestamp.isFinite,
                  signalNow >= timestamp,
                  signalNow - timestamp <= 1.5 else {
                return "Finding movement"
            }
            return "Live"
        case .warmingUp:
            return "Movement warming up"
        case .blocked:
            return "Breath needed"
        case .stale:
            return "Finding movement"
        case .invalidSignal:
            return "Movement unavailable"
        }
    }

    @ViewBuilder
    private var latestMove: some View {
        if let message = audioController.lastSignalEffectMessage {
            HStack(alignment: .center, spacing: 10) {
                Image(systemName: latestMoveSystemImage)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .accessibilityHidden(true)

                Text(message)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LoopLabTheme.brandTint,
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
            .accessibilityIdentifier("liveJam.signalEffect")
            .accessibilityLabel("\(latestMoveEyebrow). \(message)")
        }
    }

    private var latestMoveSystemImage: String {
        switch audioController.lastChangeSource {
        case .touch: return "hand.tap.fill"
        case .chest, .abdomen: return "waveform.path.ecg"
        case .expression: return "sparkles"
        case .pulse, .breath, nil: return "bolt.heart.fill"
        }
    }

    private var latestMoveEyebrow: String {
        switch audioController.lastChangeSource {
        case .pulse: return "PULSE → DRUMS"
        case .breath: return "BREATH → KEYS"
        case .chest: return "CHEST → KEYS TONE"
        case .abdomen: return "ABDOMEN → BASS"
        case .expression: return "EXPRESSION → MUSIC"
        case .touch: return "TOUCH MOVE"
        case nil: return "MUSIC MOVE"
        }
    }

    @ViewBuilder
    private var compactRecovery: some View {
        if let message = audioController.lastFailureMessage {
            Label(message, systemImage: "exclamationmark.triangle.fill")
                .font(.footnote)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .accessibilityIdentifier("liveJam.audioMessage")
        }

        if mode == .sensing, sensingService.phase == .running,
           sensingService.signalSnapshot.validation?.code != .ok {
            Label(validationGuidanceText, systemImage: "viewfinder")
                .font(.footnote)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("liveJam.sensingGuidance")
        }

        if mode == .sensing,
           allowsSensingRestart,
           sensingService.phase != .running,
           sensingService.phase != .starting,
           sensingService.phase != .retrying {
            Button {
                lightImpactFeedbackToken += 1
                Task { _ = await onRestartSensing() }
            } label: {
                Label("Restart sensing", systemImage: "camera.rotate.fill")
                    .font(.subheadline.weight(.semibold))
                    .frame(minHeight: 44)
            }
            .buttonStyle(.bordered)
            .tint(LoopLabTheme.interactiveBlue)
            .accessibilityIdentifier("liveJam.restartSensing")
        }
    }

    private var audioStatusText: String {
        switch audioController.state {
        case .idle: return "Stopped"
        case .preparing: return "Starting"
        case .playing: return "Playing"
        case .paused: return "Paused"
        case .interrupted: return "Interrupted"
        case .failed: return "Needs attention"
        }
    }

    private var sensingStatusText: String {
        guard mode == .sensing else {
            return "Off — touch only"
        }

        switch sensingService.phase {
        case .running:
            return hasFreshMusicalInput ? "Live" : "Finding signals"
        case .starting: return "Connecting 1/\(sensingService.maximumConnectionAttempts)"
        case .retrying: return "Retrying \(sensingService.connectionAttempt)/\(sensingService.maximumConnectionAttempts)"
        case .stopping: return "Stopping"
        case .failed: return "Needs attention"
        case .configured: return "Not connected"
        }
    }

    private var hasFreshMusicalInput: Bool {
        let snapshot = sensingService.signalSnapshot
        let pulseLive = snapshot.validation?.blocks(.pulseRate) == false
            && snapshot.pulseRate?.isUsable(at: signalNow, maximumAge: 3, minimumConfidence: 40) == true
        let breathLive = snapshot.validation?.blocks(.breathingRate) == false
            && snapshot.breathingRate?.isUsable(at: signalNow, maximumAge: 3, minimumConfidence: 40) == true
        let chestLive = snapshot.validation?.blocks(.chestBreathing) == false
            && audioController.chestTraceStatus == .ready
            && audioController.lastProcessedChestTraceTimestamp.map {
                signalNow >= $0 && signalNow - $0 <= 1.5
            } == true
        let abdomenLive = snapshot.validation?.blocks(.abdomenBreathing) == false
            && audioController.abdomenTraceStatus == .ready
            && audioController.lastProcessedAbdomenTraceTimestamp.map {
                signalNow >= $0 && signalNow - $0 <= 1.5
            } == true
        return pulseLive || breathLive || chestLive || abdomenLive
    }

    private var validationGuidanceText: String {
        guard let validation = sensingService.signalSnapshot.validation else {
            return "Hold still with your face and upper chest in frame while Loop Lab finds stable signals."
        }

        switch validation.code {
        case .ok:
            return ""
        case .noFaceFound:
            return "Move your face into the camera frame."
        case .multipleFacesFound:
            return "Keep one person in frame for this jam."
        case .faceNotCentered, .faceTooHigh, .faceTooLow:
            return "Center your face in the frame."
        case .faceSizeOutOfRange, .faceTooClose, .faceTooFar:
            return "Adjust your distance until your face and upper chest fit comfortably."
        case .tooDark:
            return "Move to more even light."
        case .tooBright:
            return "Reduce harsh light on your face."
        case .chestNotVisible:
            return "Include your upper chest in the frame for breathing sensing."
        case .cameraTuning:
            return "Camera sensing is tuning. Hold steady for a moment."
        case .frameRateTooLow, .excessiveMotion:
            return "Keep the phone and your body steadier while signals settle."
        case .faceNotForward:
            return "Face the camera more directly."
        case .unknown:
            return "Hold still with your face and upper chest in frame while Loop Lab finds stable signals."
        }
    }

    private func sectionLabel(_ text: String, identifier: String) -> some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .tracking(dynamicTypeSize.isAccessibilitySize ? 0 : 1.1)
            .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
            .background(AccessibleSemanticColors.background(for: colorScheme))
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier(identifier)
            .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder
    private var playbackControls: some View {
        VStack(spacing: 0) {
            switch audioController.state {
            case .playing:
                transportButton(
                    title: "Pause groove",
                    identifier: "liveJam.pause",
                    action: audioController.pause
                )
            case .paused:
                transportButton(
                    title: "Resume groove",
                    identifier: "liveJam.resume",
                    action: {
                        Task {
                            await audioController.resume()
                        }
                    }
                )
            case .interrupted, .failed:
                transportButton(
                    title: "Restart groove",
                    identifier: "liveJam.restart",
                    action: {
                        guard let session = activeSession,
                              let kit = session.selectedKit else { return }
                        Task {
                            await startSelectedJam(
                                selectedKit: kit,
                                profile: session.selectedProfile ?? .bounce,
                                waitForProfile: false
                            )
                        }
                    }
                )
            case .preparing:
                Text("Starting groove…")
                    .font(.headline)
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
            case .idle:
                EmptyView()
            }
        }
        .background(AccessibleSemanticColors.background(for: colorScheme))
    }

    private func transportButton(
        title: String,
        identifier: String,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            lightImpactFeedbackToken += 1
            action()
        } label: {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 50)
        }
        .buttonStyle(LiveJamTransportButtonStyle())
        .accessibilityIdentifier(identifier)
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .frame(maxWidth: 608)
        .frame(maxWidth: .infinity)
    }

    private var unavailableContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This jam is no longer available.")
                .font(.title2.weight(.semibold))
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .accessibilityAddTraits(.isHeader)

            Text("Return to Home and start a new jam.")
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))

            Spacer(minLength: 0)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(AccessibleSemanticColors.background(for: colorScheme))
    }
}

private struct LiveJamTrackLane: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let track: InstrumentTrack
    let title: String
    let systemImage: String
    let variationLabel: String
    let pendingVariationLabel: String?
    let controlSourceLabel: String?
    let events: [MusicalEvent]
    let currentStep: Int?
    let barNumber: Int?
    let totalBars: Int
    let state: LiveJamAudioController.State
    let isMuted: Bool
    let isSoloed: Bool
    let isSilencedBySolo: Bool
    let isSignalInfluenced: Bool
    let reactionToken: Int
    let onToggleSolo: () -> Void
    let onToggleMute: () -> Void
    let onOpenEditor: () -> Void

    private var activeStepSet: Set<Int> {
        Set(events.map(\.step))
    }

    private var stateDescription: String {
        switch state {
        case .playing: return "Playing"
        case .paused: return "Paused"
        case .preparing: return "Preparing"
        case .interrupted: return "Interrupted"
        case .failed: return "Needs attention"
        case .idle: return "Stopped"
        }
    }

    private var laneAccessibilityValue: String {
        var parts: [String] = [
            "\(activeStepSet.count) active steps in this bar",
            isMuted
                ? "Muted"
                : (isSoloed
                    ? "Soloed"
                    : (isSilencedBySolo ? "Silenced by solo" : stateDescription))
        ]
        if let controlSourceLabel {
            parts.append(controlSourceLabel.replacingOccurrences(of: " CONTROL", with: " controls this lane"))
        }
        if let pendingVariationLabel {
            parts.append("Next bar \(pendingVariationLabel)")
        }
        if let barNumber {
            parts.append("Bar \(barNumber) of \(totalBars)")
        }
        if let currentStep {
            parts.append("Step \(currentStep + 1) of \(Composition.stepsPerBar)")
        }
        if isSignalInfluenced {
            parts.append("Live body input changed this track")
        }
        return parts.joined(separator: ". ")
    }

    private var mixingControlsEnabled: Bool {
        state == .playing || state == .paused
    }

    private var trackIdentity: some View {
        Button(action: onOpenEditor) {
            HStack(alignment: .center, spacing: 9) {
                Image(systemName: systemImage)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .frame(width: 36, height: 36)
                    .background(
                        isSignalInfluenced ? LoopLabTheme.actionBlue.opacity(0.12) : LoopLabTheme.brandTint,
                        in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                    )
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(
                            isMuted || isSilencedBySolo
                                ? LoopLabTheme.secondaryText
                                : LoopLabTheme.primaryText
                        )
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 7) {
                        Text(variationLabel.uppercased())
                            .font(.caption.weight(.bold))
                            .foregroundStyle(isSignalInfluenced ? Color.white : LoopLabTheme.interactiveBlue)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                isSignalInfluenced ? LoopLabTheme.actionBlue : LoopLabTheme.brandTint,
                                in: Capsule()
                            )

                        if let pendingVariationLabel {
                            Text("Next bar → \(pendingVariationLabel)")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(LoopLabTheme.interactiveBlue)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(LoopLabTheme.secondaryText)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(LoopLabPressButtonStyle(pressedScale: 0.98))
        .accessibilityLabel("Open \(title) instrument controls")
        .accessibilityHint("Shows the individual sound voices and pattern controls.")
        .accessibilityIdentifier("liveJam.editor.\(track.rawValue)")
    }

    private var trackControls: some View {
        HStack(spacing: 2) {
            Button {
                onToggleSolo()
            } label: {
                Image(systemName: isSoloed ? "headphones.circle.fill" : "headphones")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(isSoloed ? LoopLabTheme.actionBlue : LoopLabTheme.interactiveBlue)
                    .frame(width: 44, height: 44)
                    .background(
                        isSoloed ? LoopLabTheme.brandTint : Color.clear,
                        in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                    )
                    .contentShape(Rectangle())
            }
            .buttonStyle(LoopLabPressButtonStyle(pressedScale: 0.96))
            .disabled(!mixingControlsEnabled)
            .accessibilityLabel(isSoloed ? "Unsolo \(title)" : "Solo \(title)")
            .accessibilityValue(isSoloed ? "Soloed" : "Not soloed")
            .accessibilityAddTraits(isSoloed ? .isSelected : [])
            .accessibilityIdentifier("liveJam.solo.\(track.rawValue)")

            Button {
                onToggleMute()
            } label: {
                Image(systemName: isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(isMuted ? LoopLabTheme.secondaryText : LoopLabTheme.interactiveBlue)
                    .frame(width: 44, height: 44)
                    .background(
                        isMuted ? LoopLabTheme.brandTint : Color.clear,
                        in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                    )
                    .contentShape(Rectangle())
            }
            .buttonStyle(LoopLabPressButtonStyle(pressedScale: 0.96))
            .disabled(!mixingControlsEnabled)
            .accessibilityLabel(isMuted ? "Unmute \(title)" : "Mute \(title)")
            .accessibilityValue(isMuted ? "Muted" : "Not muted")
            .accessibilityIdentifier("liveJam.mute.\(track.rawValue)")
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 2) {
                    trackIdentity
                    trackControls
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
            } else {
                HStack(alignment: .center, spacing: 10) {
                    trackIdentity
                    Spacer(minLength: 8)
                    trackControls
                }
            }

            rhythmRail
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(title) pattern")
                .accessibilityValue(laneAccessibilityValue)
                .accessibilityIdentifier("liveJam.track.\(track.rawValue)")
        }
        .padding(.vertical, 3)

    }

    private var rhythmRail: some View {
        HStack(spacing: 7) {
            ForEach(0..<4, id: \.self) { beat in
                HStack(alignment: .bottom, spacing: 3) {
                    ForEach(0..<4, id: \.self) { localStep in
                        let step = beat * 4 + localStep
                        let event = events.first(where: { $0.step == step })
                        let isPlayhead = state == .playing && currentStep == step && event != nil && !isMuted && !isSilencedBySolo
                        eventCell(event: event, isPlayhead: isPlayhead)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(minHeight: 30)
    }

    @ViewBuilder
    private func eventCell(
        event: MusicalEvent?,
        isPlayhead: Bool
    ) -> some View {
        let isAudibleEvent = event != nil && !isMuted && !isSilencedBySolo
        let baseColor = isAudibleEvent
            ? LoopLabTheme.interactiveBlue.opacity(0.74)
            : LoopLabTheme.secondarySurface
        let playheadColor = isAudibleEvent ? LoopLabTheme.actionBlue : LoopLabTheme.brandTint

        switch track {
        case .percussion:
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(isPlayhead ? playheadColor : baseColor)
                .frame(maxWidth: .infinity)
                .frame(height: isPlayhead ? 22 : (isAudibleEvent ? 16 : 9))
                .overlay {
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .stroke(isPlayhead ? LoopLabTheme.actionBlue : Color.clear, lineWidth: 2)
                }
                .accessibilityHidden(true)

        case .bass:
            Capsule()
                .fill(isPlayhead ? playheadColor : baseColor)
                .frame(maxWidth: .infinity)
                .frame(height: isPlayhead ? 12 : (isAudibleEvent ? 8 : 5))
                .frame(height: 28, alignment: .bottom)
                .overlay(alignment: .top) {
                    if isPlayhead {
                        Circle()
                            .fill(LoopLabTheme.actionBlue)
                            .frame(width: 5, height: 5)
                    }
                }
                .accessibilityHidden(true)

        case .keys:
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(isPlayhead ? playheadColor : baseColor)
                .frame(maxWidth: .infinity)
                .frame(height: keyBarHeight(for: event, isPlayhead: isPlayhead))
                .frame(height: 30, alignment: .bottom)
                .overlay {
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .stroke(isPlayhead ? LoopLabTheme.actionBlue : Color.clear, lineWidth: 1.5)
                }
                .accessibilityHidden(true)
        }
    }

    private func keyBarHeight(for event: MusicalEvent?, isPlayhead: Bool) -> CGFloat {
        guard let event else {
            return isPlayhead ? 10 : 5
        }
        let normalized = min(max(CGFloat(event.midiNote - 48) / 36, 0), 1)
        let musicalHeight = 10 + normalized * 15
        return isPlayhead ? min(musicalHeight + 4, 30) : musicalHeight
    }
}

private struct LiveJamTransportButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(Color.white)
            .background(
                configuration.isPressed ? LoopLabTheme.pressedBlue : LoopLabTheme.actionBlue,
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
            .scaleEffect(
                configuration.isPressed && !reduceMotion
                    ? 0.98
                    : 1
            )
            .animation(
                reduceMotion ? nil : .easeOut(duration: 0.08),
                value: configuration.isPressed
            )
    }
}
