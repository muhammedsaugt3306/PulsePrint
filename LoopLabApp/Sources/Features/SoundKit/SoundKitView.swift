import SwiftUI
import UIKit
import LoopLabCore

private enum SoundKitTextStyle {
    // Keep hierarchy through size and spacing rather than low-contrast text.
    static var secondary: Color { Color(uiColor: .label) }
}

struct SoundKitView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase

    @Bindable var sessionStore: JamSessionStore
    @Bindable var previewController: SoundKitPreviewController

    let sessionID: UUID
    let onContinue: () -> Void

    private var activeSession: JamSession? {
        guard let session = sessionStore.currentSession, session.id == sessionID else { return nil }
        return session
    }

    var body: some View {
        Group {
            if let session = activeSession {
                soundKitContent(for: session)
            } else {
                unavailableContent
            }
        }
        .navigationTitle("Sound Kit")
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { previewController.stop() }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase != .active {
                previewController.stop()
            }
        }
    }

    private func soundKitContent(for session: JamSession) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                introduction
                kitSelection(selectedKit: session.selectedKit)
                instrumentRoles
            }
            .frame(maxWidth: 560, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 24)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .background(AccessibleSemanticColors.background(for: colorScheme))
        .scrollIndicators(.hidden)
        .accessibilityIdentifier("soundKit.scroll")
        .safeAreaInset(edge: .bottom, spacing: 0) {
            continueFooter(isEnabled: session.selectedKit != nil)
        }
    }

    private var introduction: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Choose your sound")
                .font(.title2.weight(.semibold))
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            Text("Pick the musical palette for this jam.")
                .font(.body)
                .foregroundStyle(SoundKitTextStyle.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func kitSelection(selectedKit: SoundKit?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Available kit")
                .font(.headline)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .accessibilityAddTraits(.isHeader)

            VStack(alignment: .leading, spacing: 8) {
                Button {
                    _ = sessionStore.selectKit(.afroGroove, for: sessionID)
                } label: {
                    HStack(alignment: .center, spacing: 12) {
                        Text(SoundKit.afroGroove.rawValue)
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                        Spacer(minLength: 8)
                        Image(systemName: selectedKit == .afroGroove ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 21, weight: .medium))
                            .foregroundStyle(
                                selectedKit == .afroGroove
                                    ? LoopLabTheme.interactiveBlue
                                    : Color(uiColor: .secondaryLabel)
                            )
                            .accessibilityHidden(true)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 13)
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .background(
                    selectedKit == .afroGroove
                        ? LoopLabTheme.brandTint
                        : Color(uiColor: .secondarySystemBackground),
                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                )
                .accessibilityLabel(SoundKit.afroGroove.rawValue)
                .accessibilityValue(selectedKit == .afroGroove ? "Selected" : "Not selected")
                .accessibilityHint("Selects Afro Groove for this jam.")
                .accessibilityIdentifier("soundKit.option.afroGroove")

                Text("A rhythm-led palette built around percussion, bass and keys.")
                    .font(.subheadline)
                    .foregroundStyle(SoundKitTextStyle.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 4)
            }
        }
    }

    private var instrumentRoles: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Instruments")
                .font(.headline)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .accessibilityAddTraits(.isHeader)

            instrumentRole(
                track: .percussion, symbol: "music.note", title: "Drums / percussion",
                previewName: "drums", description: "Set the rhythm and movement.",
                identifier: "percussion"
            )
            instrumentRole(
                track: .bass, symbol: "waveform", title: "Bass",
                previewName: "bass", description: "Anchor the groove and give it weight.",
                identifier: "bass"
            )
            instrumentRole(
                track: .keys, symbol: "pianokeys", title: "Keys / melody",
                previewName: "keys", description: "Carry the tune and its harmony.",
                identifier: "keys"
            )

            if let statusMessage = previewController.statusMessage {
                Text(statusMessage)
                    .font(.footnote)
                    .foregroundStyle(SoundKitTextStyle.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("soundKit.preview.status")
            }
        }
    }

    private func instrumentRole(
        track: InstrumentTrack,
        symbol: String,
        title: String,
        previewName: String,
        description: String,
        identifier: String
    ) -> some View {
        let isPreparing = previewController.state == .preparing(track)
        let isPlaying = previewController.state == .playing(track)
        let isFailed = previewController.state == .failed(track)
        let visibleAction = isPreparing ? "Cancel" : isPlaying ? "Stop" : isFailed ? "Retry" : "Preview"
        let accessibleAction = isPreparing
            ? "Cancel \(previewName) preview"
            : isPlaying
                ? "Stop \(previewName) preview"
                : isFailed
                    ? "Try \(previewName) preview again"
                    : "Preview \(previewName)"

        return HStack(alignment: .center, spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(LoopLabTheme.interactiveBlue)
                .frame(width: 28)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(SoundKitTextStyle.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                Task { await previewController.togglePreview(track) }
            } label: {
                HStack(spacing: 6) {
                    if isPreparing {
                        ProgressView().controlSize(.small)
                    } else {
                        Image(systemName: isPlaying ? "stop.fill" : "play.fill")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    Text(visibleAction)
                        .font(.subheadline.weight(.semibold))
                        .fixedSize()
                }
                .foregroundStyle(
                    isPlaying
                        ? Color.white
                        : (colorScheme == .dark ? LoopLabTheme.interactiveBlue : LoopLabTheme.pressedBlue)
                )
                .padding(.horizontal, 11)
                .frame(minWidth: 92, minHeight: 48)
                .background(
                    isPlaying ? LoopLabTheme.actionBlue : LoopLabTheme.brandTint,
                    in: Capsule()
                )
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(accessibleAction)
            .accessibilityValue(isPlaying ? "Playing" : isPreparing ? "Preparing" : "Ready")
            .accessibilityHint("Plays a short local preview of \(title). Only one instrument preview plays at a time.")
            .accessibilityIdentifier("soundKit.preview.\(identifier)")
        }
        .padding(.vertical, 5)
    }

    private func continueFooter(isEnabled: Bool) -> some View {
        VStack(spacing: 0) {
            Button {
                previewController.stop()
                onContinue()
            } label: {
                Text("Continue")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 50)
            }
            .buttonStyle(SoundKitContinueButtonStyle(isEnabled: isEnabled))
            .disabled(!isEnabled)
            .accessibilityIdentifier("soundKit.continue")
            .accessibilityHint(
                isEnabled
                    ? "Continues to camera consent and positioning."
                    : "Select Afro Groove before continuing."
            )
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .frame(maxWidth: 608)
            .frame(maxWidth: .infinity)
        }
        .background(AccessibleSemanticColors.background(for: colorScheme))
    }

    private var unavailableContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This jam is no longer available.")
                .font(.title2.weight(.semibold))
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .accessibilityAddTraits(.isHeader)
            Text("Return to Home and start a new jam.")
                .font(.body)
                .foregroundStyle(SoundKitTextStyle.secondary)
            Spacer(minLength: 0)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(AccessibleSemanticColors.background(for: colorScheme))
    }
}

private struct SoundKitContinueButtonStyle: ButtonStyle {
    let isEnabled: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(isEnabled ? Color.white : Color(uiColor: .label))
            .background(
                isEnabled
                    ? (configuration.isPressed ? LoopLabTheme.pressedBlue : LoopLabTheme.actionBlue)
                    : Color(uiColor: .secondarySystemBackground),
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
    }
}
