import SwiftUI
import UIKit
import LoopLabCore

struct LiveJamView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @AppStorage(LoopLabInteractionPreferences.hapticsEnabledKey)
    private var hapticsEnabled = true
    @State private var signalNow = Date().timeIntervalSince1970
    @State private var displayedSnapshot = SensingSignalSnapshot(
        pulseRate: nil, breathingRate: nil, chestTrace: nil,
        abdomenTrace: nil, expression: nil, validation: nil
    )
#if DEBUG
    @State private var layoutFixturePhase = 0
    private var usesLayoutFixture: Bool {
        ProcessInfo.processInfo.environment["LOOPLAB_UI_TEST_MODE"] == "readiness-ready"
            && ProcessInfo.processInfo.arguments.contains("-LOOPLAB_UI_TEST_SIGNAL_TRANSITIONS")
    }
#endif
    @State private var signalHistory: SensingSignalHistorySnapshot?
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
                paletteID: activeSession?.selectedKit?.paletteID ?? .afroGroove,
                sensingService: sensingService, mode: mode
            )
        }
#if DEBUG
        .toolbar {
            if mode == .sensing {
                ToolbarItem(placement: .topBarTrailing) { signalInspectorButton }
            }
        }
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
            var lastProfileUpdate: TimeInterval = 0
            while !Task.isCancelled {
                let now = Date().timeIntervalSince1970
                let snapshot = sensingService.latestSnapshot()
                let chestSamples = sensingService.chestTraceSamples(
                    after: audioController.lastProcessedChestTraceTimestamp
                )
                let abdomenSamples = sensingService.abdomenTraceSamples(
                    after: audioController.lastProcessedAbdomenTraceTimestamp
                )
                audioController.applySensingSnapshot(
                    snapshot, chestTraceSamples: chestSamples,
                    abdomenTraceSamples: abdomenSamples, now: now
                )
                displayedSnapshot = snapshot
                signalNow = now
                // History projections and profile construction are bounded
                // independently of the faster audio-input sampling.
                if now - lastProfileUpdate >= 1 {
                    lastProfileUpdate = now
                    let history = sensingService.signalHistorySnapshot()
                    signalHistory = history
                    audioController.updateAdaptiveProfile(BodySessionMusicProfiler().makeProfile(
                        snapshot: snapshot, history: history, now: now
                    ).flatMap { hasFreshMusicalInput ? $0 : nil }, now: now)
                }
                do { try await Task.sleep(for: .milliseconds(500)) }
                catch { return }
            }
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
                VStack(alignment: .leading, spacing: 13) {
                    sessionSummary(selectedKit, profile: profile)
                    if horizontalSizeClass == .regular && !dynamicTypeSize.isAccessibilitySize && mode == .sensing {
                        HStack(alignment: .top, spacing: 28) {
                            VStack(alignment: .leading, spacing: 10) {
                                performanceSignalStage
                                latestMove
                                compactRecovery
                            }
                            .frame(maxWidth: 340, alignment: .leading)
                            instrumentStage
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    } else {
                        performanceSignalStage
                        latestMove
                        instrumentStage
                        compactRecovery
                    }
                }
                .frame(maxWidth: horizontalSizeClass == .regular ? 940 : 560, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.top, 9)
                .padding(.bottom, 16)
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .background(AccessibleSemanticColors.background(for: colorScheme))
            }
            .frame(maxHeight: .infinity)
            .background(AccessibleSemanticColors.background(for: colorScheme))
            .scrollIndicators(.hidden)
            .accessibilityIdentifier("liveJam.scroll")

            // Reserve actual layout space for transport so enlarged content
            // cannot extend behind the footer on compact screens.
            playbackControls
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AccessibleSemanticColors.background(for: colorScheme))
    }

    private var finishAction: some View {
        Button {
            mediumImpactFeedbackToken += 1
            onFinish()
        } label: {
            Text("Finish jam")
                .font(.headline)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 48)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
        }
        .buttonStyle(LiveJamTransportButtonStyle())
        .accessibilityIdentifier("liveJam.finish")
        .accessibilityHint("Ends this jam and opens the result to save or share.")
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
        VStack(alignment: .leading, spacing: 5) {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 5) {
                    selectedKitLabel(selectedKit, profile: profile)
                    barPositionLabel
                }
            } else {
                HStack(alignment: .top, spacing: 10) {
                    selectedKitLabel(selectedKit, profile: profile)
                        .layoutPriority(1)
                    Spacer(minLength: 4)
                    barPositionLabel
                }
            }
            // Live signals already identify the running sensing session. Keep
            // status text when it matters (touch-only, waiting, or paused).
            // Reserve a stable transport status row throughout the jam.
            Group {
                if dynamicTypeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 4) {
                        playbackStatusBadge
                        if mode != .sensing { sensingStatusBadge }
                    }
                } else {
                    HStack(spacing: 7) {
                        playbackStatusBadge
                        Spacer(minLength: 4)
                        if mode != .sensing { sensingStatusBadge }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func selectedKitLabel(
        _ selectedKit: SoundKit,
        profile: AfroGrooveProfile
    ) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(selectedKit.rawValue)
                .font(.title2.weight(.bold))
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("liveJam.selectedKit")
            Text("\(profile.title) · \(Int((audioController.activeComposition?.tempoBPM ?? profile.tempoBPM).rounded())) BPM")
                .font(.subheadline)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("liveJam.profileTempo")
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var barPositionLabel: some View {
        if let barNumber = audioController.barNumber {
            Text("Bar \(barNumber) / \(audioController.totalBars)")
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
            VStack(alignment: .leading, spacing: 0) {
                Divider().padding(.bottom, 10)
                Group {
                    if dynamicTypeSize.isAccessibilitySize {
                        VStack(alignment: .leading, spacing: 4) {
                            sectionLabel("Instruments", identifier: "liveJam.grooveHeading")
                            beatPositionLabel
                        }
                    } else {
                        HStack(alignment: .firstTextBaseline) {
                            sectionLabel("Instruments", identifier: "liveJam.grooveHeading")
                            Spacer(minLength: 6)
                            beatPositionLabel
                        }
                    }
                }
                .padding(.bottom, 6)

                instrumentRow(.percussion, title: "Drums", icon: "drum",
                              variation: audioController.drumPatternLabel,
                              pending: audioController.pendingDrumPatternLabel)
                Divider().padding(.vertical, 3)
                instrumentRow(.bass, title: "Bass", icon: "guitars",
                              variation: audioController.bassPhraseLabel,
                              pending: audioController.pendingBassPhraseLabel)
                Divider().padding(.vertical, 3)
                instrumentRow(.keys, title: "Keys", icon: "pianokeys",
                              variation: audioController.keysEnergyLabel,
                              pending: audioController.pendingKeysEnergyLabel)
            }
        }
    }

    private func instrumentRow(
        _ track: InstrumentTrack, title: String, icon: String,
        variation: String, pending: String?
    ) -> some View {
        LiveJamTrackLane(
            track: track, title: title, systemImage: icon,
            variationLabel: variation, pendingVariationLabel: pending,
            events: audioController.patternEvents(for: track),
            currentStep: audioController.transportPosition?.stepIndex,
            state: audioController.state,
            isMuted: audioController.isTrackMuted(track),
            isSoloed: audioController.isTrackSoloed(track),
            isSilencedBySolo: audioController.soloedTrack != nil && !audioController.isTrackSoloed(track),
            isSignalInfluenced: mode == .sensing && reactionSourceIsFresh
                && audioController.signalAffectedTrack == track,
            onOpenEditor: { focusedTrack = track }
        )
    }

    @ViewBuilder
    private var beatPositionLabel: some View {
        if let beatNumber = audioController.beatNumber {
            Text("Beat \(beatNumber) / 4")
                .font(.caption.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(LoopLabTheme.interactiveBlue)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("liveJam.beatPosition")
        }
    }

    @ViewBuilder
    private var performanceSignalStage: some View {
        if mode == .sensing {
            VStack(alignment: .leading, spacing: 7) {
                if dynamicTypeSize.isAccessibilitySize {
                    // Give the heading and connection status first reading
                    // order; keep the camera with the same signal stage.
                    signalHeading
                    cameraFraming
                    signalMeasurements
                } else {
                    HStack(alignment: .center, spacing: 12) {
                        cameraFraming.frame(width: 125)
                        signalReadouts.frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                Text(sensingService.phase == .running
                     ? (displayedSnapshot.validation?.code == .ok ? "Face and chest in view" : validationGuidanceText)
                     : (sensingService.lastFailure?.message ?? "Camera signals unavailable"))
                    .font(.footnote)
                    .foregroundStyle(LoopLabTheme.secondaryText)
                    .modifier(StableSignalGuidance())
                    .accessibilityIdentifier("liveJam.sensingGuidance")
#if DEBUG
                if usesLayoutFixture {
                    Button("UI layout fixture — next state") {
                        layoutFixturePhase = (layoutFixturePhase + 1) % 4
                    }
                    .font(.caption)
                    .frame(minHeight: 44)
                    .accessibilityIdentifier("liveJam.layoutFixtureNext")
                }
#endif
            }
        }
    }

    private var cameraFraming: some View {
        let ready = sensingService.phase == .running && hasFreshMusicalInput
        return ZStack {
            ConsentedCameraPreview(service: sensingService, height: 115, circular: true)
                .frame(width: 115)
            // Static framing segments encode quality, never fabricated pulse.
            ForEach(0..<6, id: \.self) { index in
                Circle()
                    .trim(from: 0, to: 0.146)
                    .stroke(
                        ready && index == 0 ? Color.green
                            : (sensingService.phase == .running ? LoopLabTheme.interactiveBlue : LoopLabTheme.secondaryText.opacity(0.45)),
                        style: StrokeStyle(lineWidth: 3, lineCap: .round)
                    )
                    .rotationEffect(.degrees(Double(index) * 60 - 90))
                    .frame(width: 123, height: 123)
                    .accessibilityHidden(true)
            }
        }
        .frame(width: 125, height: 125)
        .frame(maxWidth: .infinity)
    }

    private var signalReadouts: some View {
        VStack(alignment: .leading, spacing: 5) {
            signalHeading
            signalMeasurements
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var signalHeading: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .center, spacing: 5) {
                Circle()
                    .fill(hasFreshMusicalInput ? Color.green : LoopLabTheme.secondaryText)
                    .frame(width: 8, height: 8)
                    .accessibilityHidden(true)
                Text("Live signals")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .background(AccessibleSemanticColors.background(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("liveJam.connectionHeading")
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
            }
            Group {
                Text(sensingStatusText)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                    .background(AccessibleSemanticColors.background(for: colorScheme))
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                    .minimumScaleFactor(0.8)
                    .accessibilityIdentifier("liveJam.cameraStatus")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var signalMeasurements: some View {
        var pulse = pulseChipValue
        var breath = breathingChipValue
        var chest = chestMovementChipValue
        var abdomen = abdomenMovementChipValue
        var expression = expressionChipValue
#if DEBUG
        if usesLayoutFixture {
            pulse = ["Finding pulse", "72 BPM", "105 BPM", "Unavailable"][layoutFixturePhase]
            breath = ["Finding breath", "12 / min", "24 / min", "Unavailable"][layoutFixturePhase]
            chest = ["Movement warming up", "Live", "Live", "Unavailable"][layoutFixturePhase]
            abdomen = chest
            expression = ["Waiting", "Smile", "Surprise", "Waiting"][layoutFixturePhase]
        }
#endif
        return LiveJamSignalStrip(
            pulseValue: pulse, breathValue: breath, chestValue: chest,
            abdomenValue: abdomen, expressionValue: expression,
            chestTrace: signalHistory?.chestTrace ?? [],
            abdomenTrace: signalHistory?.abdomenTrace ?? [],
            now: signalNow
        ).equatable()
    }

    private var expressionChipValue: String {
        let now = signalNow
        guard sensingService.phase == .running,
              displayedSnapshot.validation?.blocks(.expressions) == false,
              let expression = displayedSnapshot.expression,
              expression.stable,
              now >= expression.timestamp,
              now - expression.timestamp <= 2,
              let score = expression.topScore, score.confidence >= 75 else {
            return "Waiting"
        }
        switch score.kind {
        case .happy: return "Smile"
        case .surprise: return "Surprise"
        case .neutral: return "Neutral"
        default: return "Other"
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
                .accessibilityLabel(audioStatusText)
                .accessibilityIdentifier("liveJam.audioStatus")
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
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
        guard displayedSnapshot.validation?.blocks(.pulseRate) == false else {
            return "Position camera"
        }
        guard let sample = displayedSnapshot.pulseRate,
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
        guard displayedSnapshot.validation?.blocks(.breathingRate) == false else {
            return "Position camera"
        }
        guard let sample = displayedSnapshot.breathingRate,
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
        guard displayedSnapshot.validation?.blocks(.chestBreathing) == false else {
            return "Position camera"
        }
        guard displayedSnapshot.validation?.blocks(.breathingRate) == false else {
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
        guard displayedSnapshot.validation?.blocks(.abdomenBreathing) == false else {
            return "Position camera"
        }
        guard displayedSnapshot.validation?.blocks(.breathingRate) == false else {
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

    /// A previous source is highlighted only while its own channel remains
    /// usable. Another valid metric cannot make a lost channel appear live.
    private var reactionSourceIsFresh: Bool {
        switch audioController.lastChangeSource {
        case .pulse: return pulseChipValue.hasSuffix("BPM")
        case .breath: return breathingChipValue.hasSuffix("/ min")
        case .chest: return chestMovementChipValue == "Live"
        case .abdomen: return abdomenMovementChipValue == "Live"
        case .expression: return expressionChipValue != "Waiting" && sensingService.phase == .running
        case .touch, nil: return false
        }
    }

    private var reactionText: String? {
        guard let message = audioController.lastSignalEffectMessage else { return nil }
        switch audioController.lastChangeSource {
        case .pulse where reactionSourceIsFresh:
            return "Pulse → Drums \(audioController.drumPatternLabel.lowercased())"
        case .breath where reactionSourceIsFresh:
            return "Breath → Keys \(audioController.keysEnergyLabel.lowercased())"
        case .chest where reactionSourceIsFresh:
            return "Chest → Keys tone"
        case .abdomen where reactionSourceIsFresh:
            return "Abdomen → Bass \(audioController.bassPhraseLabel.lowercased())"
        case .expression where reactionSourceIsFresh:
            if audioController.lastExpressionCommand == .spark { return "Surprise → Drum fill" }
            if audioController.lastExpressionCommand == .lift { return "Smile → Keys lifted" }
            return message
        case .touch, nil:
            return message
        default:
            return nil
        }
    }

    @ViewBuilder
    private var latestMove: some View {
        if let reactionText = reactionText ?? (mode == .sensing ? "Listening for musical changes" : nil) {
            HStack(alignment: .center, spacing: 8) {
                Image(systemName: audioController.lastChangeSource == .touch ? "hand.tap.fill" : "music.note")
                    .font(.body.weight(.semibold))
                    .accessibilityHidden(true)
                Text(reactionText)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 0)
            }
            .foregroundStyle(LoopLabTheme.interactiveBlue)
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(LoopLabTheme.brandTint, in: RoundedRectangle(cornerRadius: 10))
            .accessibilityIdentifier("liveJam.signalEffect")
            .accessibilityLabel(reactionText)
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
        guard mode == .sensing, sensingService.phase == .running else { return false }
        let snapshot = displayedSnapshot
        let pulseLive = snapshot.validation?.blocks(.pulseRate) == false
            && snapshot.pulseRate?.value.isFinite == true
            && snapshot.pulseRate?.isUsable(at: signalNow, maximumAge: 3, minimumConfidence: 40) == true
        let breathLive = snapshot.validation?.blocks(.breathingRate) == false
            && snapshot.breathingRate?.value.isFinite == true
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
        return pulseLive || breathLive || chestLive || abdomenLive || expressionChipValue != "Waiting"
    }

    private var validationGuidanceText: String {
        guard let validation = displayedSnapshot.validation else {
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
            .font(.headline.weight(.semibold))
            .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
            .background(AccessibleSemanticColors.background(for: colorScheme))
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier(identifier)
            .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder
    private var playbackControls: some View {
        VStack(spacing: 0) {
            if canFinish {
                Group {
                    if dynamicTypeSize.isAccessibilitySize {
                        // Do not negotiate a compressed two-column label at AX sizes.
                        VStack(spacing: 6) {
                            playPauseAction
                            finishAction
                        }
                    } else {
                        ViewThatFits(in: .horizontal) {
                            HStack(spacing: 10) {
                                playPauseAction
                                finishAction
                            }
                            VStack(spacing: 8) {
                                playPauseAction
                                finishAction
                            }
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
                .frame(maxWidth: 608)
                .frame(maxWidth: .infinity)
            } else {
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
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
            case .idle:
                EmptyView()
            }
            }
        }
        .background(AccessibleSemanticColors.background(for: colorScheme))
    }

    private var playPauseAction: some View {
        let paused = audioController.state == .paused
        return Button {
            lightImpactFeedbackToken += 1
            if paused { Task { await audioController.resume() } }
            else { audioController.pause() }
        } label: {
            if dynamicTypeSize.isAccessibilitySize {
                Label(paused ? "Resume" : "Pause", systemImage: paused ? "play.fill" : "pause.fill")
                    .font(.body.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .padding(.vertical, 5)
                    .background(LoopLabTheme.brandTint, in: RoundedRectangle(cornerRadius: 14))
            } else {
                Image(systemName: paused ? "play.fill" : "pause.fill")
                    .font(.title3.weight(.semibold))
                    .frame(width: 52, height: 52)
                    .overlay { Circle().strokeBorder(LoopLabTheme.interactiveBlue, lineWidth: 1.5) }
            }
        }
        .foregroundStyle(LoopLabTheme.interactiveBlue)
        .buttonStyle(LoopLabPressButtonStyle())
        .accessibilityLabel(paused ? "Resume groove" : "Pause groove")
        .accessibilityIdentifier(paused ? "liveJam.resume" : "liveJam.pause")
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
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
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

    let track: InstrumentTrack
    let title: String
    let systemImage: String
    let variationLabel: String
    let pendingVariationLabel: String?
    let events: [MusicalEvent]
    let currentStep: Int?
    let state: LiveJamAudioController.State
    let isMuted: Bool
    let isSoloed: Bool
    let isSilencedBySolo: Bool
    let isSignalInfluenced: Bool
    let onOpenEditor: () -> Void

    private var audible: Bool { !isMuted && !isSilencedBySolo }
    private var status: String {
        if isMuted { return "Muted" }
        if isSilencedBySolo { return "Silenced by solo" }
        if isSoloed { return "Soloed" }
        return variationLabel
    }
    private var accessibilityState: String {
        var parts = [variationLabel, "\(Set(events.map(\.step)).count) active steps in this bar"]
        if status != variationLabel { parts.append(status) }
        if let pendingVariationLabel, pendingVariationLabel != variationLabel {
            parts.append("Upcoming: \(pendingVariationLabel)")
        }
        if isSignalInfluenced && audible { parts.append("Live signal changed this track") }
        return parts.joined(separator: ". ")
    }

    var body: some View {
        Button(action: onOpenEditor) {
            Group {
                if dynamicTypeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 7) {
                        HStack { identity; Spacer(minLength: 3); chevron }
                        rhythmRail
                    }
                } else {
                    HStack(alignment: .center, spacing: 9) {
                        identity
                            .frame(minWidth: 101, alignment: .leading)
                        rhythmRail
                        chevron
                    }
                }
            }
            .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                isSignalInfluenced && audible ? LoopLabTheme.brandTint : Color.clear,
                in: RoundedRectangle(cornerRadius: 10)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(LoopLabPressButtonStyle(pressedScale: 0.98))
        .accessibilityLabel("Open \(title) instrument controls")
        .accessibilityValue(accessibilityState)
        .accessibilityHint("Shows individual sound voices, arrangement, Mute and Solo.")
        .accessibilityIdentifier("liveJam.editor.\(track.rawValue)")
    }

    private var identity: some View {
        HStack(alignment: .center, spacing: 7) {
            Image(systemName: UIImage(systemName: systemImage) != nil ? systemImage : "circle.grid.3x3")
                .font(.system(size: 21, weight: .medium))
                .foregroundStyle(LoopLabTheme.interactiveBlue)
                .frame(width: 28)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(audible ? LoopLabTheme.primaryText : LoopLabTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                Text(status)
                    .font(.caption)
                    .foregroundStyle(LoopLabTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .layoutPriority(1)
    }

    private var chevron: some View {
        Image(systemName: "chevron.right")
            .font(.caption.weight(.semibold))
            .foregroundStyle(LoopLabTheme.secondaryText)
            .accessibilityHidden(true)
    }

    private var rhythmRail: some View {
        HStack(spacing: 4) {
            ForEach(0..<4, id: \.self) { beat in
                HStack(spacing: 2) {
                    ForEach(0..<4, id: \.self) { localStep in
                        let step = beat * 4 + localStep
                        let hit = events.contains { $0.step == step } && audible
                        let sounding = hit && state == .playing && currentStep == step
                        Capsule()
                            .fill(hit ? LoopLabTheme.interactiveBlue : LoopLabTheme.secondaryText.opacity(0.17))
                            .frame(maxWidth: .infinity)
                            .frame(height: sounding ? 22 : (hit ? 17 : 14))
                            .opacity(sounding ? 1 : (hit ? 0.8 : 1))
                    }
                }
                .frame(maxWidth: .infinity)
                if beat != 3 {
                    Rectangle()
                        .fill(LoopLabTheme.secondaryText.opacity(0.20))
                        .frame(width: 1, height: 22)
                }
            }
        }
        .frame(height: 24)
        .accessibilityHidden(true)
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
