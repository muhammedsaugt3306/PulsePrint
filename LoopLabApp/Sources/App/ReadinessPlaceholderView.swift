import SwiftUI
import UIKit

struct ReadinessView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Bindable var sessionStore: JamSessionStore
    @Bindable var readinessStore: ReadinessStore

    let sessionID: UUID
    let onEnableSensing: () async -> Bool
    let onRefreshCameraAuthorization: () -> Void
    let onContinue: () -> Void
    let onContinueWithoutSensing: () -> Void

    private var activeSession: JamSession? {
        guard let session = sessionStore.currentSession, session.id == sessionID else {
            return nil
        }
        return session
    }

    var body: some View {
        Group {
            if let session = activeSession, let selectedKit = session.selectedKit {
                readinessContent(selectedKit: selectedKit)
            } else {
                unavailableContent
            }
        }
        .navigationTitle("Camera Setup")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                onRefreshCameraAuthorization()
            }
        }
    }

    private func readinessContent(selectedKit: SoundKit) -> some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        introduction
                            .id("readiness.introduction")
                        selectedKitSection(selectedKit)
                        cameraExplanation
                        privacyExplanation
                        positioningGuidance
                        currentStatus
                        sensingAction
                    }
                    .frame(maxWidth: 560, alignment: .leading)
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                    .padding(.bottom, 24)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .background(AccessibleSemanticColors.background(for: colorScheme))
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

            continueFooter
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AccessibleSemanticColors.background(for: colorScheme))
    }

    private var introduction: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Set up camera sensing")
                .font(.title2.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .background(AccessibleSemanticColors.background(for: colorScheme))
                .accessibilityIdentifier("readiness.introductionHeading")
                .accessibilityAddTraits(.isHeader)

            Text("Position your phone before sensing. Nothing starts automatically.")
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .background(AccessibleSemanticColors.background(for: colorScheme))
                .accessibilityIdentifier("readiness.introductionExplanation")
        }
    }

    private func selectedKitSection(_ selectedKit: SoundKit) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("SELECTED KIT")

            Text(selectedKit.rawValue)
                .font(.headline)
                .accessibilityIdentifier("readiness.selectedKit")
        }
    }

    private var cameraExplanation: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionLabel("CAMERA USE")

            Text("The front camera estimates pulse, breathing, and expression signals that can shape the music.")
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)

            HStack(alignment: .top, spacing: 12) {
                Image(systemName: cameraSystemImage)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .frame(width: 28, height: 28)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 3) {
                    Text(cameraHeadline)
                        .font(.headline)
                        .accessibilityIdentifier(cameraHeadlineIdentifier)

                    Text(cameraDetail)
                        .font(.subheadline)
                        .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var privacyExplanation: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionLabel("PRIVACY")

            guidanceRow(
                systemImage: "video.slash.fill",
                title: "Loop Lab does not record or save raw camera video."
            )
            guidanceRow(
                systemImage: "network.slash",
                title: "SmartSpectra session telemetry is disabled."
            )

            Text("Sensing runs only for the jam you start. You can always play without the camera.")
                .font(.footnote)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("readiness.privacySummary")
        }
    }

    private var positioningGuidance: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionLabel("POSITION FOR SENSING")

            guidanceRow(
                systemImage: "person.crop.rectangle",
                title: "Face and upper chest in frame"
            )
            guidanceRow(
                systemImage: "iphone",
                title: "Keep the phone steady"
            )
            guidanceRow(
                systemImage: "sun.max",
                title: "Use even light"
            )
        }
    }

    private var currentStatus: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel("CURRENT STATUS")

            statusRow(
                title: "Camera access",
                value: cameraStatusText
            )
            statusRow(
                title: "Sensing readiness",
                value: sensingStatusText
            )

            if readinessStore.state.usesUITestFixture {
                Text("UI TEST FIXTURE — readiness is injected only for navigation testing. No camera or SmartSpectra session is running.")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 16)
                    .accessibilityIdentifier("readiness.fixtureNotice")
            } else if readinessStore.state == .integrationPending {
                Text("Camera sensing is off. Start it only if you want your live signals to shape this jam.")
                    .font(.footnote)
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 16)
                    .accessibilityIdentifier("readiness.integrationPending")
            } else if let message = sensingFailureMessage {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 16)
                    .accessibilityIdentifier("readiness.sensingFailure")
            } else if readinessStore.state.canContinue {
                Text("Camera sensing is ready. Continue when your framing feels comfortable.")
                    .font(.footnote)
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 16)
                    .accessibilityIdentifier("readiness.sensingReady")
            }
        }
    }

    @ViewBuilder
    private var sensingAction: some View {
        if !readinessStore.state.usesUITestFixture {
            switch readinessStore.state.cameraAccess {
            case .denied:
                Button {
                    guard let settingsURL = URL(
                        string: UIApplication.openSettingsURLString
                    ) else {
                        return
                    }
                    openURL(settingsURL)
                } label: {
                    Text("Open Camera Settings")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 48)
                }
                .buttonStyle(.bordered)
                .tint(LoopLabTheme.interactiveBlue)
                .accessibilityIdentifier("readiness.openCameraSettings")
                .accessibilityHint("Opens iOS Settings so you can change Loop Lab camera permission.")

            case .restricted:
                Text("Camera sensing is unavailable on this device. Play without camera remains available.")
                    .font(.footnote)
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("readiness.cameraRestrictedRecovery")

            default:
                Button {
                    Task {
                        _ = await onEnableSensing()
                    }
                } label: {
                    HStack(spacing: 10) {
                        if readinessStore.state.isStarting {
                            ProgressView()
                                .controlSize(.small)
                                .accessibilityHidden(true)
                        }
                        Text(sensingActionTitle)
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 48)
                }
                .buttonStyle(.bordered)
                .tint(LoopLabTheme.interactiveBlue)
                .disabled(readinessStore.state.isStarting || readinessStore.state.canContinue)
                .accessibilityIdentifier("readiness.enableSensing")
                .accessibilityHint("Requests camera permission if needed, then starts SmartSpectra sensing for this jam.")
            }
        }
    }

    private func guidanceRow(
        systemImage: String,
        title: String
    ) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(LoopLabTheme.interactiveBlue)
                .frame(width: 28, height: 28)
                .accessibilityHidden(true)

            Text(title)
                .font(.headline)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
    }

    private func statusRow(title: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 16) {
            Text(title)
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 8)

            Text(value)
                .font(.body.weight(.semibold))
                .multilineTextAlignment(.trailing)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 6)
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .tracking(1.1)
            .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
            .background(AccessibleSemanticColors.background(for: colorScheme))
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private var continueFooter: some View {
        VStack(spacing: 4) {
            Button(action: onContinue) {
                Text("Continue")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 48)
            }
            .buttonStyle(
                ReadinessContinueButtonStyle(
                    isEnabled: readinessStore.state.canContinue
                )
            )
            .disabled(!readinessStore.state.canContinue)
            .accessibilityIdentifier("readiness.continue")
            .accessibilityHint(
                readinessStore.state.canContinue
                    ? "Continues to Live Jam with camera sensing active."
                    : "Start camera sensing first, or choose Play without camera."
            )
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .frame(maxWidth: 608)
            .frame(maxWidth: .infinity)

            Button(action: onContinueWithoutSensing) {
                Text("Play without camera")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 48)
            }
            .buttonStyle(.plain)
            .foregroundStyle(LoopLabTheme.interactiveBlue)
            .contentShape(Rectangle())
            .accessibilityIdentifier("readiness.touchOnly")
            .accessibilityHint("Starts the real local groove without camera sensing.")
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
            .frame(maxWidth: 608)
            .frame(maxWidth: .infinity)
        }
        .background(AccessibleSemanticColors.background(for: colorScheme))
    }

    private var cameraHeadline: String {
        switch readinessStore.state.cameraAccess {
        case .notStarted:
            return "Camera is off"
        case .requesting:
            return "Waiting for permission"
        case .authorized, .authorizedUITestFixture:
            return "Camera access allowed"
        case .denied:
            return "Camera access denied"
        case .restricted:
            return "Camera access restricted"
        }
    }

    private var cameraHeadlineIdentifier: String {
        readinessStore.state.cameraAccess == .notStarted
            ? "readiness.cameraNotStarted"
            : "readiness.cameraState"
    }

    private var cameraDetail: String {
        switch readinessStore.state.cameraAccess {
        case .notStarted:
            return "Permission hasn’t been requested."
        case .requesting:
            return "Use the iOS permission prompt to choose."
        case .authorized:
            return "Front-camera access is available for this jam."
        case .authorizedUITestFixture:
            return "Injected only for automated navigation testing."
        case .denied:
            return "Camera sensing stays off. Play without camera still works."
        case .restricted:
            return "Camera access is unavailable on this device configuration."
        }
    }

    private var cameraSystemImage: String {
        switch readinessStore.state.cameraAccess {
        case .authorized, .authorizedUITestFixture:
            return "camera.fill"
        case .requesting:
            return "camera.badge.clock"
        case .denied, .restricted:
            return "camera.slash.fill"
        case .notStarted:
            return "camera.fill"
        }
    }

    private var cameraStatusText: String {
        switch readinessStore.state.cameraAccess {
        case .notStarted: return "Not started"
        case .requesting: return "Requesting"
        case .authorized: return "Allowed"
        case .denied: return "Denied"
        case .restricted: return "Restricted"
        case .authorizedUITestFixture: return "Test fixture"
        }
    }

    private var sensingStatusText: String {
        switch readinessStore.state.sensing {
        case .notConnected: return "Off"
        case .starting: return "Starting"
        case .ready: return "Ready"
        case .failed: return "Needs attention"
        case .readyUITestFixture: return "Test fixture"
        }
    }

    private var sensingActionTitle: String {
        switch readinessStore.state.sensing {
        case .failed:
            return "Retry camera sensing"
        case .starting:
            return "Starting sensing…"
        case .ready, .readyUITestFixture:
            return "Sensing ready"
        case .notConnected:
            return readinessStore.state.cameraAccess == .denied
                || readinessStore.state.cameraAccess == .restricted
                ? "Camera sensing unavailable"
                : "Enable camera sensing"
        }
    }

    private var sensingFailureMessage: String? {
        guard case .failed(let code) = readinessStore.state.sensing else {
            return nil
        }

        switch code {
        case .missingCredential:
            return "This build is not configured for SmartSpectra sensing. Play without camera is still available."
        case .authenticationFailed:
            return "SmartSpectra could not authenticate. Try again after checking the sensing configuration."
        case .creditExhausted:
            return "SmartSpectra sensing is temporarily unavailable for this build."
        case .networkError, .serverError:
            return "SmartSpectra could not connect. Check your connection and try again."
        case .inputUnavailable:
            return "The front camera is unavailable. You can keep playing without sensing."
        default:
            return "Camera sensing could not start cleanly. Try again, or play without camera."
        }
    }

    private var unavailableContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This jam is no longer available.")
                .font(.title2.weight(.semibold))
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

private struct ReadinessContinueButtonStyle: ButtonStyle {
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
