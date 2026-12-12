import SwiftUI

struct LiveJamView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase

    @Bindable var sessionStore: JamSessionStore
    @Bindable var audioController: LiveJamAudioController

    let sessionID: UUID
    let mode: LiveJamMode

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
                    }
            } else {
                unavailableContent
            }
        }
        .navigationTitle("Live Jam")
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear {
            audioController.stop()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                audioController.suspendForBackground()
            }
        }
    }

    private func liveJamContent(selectedKit: SoundKit) -> some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    introduction
                    selectedKitSection(selectedKit)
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
        VStack(alignment: .leading, spacing: 8) {
            Text(titleText)
                .font(.title2.weight(.semibold))
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .background(AccessibleSemanticColors.background(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("liveJam.title")
                .accessibilityAddTraits(.isHeader)

            Text(mode == .touchOnly
                 ? "You’re playing locally. Camera sensing is off."
                 : "The base groove is local. Camera sensing is still waiting for real readiness.")
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var titleText: String {
        switch audioController.state {
        case .preparing:
            return "Starting your groove"
        case .playing:
            return "Your groove is playing"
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

    private func selectedKitSection(_ selectedKit: SoundKit) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("SELECTED KIT", identifier: "liveJam.selectedKitHeading")

            Text(selectedKit.rawValue)
                .font(.headline)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .accessibilityIdentifier("liveJam.selectedKit")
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

            if let barNumber = audioController.barNumber {
                Text("Bar \(barNumber) of \(audioController.totalBars)")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .accessibilityIdentifier("liveJam.barPosition")
            }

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

    private var connectionStatus: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionLabel("SENSING", identifier: "liveJam.connectionHeading")
                .padding(.bottom, 8)

            statusRow(
                title: "Camera sensing",
                value: mode == .touchOnly ? "Off — touch only" : "Not connected",
                identifier: "liveJam.cameraStatus"
            )
        }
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
            Divider()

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
