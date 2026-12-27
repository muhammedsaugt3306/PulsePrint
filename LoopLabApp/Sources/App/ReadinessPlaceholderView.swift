import SwiftUI
import UIKit

struct ReadinessView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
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

    private enum Stage: Equatable {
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

        if sensingService.phase == .failed { return .recovery }
        if case .failed = readinessStore.state.sensing {
            return .recovery
        }

        if readinessStore.state.canContinue {
            return sensingService.signalSnapshot.validation?.code == .ok && hasAcceptedMeasurement
                ? .ready
                : .position
        }

        return .choose
    }

    private var hasAcceptedMeasurement: Bool {
        let now = Date().timeIntervalSince1970
        let snapshot = sensingService.signalSnapshot
        return (snapshot.validation?.blocks(.pulseRate) == false
                && snapshot.pulseRate?.isUsable(at: now, maximumAge: 3, minimumConfidence: 40) == true)
            || (snapshot.validation?.blocks(.breathingRate) == false
                && snapshot.breathingRate?.isUsable(at: now, maximumAge: 3, minimumConfidence: 40) == true)
    }

    private var canEnterSensingJam: Bool {
        ReadinessEntryPolicy.canEnterSensingJam(
            state: readinessStore.state,
            sensingPhase: sensingService.phase,
            isCaptureActive: sensingService.isCaptureActive
        )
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
                    VStack(alignment: .leading, spacing: 18) {
                        stageHeader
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

    private var stageHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(stageTitle)
                .font(.largeTitle.weight(.bold))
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

    @ViewBuilder
    private var stageContent: some View {
        switch stage {
        case .choose:
            chooseSensing
        case .connecting:
            connectingSensing
        case .position, .ready:
            connectedSensing
        case .recovery:
            recoveryState
        }
    }

    private var chooseSensing: some View {
        VStack(alignment: .leading, spacing: 16) {
            signalGuideRow(
                systemImage: "heart.fill",
                title: "Pulse",
                outcome: "Changes the drum pattern"
            )
            signalGuideRow(
                systemImage: "wind",
                title: "Breath",
                outcome: "Shapes the keys"
            )

            Button {
                Task { _ = await onEnableSensing() }
            } label: {
                Label("Enable camera sensing", systemImage: "camera.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 50)
            }
            .buttonStyle(ReadinessPrimaryButtonStyle())
            .disabled(readinessStore.state.isStarting)
            .accessibilityIdentifier("readiness.enableSensing")
            .accessibilityHint("Connects SmartSpectra if needed, then requests camera permission.")

            Button {
                showsPrivacyDetails = true
            } label: {
                Label("How camera data is used", systemImage: "lock.shield")
                    .font(.subheadline.weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: 44)
            }
            .buttonStyle(.plain)
            .foregroundStyle(LoopLabTheme.interactiveBlue)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .accessibilityIdentifier("readiness.privacyDetails")

            HStack(spacing: 8) {
                Image(systemName: "camera.slash.fill")
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                    .accessibilityHidden(true)
                Text("Camera off")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("readiness.cameraNotStarted")
            }

            Text("Sensing starts only after you tap Enable.")
                .font(.footnote)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("readiness.integrationPending")
        }
    }

    private var connectingSensing: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 14) {
                ProgressView()
                    .tint(LoopLabTheme.interactiveBlue)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(sensingService.phase == .retrying ? "Reconnecting camera" : "Connecting camera")
                        .font(.headline)
                    Text("Attempt \(max(sensingService.connectionAttempt, 1)) of \(sensingService.maximumConnectionAttempts)")
                        .font(.subheadline)
                        .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                        .accessibilityIdentifier("readiness.connectionAttempt")
                }
                Spacer(minLength: 0)
            }
            .padding(16)
            .background(LoopLabTheme.brandTint, in: RoundedRectangle(cornerRadius: 16))
            Text("You can play without the camera if needed.")
                .font(.subheadline)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
        }
    }

    private var connectedSensing: some View {
        VStack(alignment: .leading, spacing: 10) {
            if readinessStore.state.usesUITestFixture {
                Label("Ready to jam", systemImage: "checkmark.circle.fill")
                    .font(.headline)
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .accessibilityIdentifier("readiness.sensingReady")
                Text("UI TEST FIXTURE — no camera or SmartSpectra session is running.")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                    .accessibilityIdentifier("readiness.fixtureNotice")
            } else {
                // The same preview stays mounted when a measurement is accepted.
                ConsentedCameraPreview(service: sensingService, height: 235)
                measurementReadiness
                Label(stage == .ready ? "Ready to jam" :
                        (sensingService.signalSnapshot.validation.map { validationGuidanceText(for: $0.code) }
                         ?? "Keep your face and upper chest in view."),
                      systemImage: stage == .ready ? "checkmark.circle.fill" : "viewfinder")
                    .font(.subheadline.weight(.semibold))
                    .modifier(StableSignalGuidance())
                    .accessibilityIdentifier("readiness.validationGuidance")
                Text(stage == .ready ? "Live measurements are shaping your jam." :
                        "Measuring signals. You can start while they settle.")
                    .font(.footnote)
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                    .modifier(StableSignalGuidance())
                    .accessibilityIdentifier("readiness.signalWarmupNotice")
                Text("Camera connected")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .accessibilityIdentifier("readiness.sensingReady")
            }
        }
    }

    private var measurementReadiness: some View {
        let snapshot = sensingService.signalSnapshot
        let now = Date().timeIntervalSince1970
        let pulse = snapshot.pulseRate.flatMap { sample -> String? in
            guard snapshot.validation?.blocks(.pulseRate) == false,
                  sample.value.isFinite, sample.isUsable(at: now, maximumAge: 3, minimumConfidence: 40) else { return nil }
            return "\(Int(sample.value.rounded())) BPM"
        }
        let breathing = snapshot.breathingRate.flatMap { sample -> String? in
            guard snapshot.validation?.blocks(.breathingRate) == false,
                  sample.value.isFinite, sample.isUsable(at: now, maximumAge: 3, minimumConfidence: 40) else { return nil }
            return "\(Int(sample.value.rounded())) / min"
        }
        return HStack(spacing: 16) {
            measurementCell("Pulse", icon: "heart.fill", value: pulse)
            measurementCell("Breathing", icon: "wind", value: breathing)
        }
        .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
        .padding(12)
        .background(LoopLabTheme.brandTint, in: RoundedRectangle(cornerRadius: 12))
        .accessibilityIdentifier("readiness.measurements")
    }

    private func measurementCell(_ title: String, icon: String, value: String?) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Label(title, systemImage: icon).font(.caption)
            Text(value ?? "Measuring")
                .font(.headline.monospacedDigit())
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var recoveryState: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label(recoveryTitle, systemImage: "exclamationmark.triangle.fill")
                .font(.title3.weight(.semibold))
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)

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
                        .fixedSize(horizontal: false, vertical: true)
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
                        .fixedSize(horizontal: false, vertical: true)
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
        VStack(alignment: .leading, spacing: 3) {
            Text("\(selectedKit.rawValue) · \(profile.title)")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("readiness.selectedKit")

            Text(profile.subtitle)
                .font(.caption)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 4)
    }

    private func signalGuideRow(
        systemImage: String,
        title: String,
        outcome: String
    ) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(LoopLabTheme.interactiveBlue)
                .frame(width: 28)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                Text(outcome)
                    .font(.subheadline)
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var actionFooter: some View {
        VStack(spacing: 8) {
            if canEnterSensingJam {
                Button(action: onContinue) {
                    Label("Start Live Jam", systemImage: "play.fill")
                        .font(.headline)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 50)
                }
                .buttonStyle(ReadinessPrimaryButtonStyle())
                .accessibilityIdentifier("readiness.continue")
                .accessibilityHint("Starts Live Jam with camera sensing active.")
            }

            Button(action: onContinueWithoutSensing) {
                Label("Play without camera", systemImage: "hand.tap.fill")
                    .font(.subheadline.weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 48)
            }
            .buttonStyle(.bordered)
            .tint(LoopLabTheme.interactiveBlue)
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

    private var stageStepText: String {
        switch stage {
        case .choose: return "Step 1 of 3"
        case .connecting: return "Connecting"
        case .position: return "Step 2 of 3"
        case .ready: return "Step 3 of 3"
        case .recovery: return "Camera setup"
        }
    }

    private var stageSystemImage: String {
        switch stage {
        case .choose, .connecting, .recovery: return "camera.fill"
        case .position: return "viewfinder"
        case .ready: return "music.note"
        }
    }

    private var stageTitle: String {
        switch stage {
        case .choose:
            return "Play with your rhythm"
        case .connecting:
            return sensingService.phase == .retrying
                ? "Retrying camera connection"
                : "Starting camera"
        case .position, .ready:
            return readinessStore.state.usesUITestFixture ? "Camera ready" : "Position yourself"
        case .recovery:
            return "Camera needs attention"
        }
    }

    private var stageSubtitle: String {
        switch stage {
        case .choose:
            return "Use live pulse and breathing to change the jam."
        case .connecting:
            return sensingService.phase == .retrying
                ? "The service failed temporarily, so Loop Lab is retrying automatically."
                : "Connecting your private live session."
        case .position, .ready:
            return "Face the camera in even light."
        case .recovery:
            return "Fix sensing or keep playing without it."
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

        if let failure = sensingService.lastFailure, failure.code == .processingFailed {
            return failure.message
        }
        guard case .failed(let code) = readinessStore.state.sensing else {
            return "Try again, or continue without camera."
        }

        switch code {
        case .missingCredential:
            return "Add your Presage API key to enable live sensing."
        case .authenticationFailed:
            return "SmartSpectra could not authenticate. Check or replace your key, or keep playing without camera."
        case .configurationFailed:
            return "SmartSpectra OAuth setup needs attention. Check the Presage app registration and configuration file."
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
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(Color.white)
            .background(
                configuration.isPressed
                    ? LoopLabTheme.pressedBlue
                    : LoopLabTheme.actionBlue,
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
    }
}


// Uses the same explicitly consented SmartSpectra session; frames stay in memory.
struct ConsentedCameraPreview: View {
    let service: SmartSpectraSensingService
    let height: CGFloat
    var circular = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black.opacity(0.86)
                Image(systemName: "person.crop.circle")
                    .font(.title)
                    .foregroundStyle(.white)
                    .accessibilityHidden(true)
                CameraPreviewSurface(service: service, active: service.phase == .running)
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .accessibilityHidden(true)
                if service.phase == .running && !circular {
                    RoundedRectangle(cornerRadius: 20)
                        .strokeBorder(.white.opacity(0.9), style: StrokeStyle(lineWidth: 1.5, dash: [7, 5]))
                        .frame(width: geometry.size.width * 0.72, height: geometry.size.height * 0.78)
                        .accessibilityHidden(true)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipped()
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: circular ? height / 2 : 16))
        .overlay {
            if circular {
                Circle()
                    .strokeBorder(
                        service.signalSnapshot.validation?.code == .ok ? LoopLabTheme.actionBlue : LoopLabTheme.secondaryText,
                        lineWidth: 2
                    )
                    .accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Camera framing preview")
        .accessibilityValue(service.phase == .running ? "Camera active" : "Camera not active")
        .accessibilityIdentifier("sensing.cameraPreview")
    }
}


// Native image surface: camera frames never become SwiftUI layout state.
// Poll only the SDK's existing output, not the camera or measurement cadence.
private struct CameraPreviewSurface: UIViewRepresentable {
    let service: SmartSpectraSensingService
    let active: Bool

    @MainActor final class Coordinator {
        var task: Task<Void, Never>?

        func update(active: Bool, view: UIImageView, service: SmartSpectraSensingService) {
            guard active else {
                task?.cancel()
                task = nil
                view.image = nil
                return
            }
            guard task == nil else { return }
            task = Task { @MainActor [weak view, weak service] in
                while !Task.isCancelled {
                    guard let view, let service else { return }
                    if let frame = service.livePreviewImage, view.image !== frame {
                        view.image = frame
                    }
                    // Reduce display work under thermal pressure without
                    // reducing the SDK's physiological measurement frame rate.
                    let delay = ProcessInfo.processInfo.thermalState == .serious ? 200 : 100
                    do { try await Task.sleep(for: .milliseconds(delay)) }
                    catch { return }
                }
            }
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> UIImageView {
        let view = UIImageView()
        view.contentMode = .scaleAspectFill
        view.clipsToBounds = true
        view.isAccessibilityElement = false
        view.setContentHuggingPriority(.defaultLow, for: .horizontal)
        view.setContentHuggingPriority(.defaultLow, for: .vertical)
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        view.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        return view
    }

    func updateUIView(_ uiView: UIImageView, context: Context) {
        context.coordinator.update(active: active, view: uiView, service: service)
    }

    static func dismantleUIView(_ uiView: UIImageView, coordinator: Coordinator) {
        coordinator.task?.cancel()
        coordinator.task = nil
        uiView.image = nil
    }
}


// Preserve guidance geometry when quality messages change; respect accessibility sizes.
struct StableSignalGuidance: ViewModifier {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    func body(content: Content) -> some View {
        if dynamicTypeSize.isAccessibilitySize {
            content
        } else {
            content.lineLimit(2, reservesSpace: true)
        }
    }
}
