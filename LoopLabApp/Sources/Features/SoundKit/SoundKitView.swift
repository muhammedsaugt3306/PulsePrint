import SwiftUI
import UIKit

private enum SoundKitTextStyle {
    static var secondary: Color {
        Color(uiColor: .label).opacity(0.72)
    }
}

struct SoundKitView: View {
    @Bindable var sessionStore: JamSessionStore

    let sessionID: UUID
    let onContinue: () -> Void

    private var activeSession: JamSession? {
        guard let session = sessionStore.currentSession, session.id == sessionID else {
            return nil
        }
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
    }

    private func soundKitContent(for session: JamSession) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 30) {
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
        .background(Color(uiColor: .systemBackground))
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            continueFooter(isEnabled: session.selectedKit != nil)
        }
    }

    private var introduction: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Choose your sound")
                .font(.largeTitle.weight(.semibold))
                .tracking(-0.5)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            Text("Pick the musical palette for this jam.")
                .font(.body)
                .foregroundStyle(SoundKitTextStyle.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func kitSelection(selectedKit: SoundKit?) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("AVAILABLE KIT")
                .font(.caption.weight(.semibold))
                .tracking(1.1)
                .foregroundStyle(SoundKitTextStyle.secondary)
                .accessibilityAddTraits(.isHeader)

            VStack(alignment: .leading, spacing: 0) {
                Button {
                    _ = sessionStore.selectKit(.afroGroove, for: sessionID)
                } label: {
                    HStack(alignment: .center, spacing: 16) {
                        Text(SoundKit.afroGroove.rawValue)
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.primary)

                        Spacer(minLength: 8)

                        Image(
                            systemName: selectedKit == .afroGroove
                                ? "checkmark.circle.fill"
                                : "circle"
                        )
                        .font(.system(size: 22, weight: .medium))
                        .foregroundStyle(.primary)
                        .accessibilityHidden(true)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 16)
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(SoundKitOptionButtonStyle(isSelected: selectedKit == .afroGroove))
                .accessibilityLabel(SoundKit.afroGroove.rawValue)
                .accessibilityValue(selectedKit == .afroGroove ? "Selected" : "Not selected")
                .accessibilityHint("Selects Afro Groove for this jam.")
                .accessibilityIdentifier("soundKit.option.afroGroove")

                Text("A rhythm-led palette built around percussion, bass and keys.")
                    .font(.subheadline)
                    .foregroundStyle(SoundKitTextStyle.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay {
                Rectangle()
                    .strokeBorder(
                        Color.primary.opacity(selectedKit == .afroGroove ? 0.68 : 0.24),
                        lineWidth: selectedKit == .afroGroove ? 1.5 : 1
                    )
            }
        }
    }

    private var instrumentRoles: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("THREE PARTS OF THE GROOVE")
                .font(.caption.weight(.semibold))
                .tracking(1.1)
                .foregroundStyle(SoundKitTextStyle.secondary)
                .padding(.bottom, 8)
                .accessibilityAddTraits(.isHeader)

            instrumentRole(
                number: "01",
                title: "Drums / percussion",
                description: "Set the rhythm and movement."
            )
            Divider()
            instrumentRole(
                number: "02",
                title: "Bass",
                description: "Anchor the groove and give it weight."
            )
            Divider()
            instrumentRole(
                number: "03",
                title: "Keys / melody",
                description: "Carry the tune and its harmony."
            )
        }
    }

    private func instrumentRole(
        number: String,
        title: String,
        description: String
    ) -> some View {
        HStack(alignment: .top, spacing: 16) {
            Text(number)
                .font(.caption.monospacedDigit().weight(.semibold))
                .foregroundStyle(SoundKitTextStyle.secondary)
                .frame(width: 28, alignment: .leading)
                .padding(.top, 2)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)

                Text(description)
                    .font(.body)
                    .foregroundStyle(SoundKitTextStyle.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 15)
    }

    private func continueFooter(isEnabled: Bool) -> some View {
        VStack(spacing: 0) {
            Divider()

            Button(action: onContinue) {
                Text("Continue")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 48)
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
        .background(Color(uiColor: .systemBackground))
    }

    private var unavailableContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This jam is no longer available.")
                .font(.title2.weight(.semibold))
                .accessibilityAddTraits(.isHeader)
            Text("Return to Home and start a new jam.")
                .font(.body)
                .foregroundStyle(SoundKitTextStyle.secondary)
            Spacer(minLength: 0)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(uiColor: .systemBackground))
    }
}

private struct SoundKitOptionButtonStyle: ButtonStyle {
    let isSelected: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                Color.primary.opacity(
                    configuration.isPressed ? 0.12 : (isSelected ? 0.06 : 0)
                )
            )
    }
}

private struct SoundKitContinueButtonStyle: ButtonStyle {
    let isEnabled: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(
                isEnabled
                    ? Color(uiColor: .systemBackground)
                    : Color(uiColor: .label)
            )
            .background(
                isEnabled
                    ? Color(uiColor: .label)
                    : Color(uiColor: .label).opacity(0.08)
            )
            .overlay {
                Rectangle()
                    .strokeBorder(
                        Color(uiColor: .label).opacity(isEnabled ? 1.0 : 0.46),
                        lineWidth: 1
                    )
            }
            .opacity(configuration.isPressed ? 0.78 : 1.0)
    }
}
