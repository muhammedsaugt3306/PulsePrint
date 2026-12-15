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
                        await audioController.start(
                            sessionID: sessionID,
                            selectedKit: selectedKit,
                            profile: profile
                        )
                        if mode == .sensing {
                            let now = Date().timeIntervalSince1970
                            signalNow = now
                            let snapshot = sensingService.latestSnapshot()
                            let chestSamples = sensingService.chestTraceSamples(
                                after: audioController.lastProcessedChestTraceTimestamp
                            )
                            audioController.applySensingSnapshot(
                                snapshot,
                                chestTraceSamples: chestSamples,
                                now: now
                            )
                        }
                    }
            } else {
                unavailableContent
            }
        }
        .navigationTitle("Live Jam")
        .navigationBarTitleDisplayMode(.inline)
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
                let chestSamples = sensingService.chestTraceSamples(
                    after: audioController.lastProcessedChestTraceTimestamp
                )
                audioController.applySensingSnapshot(
                    snapshot,
                    chestTraceSamples: chestSamples,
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
            audioController.applySensingSnapshot(
                snapshot,
                chestTraceSamples: chestSamples,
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

    private func liveJamContent(
        selectedKit: SoundKit,
        profile: AfroGrooveProfile
    ) -> some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    introduction
                    sessionSummary(selectedKit, profile: profile)
                    performanceSignalStage
                    instrumentStage(profile: profile)
                    latestMove
                    compactRecovery
                }
                .frame(maxWidth: 560, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.top, 20)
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

    private var introduction: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 12) {
                liveJamTitle
                Spacer(minLength: 8)
                if canFinish { finishAction }
            }

            VStack(alignment: .leading, spacing: 8) {
                liveJamTitle
                if canFinish {
                    finishAction
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
            }
        }
    }

    private var liveJamTitle: some View {
        HStack(spacing: 8) {
            Image(systemName: audioController.state == .playing ? "play.circle.fill" : "music.note")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(LoopLabTheme.interactiveBlue)
                .accessibilityHidden(true)

            Text(titleText)
                .font(
                    dynamicTypeSize.isAccessibilitySize
                        ? .headline.weight(.semibold)
                        : .title3.weight(.semibold)
                )
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("liveJam.title")
                .accessibilityAddTraits(.isHeader)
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

    private var titleText: String {
        switch audioController.state {
        case .preparing:
            return "Starting groove"
        case .playing:
            return "Live Jam"
        case .paused:
            return "Groove paused"
        case .interrupted:
            return "Playback stopped"
        case .failed:
            return "Groove needs attention"
        case .idle:
            return "Live Jam"
        }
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
            Text(profile.subtitle)
                .font(.caption)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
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
    private func instrumentStage(profile: AfroGrooveProfile) -> some View {
        if audioController.activeComposition != nil {
            VStack(alignment: .leading, spacing: 16) {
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
                    controlSourceLabel: mode == .sensing ? "PULSE CONTROL" : nil,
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
                        && audioController.lastChangeSource == .pulse
                        && audioController.signalAffectedTrack == .percussion,
                    reactionToken: audioController.lastChangeSource == .pulse
                        ? audioController.reactionSequence
                        : 0,
                    onToggleSolo: {
                        selectionFeedbackToken += 1
                        audioController.toggleSolo(.percussion)
                    },
                    onToggleMute: {
                        selectionFeedbackToken += 1
                        audioController.toggleMute(.percussion)
                    }
                )

                drumPatternControls

                LiveJamTrackLane(
                    track: .bass,
                    title: "Bass",
                    systemImage: "waveform",
                    variationLabel: profile.keyName,
                    pendingVariationLabel: nil,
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
                    isSignalInfluenced: false,
                    reactionToken: 0,
                    onToggleSolo: {
                        selectionFeedbackToken += 1
                        audioController.toggleSolo(.bass)
                    },
                    onToggleMute: {
                        selectionFeedbackToken += 1
                        audioController.toggleMute(.bass)
                    }
                )

                LiveJamTrackLane(
                    track: .keys,
                    title: "Keys / melody",
                    systemImage: "pianokeys",
                    variationLabel: audioController.keysEnergyLabel,
                    pendingVariationLabel: mode == .sensing
                        ? audioController.pendingKeysEnergyLabel
                        : nil,
                    controlSourceLabel: mode == .sensing ? "BREATH + CHEST" : nil,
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
                            || audioController.lastChangeSource == .chest)
                        && audioController.signalAffectedTrack == .keys,
                    reactionToken: (audioController.lastChangeSource == .breath
                        || audioController.lastChangeSource == .chest)
                        ? audioController.reactionSequence
                        : 0,
                    onToggleSolo: {
                        selectionFeedbackToken += 1
                        audioController.toggleSolo(.keys)
                    },
                    onToggleMute: {
                        selectionFeedbackToken += 1
                        audioController.toggleMute(.keys)
                    }
                )

                keysArrangementControls
            }
        }
    }

    @ViewBuilder
    private var performanceSignalStage: some View {
        if mode == .sensing {
            VStack(alignment: .leading, spacing: 10) {
#if DEBUG
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        sectionLabel("BODY → MUSIC", identifier: "liveJam.connectionHeading")
                        Spacer(minLength: 8)
                        Text("REAL CAMERA INPUT")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                        signalInspectorButton
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        sectionLabel("BODY → MUSIC", identifier: "liveJam.connectionHeading")
                        HStack(spacing: 8) {
                            Text("REAL CAMERA INPUT")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                            Spacer(minLength: 8)
                            signalInspectorButton
                        }
                    }
                }
#else
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    sectionLabel("BODY → MUSIC", identifier: "liveJam.connectionHeading")
                    Spacer(minLength: 8)
                    Text("REAL CAMERA INPUT")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                }
#endif

                Text("Watch each accepted signal become a musical move.")
                    .font(.footnote)
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)

                if dynamicTypeSize.isAccessibilitySize {
                    VStack(spacing: 10) {
                        pulsePerformanceCard
                        breathPerformanceCard
                        chestPerformanceCard
                    }
                } else {
                    VStack(spacing: 10) {
                        HStack(alignment: .top, spacing: 10) {
                            pulsePerformanceCard
                            breathPerformanceCard
                        }
                        chestPerformanceCard
                    }
                }
            }
        }
    }

    private var pulsePerformanceCard: some View {
        LiveSignalControlCard(
            systemImage: "heart.fill",
            signalName: "PULSE",
            value: pulseChipValue,
            target: "Drums",
            currentState: audioController.drumPatternLabel,
            pendingState: audioController.pendingDrumPatternLabel,
            isRecentBodyMove: audioController.lastChangeSource == .pulse
                && audioController.signalAffectedTrack == .percussion,
            reactionToken: audioController.lastChangeSource == .pulse
                ? audioController.reactionSequence
                : 0,
            identifier: "liveJam.pulseSignal"
        )
    }

    private var breathPerformanceCard: some View {
        LiveSignalControlCard(
            systemImage: "wind",
            signalName: "BREATH",
            value: breathingChipValue,
            target: "Keys phrase",
            currentState: audioController.keysEnergyLabel,
            pendingState: audioController.pendingKeysEnergyLabel,
            isRecentBodyMove: audioController.lastChangeSource == .breath
                && audioController.signalAffectedTrack == .keys,
            reactionToken: audioController.lastChangeSource == .breath
                ? audioController.reactionSequence
                : 0,
            identifier: "liveJam.breathSignal"
        )
    }

    private var chestPerformanceCard: some View {
        LiveSignalControlCard(
            systemImage: "waveform.path.ecg",
            signalName: "CHEST",
            value: chestMovementChipValue,
            target: "Keys tone",
            currentState: chestMovementChipValue == "Chest movement live" ? "Tone shaping" : "Neutral",
            pendingState: nil,
            isRecentBodyMove: audioController.lastChangeSource == .chest
                && audioController.signalAffectedTrack == .keys,
            reactionToken: audioController.lastChangeSource == .chest
                ? audioController.reactionSequence
                : 0,
            identifier: "liveJam.chestSignal"
        )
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
            return "Chest movement live"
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

    private var drumPatternControls: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Pattern")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))

            if dynamicTypeSize.isAccessibilitySize {
                VStack(spacing: 8) {
                    drumPatternButton(.sparse, title: "Light", systemImage: "leaf.fill")
                    drumPatternButton(.steady, title: "Steady", systemImage: "circle.grid.2x2.fill")
                    drumPatternButton(.driving, title: "Full", systemImage: "bolt.fill")
                }
            } else {
                HStack(spacing: 8) {
                    drumPatternButton(.sparse, title: "Light", systemImage: "leaf.fill")
                    drumPatternButton(.steady, title: "Steady", systemImage: "circle.grid.2x2.fill")
                    drumPatternButton(.driving, title: "Full", systemImage: "bolt.fill")
                }
            }
        }
    }

    private func drumPatternButton(
        _ density: GrooveDensity,
        title: String,
        systemImage: String
    ) -> some View {
        let isSelected = audioController.activePulseDensity == density
        let identifierSuffix: String
        switch density {
        case .sparse: identifierSuffix = "sparse"
        case .steady: identifierSuffix = "steady"
        case .driving: identifierSuffix = "driving"
        }
        return Button {
            guard !isSelected else { return }
            selectionFeedbackToken += 1
            audioController.selectDrumPattern(density)
        } label: {
            VStack(spacing: 5) {
                Image(systemName: systemImage)
                    .font(.system(size: 16, weight: .semibold))
                Text(title)
                    .font(.caption.weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, minHeight: 54)
            .foregroundStyle(isSelected ? Color.white : LoopLabTheme.interactiveBlue)
            .background(
                isSelected ? LoopLabTheme.actionBlue : LoopLabTheme.brandTint,
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
        }
        .buttonStyle(LoopLabPressButtonStyle())
        .disabled(audioController.state != .playing && audioController.state != .paused)
        .accessibilityLabel("\(title) drum pattern")
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
        .accessibilityIdentifier("liveJam.pattern.\(identifierSuffix)")
    }

    private var keysArrangementControls: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Phrase")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))

            if dynamicTypeSize.isAccessibilitySize {
                VStack(spacing: 8) {
                    keysArrangementButton(.soft, title: "Soft", systemImage: "leaf.fill")
                    keysArrangementButton(.open, title: "Open", systemImage: "circle.grid.2x2.fill")
                    keysArrangementButton(.lifted, title: "Lifted", systemImage: "arrow.up.right.circle.fill")
                }
            } else {
                HStack(spacing: 8) {
                    keysArrangementButton(.soft, title: "Soft", systemImage: "leaf.fill")
                    keysArrangementButton(.open, title: "Open", systemImage: "circle.grid.2x2.fill")
                    keysArrangementButton(.lifted, title: "Lifted", systemImage: "arrow.up.right.circle.fill")
                }
            }
        }
    }

    private func keysArrangementButton(
        _ arrangement: KeysArrangement,
        title: String,
        systemImage: String
    ) -> some View {
        let isSelected = audioController.activeKeysArrangement == arrangement
        return Button {
            guard !isSelected else { return }
            selectionFeedbackToken += 1
            audioController.selectKeysArrangement(arrangement)
        } label: {
            VStack(spacing: 5) {
                Image(systemName: systemImage)
                    .font(.system(size: 16, weight: .semibold))
                Text(title)
                    .font(.caption.weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, minHeight: 54)
            .foregroundStyle(isSelected ? Color.white : LoopLabTheme.interactiveBlue)
            .background(
                isSelected ? LoopLabTheme.actionBlue : LoopLabTheme.brandTint,
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
        }
        .buttonStyle(LoopLabPressButtonStyle())
        .disabled(audioController.state != .playing && audioController.state != .paused)
        .accessibilityLabel("\(title) Keys phrase")
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
        .accessibilityIdentifier("liveJam.keys.\(arrangement.rawValue)")
    }

    @ViewBuilder
    private var latestMove: some View {
        if let message = audioController.lastSignalEffectMessage {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: latestMoveSystemImage)
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 3) {
                    Text(latestMoveEyebrow)
                        .font(.caption2.weight(.bold))
                        .tracking(0.8)
                        .foregroundStyle(LoopLabTheme.interactiveBlue)
                    Text(message)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)

                if audioController.lastChangeSource != .touch {
                    Text("APPLIED")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(LoopLabTheme.interactiveBlue)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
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
        case .chest: return "waveform.path.ecg"
        case .pulse, .breath, nil: return "bolt.heart.fill"
        }
    }

    private var latestMoveEyebrow: String {
        switch audioController.lastChangeSource {
        case .pulse: return "PULSE → DRUMS"
        case .breath: return "BREATH → KEYS"
        case .chest: return "CHEST → KEYS TONE"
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
        case .running: return "Live"
        case .starting: return "Connecting 1/\(sensingService.maximumConnectionAttempts)"
        case .retrying: return "Retrying \(sensingService.connectionAttempt)/\(sensingService.maximumConnectionAttempts)"
        case .stopping: return "Stopping"
        case .failed: return "Needs attention"
        case .configured: return "Not connected"
        }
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
            .tracking(1.1)
            .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
            .background(AccessibleSemanticColors.background(for: colorScheme))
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
                            await audioController.start(
                                sessionID: sessionID,
                                selectedKit: kit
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
    @State private var reactionScale: CGFloat = 1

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
        HStack(alignment: .center, spacing: 10) {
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
                HStack(spacing: 7) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(
                            isMuted || isSilencedBySolo
                                ? LoopLabTheme.secondaryText
                                : LoopLabTheme.primaryText
                        )
                        .fixedSize(horizontal: false, vertical: true)

                    if let controlSourceLabel {
                        Text(controlSourceLabel)
                            .font(.caption2.weight(.bold))
                            .tracking(0.5)
                            .foregroundStyle(LoopLabTheme.interactiveBlue)
                    }
                }

                HStack(spacing: 8) {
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
        }
        .scaleEffect(reactionScale)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(variationLabel)")
    }

    private var trackControls: some View {
        HStack(spacing: 2) {
            Button {
                onToggleSolo()
            } label: {
                Text(isSoloed ? "Unsolo" : "Solo")
                    .font(.subheadline.weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(
                        isSoloed ? LoopLabTheme.primaryText : LoopLabTheme.interactiveBlue
                    )
                    .frame(minWidth: 60, minHeight: 48)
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
                Text(isMuted ? "Unmute" : "Mute")
                    .font(.subheadline.weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .frame(minWidth: 64, minHeight: 48)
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
        VStack(alignment: .leading, spacing: 10) {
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
        .onChange(of: reactionToken) { oldValue, newValue in
            guard newValue != oldValue, newValue > 0, !reduceMotion else { return }
            withAnimation(.spring(response: 0.18, dampingFraction: 0.62)) {
                reactionScale = 1.045
            }
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(180))
                withAnimation(.easeOut(duration: 0.14)) {
                    reactionScale = 1
                }
            }
        }
    }

    private var rhythmRail: some View {
        HStack(spacing: 7) {
            ForEach(0..<4, id: \.self) { beat in
                HStack(alignment: .bottom, spacing: 3) {
                    ForEach(0..<4, id: \.self) { localStep in
                        let step = beat * 4 + localStep
                        let event = events.first(where: { $0.step == step })
                        let isPlayhead = currentStep == step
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

private struct LiveSignalControlCard: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var reactionScale: CGFloat = 1

    let systemImage: String
    let signalName: String
    let value: String
    let target: String
    let currentState: String
    let pendingState: String?
    let isRecentBodyMove: Bool
    let reactionToken: Int
    let identifier: String

    private var accessibilitySummary: String {
        if let pendingState {
            return "\(signalName). \(value). Signal target: \(target). Next bar: \(pendingState)."
        }
        return "\(signalName). \(value). Signal target: \(target). \(target) now: \(currentState)."
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 7) {
                Image(systemName: systemImage)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .accessibilityHidden(true)

                Text("\(signalName) → \(target.uppercased())")
                    .font(.caption2.weight(.bold))
                    .tracking(0.6)
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
            }

            Text(value)
                .font(.title3.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(LoopLabTheme.primaryText)
                .fixedSize(horizontal: false, vertical: true)

            if let pendingState {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.right.circle.fill")
                        .accessibilityHidden(true)
                    Text("Next bar: \(pendingState)")
                        .font(.caption.weight(.bold))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(LoopLabTheme.interactiveBlue)
            } else {
                Text("\(target) now: \(currentState)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(LoopLabTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 116, alignment: .topLeading)
        .padding(14)
        .background(
            isRecentBodyMove ? LoopLabTheme.brandTint : LoopLabTheme.secondarySurface,
            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(
                    isRecentBodyMove ? LoopLabTheme.actionBlue.opacity(0.7) : Color.clear,
                    lineWidth: isRecentBodyMove ? 1.5 : 0
                )
        }
        .scaleEffect(reactionScale)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
        .accessibilityIdentifier(identifier)
        .onChange(of: reactionToken) { oldValue, newValue in
            guard newValue != oldValue, newValue > 0, !reduceMotion else { return }
            withAnimation(.spring(response: 0.18, dampingFraction: 0.64)) {
                reactionScale = 1.035
            }
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(180))
                withAnimation(.easeOut(duration: 0.14)) {
                    reactionScale = 1
                }
            }
        }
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
