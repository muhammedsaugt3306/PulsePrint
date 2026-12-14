import SwiftUI
import LoopLabCore

struct LiveJamView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var signalNow = Date().timeIntervalSince1970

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
                liveJamContent(selectedKit: selectedKit)
                    .task(id: sessionID) {
                        await audioController.start(
                            sessionID: sessionID,
                            selectedKit: selectedKit
                        )
                        if mode == .sensing {
                            let now = Date().timeIntervalSince1970
                            signalNow = now
                            audioController.applySensingSnapshot(
                                sensingService.signalSnapshot,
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
        .task(id: "signal-freshness-\(sessionID.uuidString)") {
            guard mode == .sensing else { return }
            while !Task.isCancelled {
                let now = Date().timeIntervalSince1970
                signalNow = now
                audioController.applySensingSnapshot(
                    sensingService.signalSnapshot,
                    now: now
                )
                do {
                    try await Task.sleep(for: .seconds(1))
                } catch {
                    return
                }
            }
        }
        .onChange(of: sensingService.signalSnapshot) { _, snapshot in
            guard mode == .sensing else { return }
            let now = Date().timeIntervalSince1970
            signalNow = now
            audioController.applySensingSnapshot(snapshot, now: now)
        }
        .onDisappear {
            if audioController.activeSessionID == sessionID {
                audioController.stop()
            }
            if mode == .sensing, sensingService.isCaptureActive {
                Task {
                    await sensingService.stop()
                    onSensingStopped()
                }
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                audioController.suspendForBackground()
                if mode == .sensing, sensingService.isCaptureActive {
                    Task {
                        await sensingService.stop()
                        onSensingStopped()
                    }
                }
            }
        }
    }

    private func liveJamContent(selectedKit: SoundKit) -> some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    introduction
                    sessionSummary(selectedKit)
                    instrumentStage
                    playbackSection
                    connectionStatus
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
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(titleText)
                        .font(
                            dynamicTypeSize.isAccessibilitySize
                                ? .headline.weight(.semibold)
                                : .title3.weight(.semibold)
                        )
                        .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                        .background(AccessibleSemanticColors.background(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("liveJam.title")
                        .accessibilityAddTraits(.isHeader)

                    Text(mode == .touchOnly
                         ? "Playing locally. Camera sensing is off."
                         : sensingIntroductionText)
                        .font(.body)
                        .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }

                if canFinish && !dynamicTypeSize.isAccessibilitySize {
                    Spacer(minLength: 8)
                    finishAction
                }
            }

            if canFinish && dynamicTypeSize.isAccessibilitySize {
                finishAction
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }

    private var finishAction: some View {
        Button(action: onFinish) {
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
        .buttonStyle(.plain)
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
            return "Groove playing"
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

    private func sessionSummary(_ selectedKit: SoundKit) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 16) {
                selectedKitLabel(selectedKit)
                Spacer(minLength: 8)
                barPositionLabel
            }

            VStack(alignment: .leading, spacing: 8) {
                selectedKitLabel(selectedKit)
                barPositionLabel
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func selectedKitLabel(_ selectedKit: SoundKit) -> some View {
        Text(selectedKit.rawValue)
            .font(.headline.weight(.semibold))
            .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("liveJam.selectedKit")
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
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .firstTextBaseline) {
                    sectionLabel("GROOVE", identifier: "liveJam.grooveHeading")
                    Spacer(minLength: 8)

                    if let stepNumber = audioController.stepNumber {
                        Text("STEP \(stepNumber) / \(Composition.stepsPerBar)")
                            .font(.caption.weight(.semibold))
                            .monospacedDigit()
                            .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                            .accessibilityIdentifier("liveJam.stepPosition")
                    }
                }

                LiveJamTrackLane(
                    track: .percussion,
                    title: "Drums",
                    systemImage: "music.note",
                    activeSteps: audioController.patternSteps(for: .percussion),
                    currentStep: audioController.transportPosition?.stepIndex,
                    barNumber: audioController.barNumber,
                    totalBars: audioController.totalBars,
                    state: audioController.state,
                    isMuted: audioController.isTrackMuted(.percussion),
                    isSoloed: audioController.isTrackSoloed(.percussion),
                    isSilencedBySolo: audioController.soloedTrack != nil
                        && !audioController.isTrackSoloed(.percussion),
                    isSignalInfluenced: mode == .sensing
                        && audioController.signalAffectedTrack == .percussion,
                    onToggleSolo: { audioController.toggleSolo(.percussion) },
                    onToggleMute: { audioController.toggleMute(.percussion) }
                )

                LiveJamTrackLane(
                    track: .bass,
                    title: "Bass",
                    systemImage: "waveform",
                    activeSteps: audioController.patternSteps(for: .bass),
                    currentStep: audioController.transportPosition?.stepIndex,
                    barNumber: audioController.barNumber,
                    totalBars: audioController.totalBars,
                    state: audioController.state,
                    isMuted: audioController.isTrackMuted(.bass),
                    isSoloed: audioController.isTrackSoloed(.bass),
                    isSilencedBySolo: audioController.soloedTrack != nil
                        && !audioController.isTrackSoloed(.bass),
                    isSignalInfluenced: false,
                    onToggleSolo: { audioController.toggleSolo(.bass) },
                    onToggleMute: { audioController.toggleMute(.bass) }
                )

                LiveJamTrackLane(
                    track: .keys,
                    title: "Keys / melody",
                    systemImage: "pianokeys",
                    activeSteps: audioController.patternSteps(for: .keys),
                    currentStep: audioController.transportPosition?.stepIndex,
                    barNumber: audioController.barNumber,
                    totalBars: audioController.totalBars,
                    state: audioController.state,
                    isMuted: audioController.isTrackMuted(.keys),
                    isSoloed: audioController.isTrackSoloed(.keys),
                    isSilencedBySolo: audioController.soloedTrack != nil
                        && !audioController.isTrackSoloed(.keys),
                    isSignalInfluenced: mode == .sensing
                        && audioController.signalAffectedTrack == .keys,
                    onToggleSolo: { audioController.toggleSolo(.keys) },
                    onToggleMute: { audioController.toggleMute(.keys) }
                )
            }
        }
    }

    private var playbackSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("PLAYBACK", identifier: "liveJam.playbackHeading")

            statusRow(
                title: "Audio",
                value: audioStatusText,
                identifier: "liveJam.audioStatus"
            )

            if let message = audioController.lastFailureMessage {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("liveJam.audioMessage")
            }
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

    private var sensingIntroductionText: String {
        switch sensingService.phase {
        case .running:
            return "Sensing is live. Stable signals appear below."
        case .starting:
            return "Starting sensing. The groove stays playable."
        case .failed:
            return "Sensing needs attention. Touch controls still work."
        case .stopping:
            return "Stopping sensing. The groove stays playable."
        case .configured:
            return "Sensing is off. Touch controls still work."
        }
    }

    private var connectionStatus: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel(
                mode == .sensing ? "LIVE INPUTS" : "SENSING",
                identifier: "liveJam.connectionHeading"
            )
                .padding(.bottom, 2)

            statusRow(
                title: "Camera sensing",
                value: sensingStatusText,
                identifier: "liveJam.cameraStatus"
            )

            if mode == .sensing, sensingService.phase == .running {
                liveSignalRow(
                    systemImage: "heart.fill",
                    title: pulseSignalText,
                    identifier: "liveJam.pulseSignal"
                )
                liveSignalRow(
                    systemImage: "wind",
                    title: breathingSignalText,
                    identifier: "liveJam.breathSignal"
                )

                if sensingService.signalSnapshot.validation?.code != .ok {
                    Text(validationGuidanceText)
                        .font(.footnote)
                        .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("liveJam.sensingGuidance")
                }

                if let message = audioController.lastSignalEffectMessage {
                    Text(message)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(LoopLabTheme.interactiveBlue)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("liveJam.signalEffect")
                        .accessibilityLabel("Applied music change. \(message)")
                }
            }

            if mode == .sensing,
               allowsSensingRestart,
               sensingService.phase != .running,
               sensingService.phase != .starting {
                Button {
                    Task {
                        _ = await onRestartSensing()
                    }
                } label: {
                    Text("Restart camera sensing")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(LoopLabTheme.interactiveBlue)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("liveJam.restartSensing")
                .accessibilityHint("Restarts camera sensing only after you choose this action.")
            }
        }
    }

    private var sensingStatusText: String {
        guard mode == .sensing else {
            return "Off — touch only"
        }

        switch sensingService.phase {
        case .running: return "Live"
        case .starting: return "Starting"
        case .stopping: return "Stopping"
        case .failed: return "Needs attention"
        case .configured: return "Not connected"
        }
    }

    private var pulseSignalText: String {
        guard sensingService.signalSnapshot.validation?.code == .ok,
              let sample = sensingService.signalSnapshot.pulseRate,
              sample.value.isFinite,
              sample.isUsable(
                  at: signalNow,
                  maximumAge: 3,
                  minimumConfidence: 40
              ) else {
            return "Finding pulse…"
        }

        return "Pulse \(Int(sample.value.rounded())) BPM → Drums"
    }

    private var breathingSignalText: String {
        guard sensingService.signalSnapshot.validation?.code == .ok,
              let sample = sensingService.signalSnapshot.breathingRate,
              sample.value.isFinite,
              sample.isUsable(
                  at: signalNow,
                  maximumAge: 3,
                  minimumConfidence: 40
              ) else {
            return "Finding breath…"
        }

        return "Breath \(Int(sample.value.rounded()))/min → Keys"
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

    private func liveSignalRow(
        systemImage: String,
        title: String,
        identifier: String
    ) -> some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(LoopLabTheme.interactiveBlue)
                .frame(width: 24)
                .accessibilityHidden(true)

            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier(identifier)
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
    }

    private func statusRow(
        title: String,
        value: String,
        identifier: String
    ) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 16) {
            Text(title)
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
            Spacer(minLength: 8)
            Text(value)
                .font(.body.weight(.semibold))
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .multilineTextAlignment(.trailing)
                .accessibilityIdentifier(identifier)
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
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
        Button(action: action) {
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

    let track: InstrumentTrack
    let title: String
    let systemImage: String
    let activeSteps: [Int]
    let currentStep: Int?
    let barNumber: Int?
    let totalBars: Int
    let state: LiveJamAudioController.State
    let isMuted: Bool
    let isSoloed: Bool
    let isSilencedBySolo: Bool
    let isSignalInfluenced: Bool
    let onToggleSolo: () -> Void
    let onToggleMute: () -> Void

    private var activeStepSet: Set<Int> {
        Set(activeSteps)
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
            "\(activeSteps.count) active steps in this bar",
            isMuted
                ? "Muted"
                : (isSoloed
                    ? "Soloed"
                    : (isSilencedBySolo ? "Silenced by solo" : stateDescription))
        ]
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
                .frame(width: 34, height: 34)
                .background(
                    LoopLabTheme.brandTint,
                    in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                )
                .accessibilityHidden(true)

            Text(title)
                .font(.headline)
                .foregroundStyle(
                    isMuted || isSilencedBySolo
                        ? LoopLabTheme.secondaryText
                        : (
                            isSignalInfluenced
                                ? LoopLabTheme.interactiveBlue
                                : LoopLabTheme.primaryText
                        )
                )
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var trackControls: some View {
        HStack(spacing: 2) {
            Button(action: onToggleSolo) {
                Text(isSoloed ? "Unsolo" : "Solo")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(
                        isSoloed ? LoopLabTheme.primaryText : LoopLabTheme.interactiveBlue
                    )
                    .frame(minWidth: 60, minHeight: 44)
                    .background(
                        isSoloed ? LoopLabTheme.brandTint : Color.clear,
                        in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                    )
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(!mixingControlsEnabled)
            .accessibilityLabel(isSoloed ? "Unsolo \(title)" : "Solo \(title)")
            .accessibilityValue(isSoloed ? "Soloed" : "Not soloed")
            .accessibilityAddTraits(isSoloed ? .isSelected : [])
            .accessibilityIdentifier("liveJam.solo.\(track.rawValue)")

            Button(action: onToggleMute) {
                Text(isMuted ? "Unmute" : "Mute")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .frame(minWidth: 64, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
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

            HStack(spacing: 7) {
                ForEach(0..<4, id: \.self) { beat in
                    HStack(spacing: 3) {
                        ForEach(0..<4, id: \.self) { localStep in
                            let step = beat * 4 + localStep
                            let isEvent = activeStepSet.contains(step)
                            let isPlayhead = currentStep == step

                            RoundedRectangle(cornerRadius: 3, style: .continuous)
                                .fill(
                                    isPlayhead
                                        ? (
                                            isEvent && !isMuted && !isSilencedBySolo
                                                ? LoopLabTheme.actionBlue
                                                : LoopLabTheme.brandTint
                                        )
                                        : (
                                            isEvent && !isMuted && !isSilencedBySolo
                                                ? LoopLabTheme.interactiveBlue.opacity(0.68)
                                                : LoopLabTheme.secondarySurface
                                        )
                                )
                                .frame(maxWidth: .infinity)
                                .frame(height: 14)
                                .overlay {
                                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                                        .stroke(
                                            isPlayhead ? LoopLabTheme.actionBlue : Color.clear,
                                            lineWidth: isPlayhead ? 2 : 0
                                        )
                                }
                                .accessibilityHidden(true)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(title) pattern")
            .accessibilityValue(laneAccessibilityValue)
            .accessibilityIdentifier("liveJam.track.\(track.rawValue)")
        }
        .padding(.vertical, 2)
    }
}

private struct LiveJamTransportButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(Color.white)
            .background(
                configuration.isPressed ? LoopLabTheme.pressedBlue : LoopLabTheme.actionBlue,
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
    }
}
