import SwiftUI

struct ControlGuideView: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text("Shape the loop two ways")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("controlGuide.heading")
                    .accessibilityAddTraits(.isHeader)

                lesson(
                    identifier: "controlGuide.pulseLesson",
                    systemImage: "heart.fill",
                    title: "Pulse · Drums",
                    body: "A usable pulse signal changes the rhythm between Light, Steady and Full."
                )
                lesson(
                    identifier: "controlGuide.breathLesson",
                    systemImage: "lungs.fill",
                    title: "Breathing · Keys",
                    body: "Breathing rate selects Soft, Open or Lifted phrases. Chest movement shapes the tone."
                )
                lesson(
                    identifier: "controlGuide.abdomenLesson",
                    systemImage: "waveform.path",
                    title: "Abdomen · Bass",
                    body: "Accepted abdominal movement shapes the volume and changes the phrase between Hold, Groove and Run."
                )

                VStack(alignment: .leading, spacing: 8) {
                    Label("Touch is always available", systemImage: "hand.tap.fill")
                        .font(.headline)
                        .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Open Drums, Bass or Keys to choose a pattern or phrase. Mute and Solo are available on every track.")
                        .font(.body)
                        .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityIdentifier("controlGuide.touchLesson")

                VStack(alignment: .leading, spacing: 8) {
                    Label("Camera sensing is optional", systemImage: "camera.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                    Text("The camera starts only when you enable it. While signals warm up or become unreliable, the groove keeps playing and touch still works.")
                        .font(.footnote)
                        .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("controlGuide.cameraNote")
            }
            .frame(maxWidth: 560, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 32)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .background(AccessibleSemanticColors.background(for: colorScheme))
        }
        .background(AccessibleSemanticColors.background(for: colorScheme))
        .scrollIndicators(.hidden)
        .accessibilityIdentifier("controlGuide.scroll")
        .navigationTitle("Control Guide")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func lesson(
        identifier: String,
        systemImage: String,
        title: String,
        body: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: systemImage)
                .font(.headline)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
            Text(body)
                .font(.body)
                .foregroundStyle(AccessibleSemanticColors.label(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(identifier)
    }
}
