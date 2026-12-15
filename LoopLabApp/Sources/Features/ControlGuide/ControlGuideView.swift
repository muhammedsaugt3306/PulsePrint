import SwiftUI

struct ControlGuideView: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                introduction
                lesson(
                    number: "01",
                    identifier: "controlGuide.pulseLesson",
                    systemImage: "heart.fill",
                    title: "Your pulse shapes the Drums",
                    body: "When Loop Lab receives a fresh, usable pulse signal, it can move the single Drums lane between Light, Steady and Full patterns.",
                    detail: "If the signal is still warming up or becomes unreliable, Loop Lab keeps the current musical state instead of inventing a reading."
                )
                lesson(
                    number: "02",
                    identifier: "controlGuide.breathLesson",
                    systemImage: "lungs.fill",
                    title: "Your breathing shapes the Keys",
                    body: "A fresh breathing-rate signal can move the Keys phrase between Soft, Open and Lifted arrangements.",
                    detail: "The change is musical, not just a volume change. Unusable or stale breathing data is ignored."
                )
                touchLesson
                cameraNote
            }
            .frame(maxWidth: 560, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 36)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .background(AccessibleSemanticColors.background(for: colorScheme))
        .scrollIndicators(.hidden)
        .accessibilityIdentifier("controlGuide.scroll")
        .navigationTitle("Control Guide")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var introduction: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Shape the loop two ways")
                .font(.title2.weight(.semibold))
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("controlGuide.heading")
                .accessibilityAddTraits(.isHeader)

            Text("Use live camera sensing when it is available, or make the same musical choices directly with touch.")
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("controlGuide.introduction")
        }
    }

    private func lesson(
        number: String,
        identifier: String,
        systemImage: String,
        title: String,
        body: String,
        detail: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(LoopLabTheme.brandTint)
                        .frame(width: 44, height: 44)

                    Image(systemName: systemImage)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(LoopLabTheme.interactiveBlue)
                        .accessibilityHidden(true)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(number)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(LoopLabTheme.interactiveBlue)
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Text(body)
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)

            Text(detail)
                .font(.footnote)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(identifier)
    }

    private var touchLesson: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(LoopLabTheme.brandTint)
                        .frame(width: 44, height: 44)

                    Image(systemName: "hand.tap.fill")
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(LoopLabTheme.interactiveBlue)
                        .accessibilityHidden(true)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("03")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(LoopLabTheme.interactiveBlue)
                    Text("Touch is always available")
                        .font(.headline)
                        .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Text("You never need a camera to make the loop. In Live Jam, use the same authored controls directly:")
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)

            controlRow(
                systemImage: "circle.grid.3x3.fill",
                title: "Drums",
                value: "Light · Steady · Full"
            )
            controlRow(
                systemImage: "pianokeys",
                title: "Keys",
                value: "Soft · Open · Lifted"
            )
            controlRow(
                systemImage: "speaker.slash.fill",
                title: "Bass",
                value: "Mute · Solo"
            )
        }
        .accessibilityIdentifier("controlGuide.touchLesson")
    }

    private func controlRow(
        systemImage: String,
        title: String,
        value: String
    ) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(LoopLabTheme.interactiveBlue)
                .frame(width: 28)
                .accessibilityHidden(true)

            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))

            Spacer(minLength: 12)

            Text(value)
                .font(.subheadline)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .multilineTextAlignment(.trailing)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(minHeight: 44)
        .accessibilityElement(children: .combine)
    }

    private var cameraNote: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Camera sensing is optional", systemImage: "camera.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)

            Text("Loop Lab starts the camera only after you choose Enable camera sensing. If sensing cannot connect, the touch controls and local groove remain available.")
                .font(.footnote)
                .foregroundStyle(AccessibleSemanticColors.secondaryLabel(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 4)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("controlGuide.cameraNote")
    }
}
