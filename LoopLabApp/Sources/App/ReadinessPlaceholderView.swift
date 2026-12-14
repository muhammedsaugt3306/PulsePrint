import SwiftUI
import UIKit

struct ReadinessView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @State private var showsPrivacyDetails = false

    @Bindable var sessionStore: JamSessionStore
    @Bindable var readinessStore: ReadinessStore
    @Bindable var sensingService: SmartSpectraSensingService

    let sessionID: UUID
    let onEnableSensing: () async -> Bool
    let onRefreshCameraAuthorization: () -> Void
    let onStopSensing: () async -> Void
    let onContinue: () -> Void
    let onContinueWithoutSensing: () -> Void

    private enum Stage {
        case choose
        case connecting
        case position
        case ready
        case recovery
    }

    private var activeSession: JamSession? {
        guard let session = sessionStore.currentSession, session.id == sessionID else {
            return nil
        }
        return session
    }

    private var stage: Stage {
        if readinessStore.state.usesUITestFixture {
            return readinessStore.state.canContinue ? .ready : .choose
        }

        if readinessStore.state.isStarting {
            return .connecting
        }

        switch readinessStore.state.cameraAccess {
        case .denied, .restricted:
            return .recovery
        default:
            break
        }

        if case .failed = readinessStore.state.sensing {
            return .recovery
        }

        if readinessStore.state.canContinue {
            return sensingService.signalSnapshot.validation?.code == .ok
                ? .ready
                : .position
        }

        return .choose
    }

    private var canEnterSensingJam: Bool {
        if readinessStore.state.usesUITestFixture {
            return readinessStore.state.canContinue
        }

        return readinessStore.state.canContinue
            && sensingService.phase == .running
            && sensingService.signalSnapshot.validation?.code == .ok
    }

    var body: some View {
        Group {
            if let session = activeSession, let selectedKit = session.selectedKit {
                readinessContent(
                    selectedKit: selectedKit,
                    profile: session.selectedProfile ?? .bounce
                )
            } else {
                unavailableContent
            }
        }
        .navigationTitle("Camera Setup")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                onRefreshCameraAuthorization()
            } else if !readinessStore.state.usesUITestFixture,
                      sensingService.phase != .configured {
                Task {
                    await onStopSensing()
                }
            }
        }
        .sheet(isPresented: $showsPrivacyDetails) {
            privacyDetails
        }
    }

    private func readinessContent(
        selectedKit: SoundKit,
        profile: AfroGrooveProfile
    ) -> some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        progressHeader
                            .id("readiness.introduction")
                        stageContent
                        selectedJam(selectedKit: selectedKit, profile: profile)
                    }
                    .frame(maxWidth: 560, alignment: .leading)
                    .padding(.horizontal, 24)
                    .padding(.top, 18)
                    .padding(.bottom, 24)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                }
                .id(sessionID)
                .task {
                    await Task.yield()
                    proxy.scrollTo("readiness.introduction", anchor: .top)
                }
                .frame(maxHeight: .infinity)
                .background(AccessibleSemanticColors.background(for: colorScheme))
                .scrollIndicators(.hidden)
                .accessibilityIdentifier("readiness.scroll")
            }

            actionFooter
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AccessibleSemanticColors.background(for: colorScheme))
    }

    private var progressHeader: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                stageDot(systemImage: "camera.fill", isActive: true)
                stageConnector(isActive: stage != .choose)
                stageDot(
                    systemImage: "viewfinder",
                    isActive: stage == .position || stage == .ready
                )
                stageConnector(isActive: stage == .ready)
                stageDot(systemImage: "music.note", isActive: stage == .ready)
            }
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 5) {
                Text(stageTitle)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("readiness.introductionHeading")
                    .accessibilityAddTraits(.isHeader)

                Text(stageSubtitle)
                    .font(.body)
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("readiness.introductionExplanation")
            }
        }
    }

    @ViewBuilder
    private var stageContent: some View {
        switch stage {
        case .choose:
            chooseSensing
        case .connecting:
            connectingSensing
        case .position:
            positioning
        case .ready:
            readyState
        case .recovery:
            recoveryState
        }
    }

    private var chooseSensing: some View {
        VStack(alignment: .leading, spacing: 14) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    influenceRow(
                        systemImage: "heart.fill",
                        title: "Pulse",
                        outcome: "changes the drum pattern"
                    )
                    influenceRow(
                        systemImage: "wind",
                        title: "Breath",
                        outcome: "shapes the keys"
                    )
                }

                VStack(spacing: 10) {
                    influenceRow(
                        systemImage: "heart.fill",
                        title: "Pulse",
                        outcome: "changes the drum pattern"
                    )
                    influenceRow(
                        systemImage: "wind",
                        title: "Breath",
                        outcome: "shapes the keys"
                    )
                }
            }

            Button {
                Task { _ = await onEnableSensing() }
            } label: {
                Label("Enable camera sensing", systemImage: "camera.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 50)
            }
            .buttonStyle(ReadinessPrimaryButtonStyle(isEnabled: true))
            .disabled(readinessStore.state.isStarting)
            .accessibilityIdentifier("readiness.enableSensing")
            .accessibilityHint("Requests camera permission if needed, then starts live sensing for this jam.")

            Button {
                showsPrivacyDetails = true
            } label: {
                Label("How camera data is used", systemImage: "lock.shield")
                    .font(.subheadline.weight(.semibold))
                    .frame(minHeight: 44)
            }
            .buttonStyle(.plain)
            .foregroundStyle(LoopLabTheme.interactiveBlue)
            .accessibilityIdentifier("readiness.privacyDetails")

            Text("Camera is off")
                .font(.caption)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .accessibilityIdentifier("readiness.cameraNotStarted")

            Text("Sensing starts only when you tap Enable.")
                .font(.caption)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .accessibilityIdentifier("readiness.integrationPending")
        }
    }

    private var connectingSensing: some View {
        VStack(spacing: 18) {
            ProgressView()
                .controlSize(.large)
                .tint(LoopLabTheme.interactiveBlue)

            Text(
                sensingService.phase == .retrying
                    ? "Reconnecting camera…"
                    : "Connecting camera…"
            )
            .font(.headline)

            Text(
                "Attempt \(max(sensingService.connectionAttempt, 1)) of \(sensingService.maximumConnectionAttempts)"
            )
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(LoopLabTheme.interactiveBlue)
            .accessibilityIdentifier("readiness.connectionAttempt")

            Text("Touch-only play stays available if sensing cannot connect.")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
        }
        .frame(maxWidth: .infinity, minHeight: 180)
        .accessibilityElement(children: .combine)
    }

    private var positioning: some View {
        VStack(alignment: .leading, spacing: 16) {
            positionHero

            VStack(alignment: .leading, spacing: 8) {
                positioningRow(
                    systemImage: "person.crop.rectangle",
                    title: "Face + upper chest",
                    detail: "Keep both comfortably in frame."
                )
                positioningRow(
                    systemImage: "iphone",
                    title: "Keep still",
                    detail: "Rest the phone if you can."
                )
                positioningRow(
                    systemImage: "sun.max.fill",
                    title: "Even light",
                    detail: "Avoid a bright window behind you."
                )
            }

            if let validation = sensingService.signalSnapshot.validation,
               validation.code != .ok {
                Label(
                    validationGuidanceText(for: validation.code),
                    systemImage: "viewfinder"
                )
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(LoopLabTheme.interactiveBlue)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("readiness.validationGuidance")
            }

            Text("Camera connected")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .accessibilityIdentifier("readiness.sensingReady")
        }
    }

    private var positionHero: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(LoopLabTheme.brandTint)
                .frame(height: 178)

            VStack(spacing: 12) {
                Image(systemName: "person.crop.rectangle")
                    .font(.system(size: 54, weight: .regular))
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .accessibilityHidden(true)
                Text("Get in frame")
                    .font(.title3.weight(.semibold))
                Text("We’ll unlock Continue when framing is valid.")
                    .font(.subheadline)
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
            }
            .padding()
        }
        .accessibilityElement(children: .combine)
    }

    private var readyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64, weight: .semibold))
                .foregroundStyle(LoopLabTheme.interactiveBlue)
                .accessibilityHidden(true)

            Text("Ready to jam")
                .font(.title2.weight(.semibold))
                .accessibilityIdentifier("readiness.sensingReady")

            Text("Your camera is framed. Live signals can now shape the music.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)

            if readinessStore.state.usesUITestFixture {
                Text("UI TEST FIXTURE — no camera or SmartSpectra session is running.")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("readiness.fixtureNotice")
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
    }

    @ViewBuilder
    private var recoveryState: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label(recoveryTitle, systemImage: "exclamationmark.triangle.fill")
                .font(.title3.weight(.semibold))
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))

            Text(recoveryMessage)
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("readiness.sensingFailure")

            if readinessStore.state.cameraAccess == .denied {
                Button {
                    guard let settingsURL = URL(string: UIApplication.openSettingsURLString) else {
                        return
                    }
                    openURL(settingsURL)
                } label: {
                    Label("Open Camera Settings", systemImage: "gear")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 50)
                }
                .buttonStyle(.bordered)
                .tint(LoopLabTheme.interactiveBlue)
                .accessibilityIdentifier("readiness.openCameraSettings")
            } else if readinessStore.state.cameraAccess != .restricted {
                Button {
                    Task { _ = await onEnableSensing() }
                } label: {
                    Label("Try camera again", systemImage: "arrow.clockwise")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 50)
                }
                .buttonStyle(.bordered)
                .tint(LoopLabTheme.interactiveBlue)
                .accessibilityIdentifier("readiness.enableSensing")
            }
        }
    }

    private func selectedJam(
        selectedKit: SoundKit,
        profile: AfroGrooveProfile
    ) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                Image(systemName: "music.note.house.fill")
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .accessibilityHidden(true)

                Text("\(selectedKit.rawValue) · \(profile.title)")
                    .font(.subheadline.weight(.semibold))
                    .accessibilityIdentifier("readiness.selectedKit")

                Spacer(minLength: 8)

                Text(profile.subtitle)
                    .font(.caption)
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
            }

            VStack(alignment: .leading, spacing: 4) {
                Label("\(selectedKit.rawValue) · \(profile.title)", systemImage: "music.note.house.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .accessibilityIdentifier("readiness.selectedKit")
                Text(profile.subtitle)
                    .font(.caption)
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
            }
        }
        .padding(.horizontal, 12)
        .frame(minHeight: 46)
        .background(
            LoopLabTheme.secondarySurface,
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
    }

    private func influenceRow(
        systemImage: String,
        title: String,
        outcome: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: systemImage)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(LoopLabTheme.interactiveBlue)
                .accessibilityHidden(true)
            Text(title)
                .font(.headline)
            Text(outcome)
                .font(.caption)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 106, alignment: .topLeading)
        .background(
            LoopLabTheme.secondarySurface,
            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
        )
    }

    private func positioningRow(
        systemImage: String,
        title: String,
        detail: String
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(LoopLabTheme.interactiveBlue)
                .frame(width: 34, height: 34)
                .background(
                    LoopLabTheme.brandTint,
                    in: RoundedRectangle(cornerRadius: 9, style: .continuous)
                )
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.headline)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
    }

    private func stageDot(systemImage: String, isActive: Bool) -> some View {
        Image(systemName: systemImage)
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(isActive ? Color.white : LoopLabTheme.interactiveBlue)
            .frame(width: 32, height: 32)
            .background(
                isActive ? LoopLabTheme.actionBlue : LoopLabTheme.brandTint,
                in: Circle()
            )
    }

    private func stageConnector(isActive: Bool) -> some View {
        Capsule()
            .fill(isActive ? LoopLabTheme.actionBlue : LoopLabTheme.secondarySurface)
            .frame(maxWidth: .infinity)
            .frame(height: 3)
    }

    private var actionFooter: some View {
        VStack(spacing: 2) {
            Button(action: onContinue) {
                Label("Start Live Jam", systemImage: "play.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 50)
            }
            .buttonStyle(ReadinessPrimaryButtonStyle(isEnabled: canEnterSensingJam))
            .disabled(!canEnterSensingJam)
            .accessibilityIdentifier("readiness.continue")
            .accessibilityHint(
                canEnterSensingJam
                    ? "Starts Live Jam with camera sensing active."
                    : "Finish camera setup first, or play without camera."
            )

            Button(action: onContinueWithoutSensing) {
                Text("Play without camera")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 46)
            }
            .buttonStyle(.plain)
            .foregroundStyle(LoopLabTheme.interactiveBlue)
            .contentShape(Rectangle())
            .accessibilityIdentifier("readiness.touchOnly")
            .accessibilityHint("Starts the local groove without camera sensing.")
        }
        .padding(.horizontal, 24)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .frame(maxWidth: 608)
        .frame(maxWidth: .infinity)
        .background(AccessibleSemanticColors.background(for: colorScheme))
    }

    private var stageTitle: String {
        switch stage {
        case .choose: return "Play with your rhythm"
        case .connecting:
            return sensingService.phase == .retrying
                ? "Retrying camera connection"
                : "Starting camera"
        case .position: return "Position yourself"
        case .ready: return "Camera ready"
        case .recovery: return "Camera needs attention"
        }
    }

    private var stageSubtitle: String {
        switch stage {
        case .choose:
            return "Use live pulse and breathing to change the jam."
        case .connecting:
            if sensingService.phase == .retrying {
                return "The connection failed temporarily, so Loop Lab is retrying automatically."
            }
            return "Loop Lab will fail fast instead of waiting forever if the service cannot connect."
        case .position:
            return "A good frame makes the musical controls more reliable."
        case .ready:
            return "Everything is set for live play."
        case .recovery:
            return "You can fix sensing or keep playing without it."
        }
    }

    private var recoveryTitle: String {
        switch readinessStore.state.cameraAccess {
        case .denied: return "Camera access is off"
        case .restricted: return "Camera unavailable"
        default: return "Sensing didn’t start"
        }
    }

    private var recoveryMessage: String {
        if readinessStore.state.cameraAccess == .denied {
            return "Allow camera access in Settings, then come back to continue."
        }
        if readinessStore.state.cameraAccess == .restricted {
            return "This device can’t use camera sensing right now."
        }

        guard case .failed(let code) = readinessStore.state.sensing else {
            return "Try again, or continue without camera."
        }

        switch code {
        case .missingCredential:
            return "This build is not configured for SmartSpectra sensing."
        case .authenticationFailed:
            return "SmartSpectra could not authenticate."
        case .creditExhausted:
            return "SmartSpectra sensing is temporarily unavailable."
        case .startupTimedOut:
            return "Sensing took too long to connect after several attempts. Retry when your connection is stable, or keep playing without camera."
        case .networkError, .serverError:
            return "Sensing could not connect after automatic retries. Check your connection and retry."
        case .inputUnavailable:
            return "The front camera is unavailable."
        default:
            return "Camera sensing could not start cleanly."
        }
    }

    private func validationGuidanceText(
        for code: SensingValidationCode
    ) -> String {
        switch code {
        case .ok:
            return "Framing looks good."
        case .noFaceFound:
            return "Move your face into view."
        case .multipleFacesFound:
            return "Keep one person in frame."
        case .faceNotCentered, .faceTooHigh, .faceTooLow:
            return "Center your face."
        case .faceSizeOutOfRange, .faceTooClose, .faceTooFar:
            return "Adjust your distance."
        case .tooDark:
            return "Move to brighter, even light."
        case .tooBright:
            return "Reduce harsh light."
        case .chestNotVisible:
            return "Include your upper chest."
        case .cameraTuning:
            return "Hold steady while the camera tunes."
        case .frameRateTooLow, .excessiveMotion:
            return "Keep the phone and your body steadier."
        case .faceNotForward:
            return "Face the camera directly."
        case .unknown:
            return "Hold steady with your face and upper chest in frame."
        }
    }

    private var privacyDetails: some View {
        NavigationStack {
            List {
                Label(
                    "Camera starts only after you choose Enable.",
                    systemImage: "camera.fill"
                )
                Label(
                    "Loop Lab does not save raw camera video.",
                    systemImage: "video.slash.fill"
                )
                Label(
                    "SmartSpectra session telemetry is disabled.",
                    systemImage: "lock.shield.fill"
                )
                Label(
                    "Presage authentication and service traffic may still occur.",
                    systemImage: "network"
                )
            }
            .navigationTitle("Camera & Privacy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        showsPrivacyDetails = false
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }

    private var unavailableContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This jam is no longer available.")
                .font(.title2.weight(.semibold))
                .accessibilityAddTraits(.isHeader)

            Text("Return to Home and start a new jam.")
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))

            Spacer(minLength: 0)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(AccessibleSemanticColors.background(for: colorScheme))
    }
}

private struct ReadinessPrimaryButtonStyle: ButtonStyle {
    let isEnabled: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(isEnabled ? Color.white : LoopLabTheme.primaryText)
            .background(
                isEnabled
                    ? (configuration.isPressed ? LoopLabTheme.pressedBlue : LoopLabTheme.actionBlue)
                    : LoopLabTheme.secondarySurface,
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
    }
}
