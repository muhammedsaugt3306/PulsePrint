import SwiftUI

struct SettingsPrivacyView: View {
    @AppStorage(AppAppearance.storageKey)
    private var appearanceRawValue = AppAppearance.light.rawValue
    @AppStorage(LoopLabInteractionPreferences.hapticsEnabledKey)
    private var hapticsEnabled = true

    private var appearanceBinding: Binding<AppAppearance> {
        Binding(
            get: { AppAppearance(rawValue: appearanceRawValue) ?? .light },
            set: { appearanceRawValue = $0.rawValue }
        )
    }

    var body: some View {
        Form {
            Section("Appearance") {
                Picker("Appearance", selection: appearanceBinding) {
                    ForEach(AppAppearance.allCases) { appearance in
                        Text(appearance.title).tag(appearance)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("settings.appearance")
            }

            Section("Interaction") {
                Toggle("Haptic feedback", isOn: $hapticsEnabled)
                    .accessibilityIdentifier("settings.haptics")
            }

            Section("Camera & privacy") {
                Label("Camera runs only during a sensing jam", systemImage: "camera.fill")
                Label("Raw camera video is not saved", systemImage: "video.slash.fill")
                Label("SmartSpectra session telemetry is off", systemImage: "lock.shield.fill")
            }

            Section {
                Text("Presage authentication and service traffic may still occur while sensing is active.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Settings & Privacy")
        .navigationBarTitleDisplayMode(.inline)
    }
}
