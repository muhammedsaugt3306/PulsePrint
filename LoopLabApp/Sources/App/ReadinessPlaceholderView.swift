import SwiftUI

struct ReadinessView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Bindable var sessionStore: JamSessionStore
    @Bindable var readinessStore: ReadinessStore

    let sessionID: UUID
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
        .navigationTitle("Camera Consent & Positioning")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func readinessContent(selectedKit: SoundKit) -> some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 30) {
                        introduction
                            .id("readiness.introduction")
                        selectedKitSection(selectedKit)
                        cameraExplanation
                        positioningGuidance
                        currentStatus
                    }
                    .frame(maxWidth: 560, alignment: .leading)
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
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
        VStack(alignment: .leading, spacing: 12) {
            Text("Before camera sensing starts")
                .font(.largeTitle.weight(.semibold))
                .tracking(-0.5)
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .background(AccessibleSemanticColors.background(for: colorScheme))
                .accessibilityIdentifier("readiness.introductionHeading")
                .accessibilityAddTraits(.isHeader)

            Text("Understand what the camera is for, then position yourself for a stable jam.")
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
            sectionLabel("WHY THE CAMERA")

            Text("Loop Lab will use the front camera during a jam so body movement can shape the music.")
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)

            Text("Camera access has not started.")
                .font(.body.weight(.medium))
                .accessibilityIdentifier("readiness.cameraNotStarted")

            Text("Camera permission has not been requested and no camera session is running.")
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var positioningGuidance: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionLabel("POSITION FOR SENSING")
                .padding(.bottom, 8)

            guidanceRow(
                title: "Face and upper chest in frame",
                detail: "Leave enough space for natural movement."
            )
            Divider()
            guidanceRow(
                title: "Keep the phone steady",
                detail: "Use a stable surface or a secure grip."
            )
            Divider()
            guidanceRow(
                title: "Use even light when possible",
                detail: "Avoid strong backlight or a very dark room."
            )
        }
    }

    private var currentStatus: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionLabel("CURRENT STATUS")
                .padding(.bottom, 8)

            statusRow(
                title: "Camera access",
                value: readinessStore.state.cameraAccess == .authorizedUITestFixture
                    ? "Test fixture"
                    : "Not started"
            )
            Divider()
            statusRow(
                title: "Sensing readiness",
                value: readinessStore.state.sensing == .readyUITestFixture
                    ? "Test fixture"
                    : "Not connected"
            )

            if readinessStore.state.usesUITestFixture {
                Text("UI TEST FIXTURE — readiness is injected only for navigation testing. No camera or SmartSpectra session is running.")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 16)
                    .accessibilityIdentifier("readiness.fixtureNotice")
            } else {
                Text("SmartSpectra capture is still off. You can continue without the camera and test the groove now.")
                    .font(.footnote)
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 16)
                    .accessibilityIdentifier("readiness.integrationPending")
            }
        }
    }

    private func guidanceRow(title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.headline)
                .fixedSize(horizontal: false, vertical: true)

            Text(detail)
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 15)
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
        .padding(.vertical, 14)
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
        VStack(spacing: 0) {
            Divider()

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
                    ? "Continues to the Live Jam shell."
                    : "Camera permission and sensing readiness are not connected in this build."
            )
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .frame(maxWidth: 608)
            .frame(maxWidth: .infinity)

            Button(action: onContinueWithoutSensing) {
                Text("Play without camera")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 44)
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
    @Environment(\.colorScheme) private var colorScheme
    let isEnabled: Bool

    func makeBody(configuration: Configuration) -> some View {
        let labelColor = AccessibleSemanticColors.label(for: colorScheme)
        let backgroundColor = AccessibleSemanticColors.background(for: colorScheme)

        return configuration.label
            .foregroundStyle(
                isEnabled ? backgroundColor : labelColor
            )
            .background(
                isEnabled ? labelColor : labelColor.opacity(0.08)
            )
            .overlay {
                Rectangle()
                    .strokeBorder(
                        labelColor.opacity(isEnabled ? 1.0 : 0.46),
                        lineWidth: 1
                    )
                    .allowsHitTesting(false)
            }
            .opacity(configuration.isPressed ? 0.78 : 1.0)
    }
}
