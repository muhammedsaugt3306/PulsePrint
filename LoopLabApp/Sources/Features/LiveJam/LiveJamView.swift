import SwiftUI
import UIKit

struct LiveJamView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Bindable var sessionStore: JamSessionStore

    let sessionID: UUID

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
            } else {
                unavailableContent
            }
        }
        .navigationTitle("Live Jam")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func liveJamContent(selectedKit: SoundKit) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 30) {
                introduction
                selectedKitSection(selectedKit)
                integrationStatus
            }
            .frame(maxWidth: 560, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 24)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .background(AccessibleSemanticColors.background(for: colorScheme))
        .scrollIndicators(.hidden)
        .accessibilityIdentifier("liveJam.scroll")
    }

    private var introduction: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Live Jam is not active yet")
                .font(.largeTitle.weight(.semibold))
                .tracking(-0.5)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            Text("Your kit is selected.")
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("liveJam.kitSelected")

            Text("Live audio and camera sensing are not connected in this M02 build.")
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("liveJam.integrationPending")
        }
    }

    private func selectedKitSection(_ selectedKit: SoundKit) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("SELECTED KIT")

            Text(selectedKit.rawValue)
                .font(.headline)
                .accessibilityIdentifier("liveJam.selectedKit")
        }
    }

    private var integrationStatus: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionLabel("CONNECTION STATUS")
                .padding(.bottom, 8)

            statusRow(title: "Audio engine", value: "Not connected", identifier: "liveJam.audioStatus")
            Divider()
            statusRow(title: "Camera sensing", value: "Not connected", identifier: "liveJam.cameraStatus")

            Text("No music is playing and no camera session is running. Live playback and sensing will be introduced when their real integrations are ready.")
                .font(.footnote)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 16)
        }
    }

    private func statusRow(
        title: String,
        value: String,
        identifier: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline)
                .fixedSize(horizontal: false, vertical: true)

            Text(value)
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier(identifier)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 14)
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .tracking(1.1)
            .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
            .accessibilityAddTraits(.isHeader)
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
