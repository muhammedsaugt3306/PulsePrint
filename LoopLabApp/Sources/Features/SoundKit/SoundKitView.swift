import SwiftUI
import UIKit
import LoopLabCore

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
                if session.selectedKit == .afroGroove {
                    profileSelection(selectedProfile: session.selectedProfile ?? .bounce)
                    instrumentRoles(profile: session.selectedProfile ?? .bounce)
                }
            }
            .frame(maxWidth: 560, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 18)
            .padding(.bottom, 24)
            .background(colorScheme == .dark ? Color.black : Color.white)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .background(AccessibleSemanticColors.background(for: colorScheme))
        .scrollIndicators(.hidden)
        .accessibilityIdentifier("soundKit.scroll")
        .safeAreaInset(edge: .bottom, spacing: 0) {
            continueFooter(
                isEnabled: session.selectedKit != nil && session.selectedProfile != nil
            )
        }
    }

    private var introduction: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Pick your groove")
                .font(.title2.weight(.semibold))
                .foregroundStyle(colorScheme == .dark ? Color.white : Color.black)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            Text("Choose a starting feel, then preview each part.")
                .font(.body.weight(.medium))
                .foregroundStyle(colorScheme == .dark ? Color.white : Color.black)
                .fixedSize(horizontal: false, vertical: true)
        }
        // Give the audit a concrete semantic surface instead of relying on the
        // transparent stack to inherit the ScrollView background.
        .background(colorScheme == .dark ? Color.black : Color.white)
    }

    private func kitSelection(selectedKit: SoundKit?) -> some View {
        Button {
            _ = sessionStore.selectKit(.afroGroove, for: sessionID)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "music.note.house.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(LoopLabTheme.interactiveBlue)
                    .frame(width: 28, height: 28)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text(SoundKit.afroGroove.rawValue)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(colorScheme == .dark ? Color.white : Color.black)
                    Text("Drums · Bass · Keys")
                        .font(.subheadline)
                        .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                }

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
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(
            selectedKit == .afroGroove
                ? LoopLabTheme.brandTint
                : LoopLabTheme.secondarySurface,
            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
        )
        .accessibilityLabel(SoundKit.afroGroove.rawValue)
        .accessibilityValue(selectedKit == .afroGroove ? "Selected" : "Not selected")
        .accessibilityHint("Selects Afro Groove for this jam.")
        .accessibilityIdentifier("soundKit.option.afroGroove")
    }

    private func profileSelection(selectedProfile: AfroGrooveProfile) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Starting feel")
                .font(.headline)
                .foregroundStyle(colorScheme == .dark ? Color.white : Color.black)
                .accessibilityAddTraits(.isHeader)

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    ForEach(AfroGrooveProfile.allCases) { profile in
                        profileButton(profile, isSelected: selectedProfile == profile)
                    }
                }

                VStack(spacing: 8) {
                    ForEach(AfroGrooveProfile.allCases) { profile in
                        profileButton(profile, isSelected: selectedProfile == profile)
                    }
                }
            }
        }
    }

    private func profileButton(
        _ profile: AfroGrooveProfile,
        isSelected: Bool
    ) -> some View {
        Button {
            previewController.stop()
            _ = sessionStore.selectProfile(profile, for: sessionID)
        } label: {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(profile.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(colorScheme == .dark ? Color.white : Color.black)
                    Text(profile.subtitle)
                        .font(.caption)
                        .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 4)
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(LoopLabTheme.interactiveBlue)
                        .accessibilityHidden(true)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
            .padding(.horizontal, 10)
            .background(
                isSelected ? LoopLabTheme.brandTint : LoopLabTheme.secondarySurface,
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(profile.title), \(profile.subtitle)")
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
        .accessibilityIdentifier("soundKit.profile.\(profile.rawValue)")
    }

    private func instrumentRoles(profile: AfroGrooveProfile) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Hear the parts")
                .font(.headline)
                .foregroundStyle(colorScheme == .dark ? Color.white : Color.black)
                .accessibilityAddTraits(.isHeader)

            instrumentRole(
                track: .percussion,
                symbol: "music.note.list",
                title: "Drums",
                subtitle: "Kick, clap and hats",
                previewName: "drums",
                identifier: "percussion",
                profile: profile
            )
            instrumentRole(
                track: .bass,
                symbol: "waveform",
                title: "Bass",
                subtitle: "Low groove and movement",
                previewName: "bass",
                identifier: "bass",
                profile: profile
            )
            instrumentRole(
                track: .keys,
                symbol: "pianokeys",
                title: "Keys",
                subtitle: "Chords and melody",
                previewName: "keys",
                identifier: "keys",
                profile: profile
            )

            if let statusMessage = previewController.statusMessage {
                Label(statusMessage, systemImage: "exclamationmark.circle")
                    .font(.footnote)
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("soundKit.preview.status")
            }
        }
    }

    private func instrumentRole(
        track: InstrumentTrack,
        symbol: String,
        title: String,
        subtitle: String,
        previewName: String,
        identifier: String,
        profile: AfroGrooveProfile
    ) -> some View {
        let isPreparing = previewController.state == .preparing(track)
        let isPlaying = previewController.state == .playing(track)
        let isFailed = previewController.state == .failed(track)
        let accessibleAction = isPreparing
            ? "Cancel \(previewName) preview"
            : isPlaying
                ? "Stop \(previewName) preview"
                : isFailed
                    ? "Try \(previewName) preview again"
                    : "Preview \(previewName)"

        return HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(LoopLabTheme.interactiveBlue)
                .frame(width: 36, height: 36)
                .background(
                    LoopLabTheme.brandTint,
                    in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                )
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                Task {
                    await previewController.togglePreview(track, profile: profile)
                }
            } label: {
                Group {
                    if isPreparing {
                        ProgressView().controlSize(.small)
                    } else {
                        Image(systemName: isPlaying ? "stop.fill" : "play.fill")
                            .font(.system(size: 15, weight: .semibold))
                    }
                }
                .frame(width: 44, height: 44)
                .foregroundStyle(isPlaying ? Color.white : LoopLabTheme.interactiveBlue)
                .background(
                    isPlaying ? LoopLabTheme.actionBlue : LoopLabTheme.brandTint,
                    in: Circle()
                )
                .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(accessibleAction)
            .accessibilityValue(isPlaying ? "Playing" : isPreparing ? "Preparing" : "Ready")
            .accessibilityHint("Plays this part using the selected \(profile.title) feel.")
            .accessibilityIdentifier("soundKit.preview.\(identifier)")
        }
        .frame(minHeight: 56)
    }

    private func continueFooter(isEnabled: Bool) -> some View {
        Button {
            previewController.stop()
            onContinue()
        } label: {
            Label("Continue", systemImage: "arrow.right")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 50)
        }
        .buttonStyle(SoundKitContinueButtonStyle(isEnabled: isEnabled))
        .disabled(!isEnabled)
        .accessibilityIdentifier("soundKit.continue")
        .accessibilityHint(
            isEnabled
                ? "Continues to camera setup."
                : "Choose a kit and starting feel before continuing."
        )
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .frame(maxWidth: 608)
        .frame(maxWidth: .infinity)
        .background(AccessibleSemanticColors.background(for: colorScheme))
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
