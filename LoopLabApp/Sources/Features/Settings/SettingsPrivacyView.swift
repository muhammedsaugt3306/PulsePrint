import SwiftUI

struct SettingsPrivacyView: View {
    let hasSavedLoops: Bool
    let onDeleteAllLoops: () async -> Bool
    let hasLocalCredential: () -> Bool
    let onSaveCredential: (String) -> Bool
    let onRemoveCredential: () -> Bool
    @State private var keySaved = false
    @State private var showsCredentialEntry = false
    @State private var credentialError = false
    @State private var isConfirmingDelete = false
    @State private var isDeleting = false
    @State private var deletionError = false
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
                Button("Delete all saved loops", role: .destructive) {
                    deletionError = false
                    isConfirmingDelete = true
                }
                .disabled(!hasSavedLoops || isDeleting)
                .frame(minHeight: 44, alignment: .leading)
                .accessibilityIdentifier("settings.deleteAllLoops")
                if isDeleting {
                    ProgressView("Deleting loops")
                }
                if deletionError {
                    Text("Couldn’t delete your loops. Try again.")
                        .foregroundStyle(.primary)
                }
            } header: {
                Text("Library")
            }

            Section("SmartSpectra") {
                LabeledContent("API key", value: keySaved ? "Saved on device" : "Not set")
                    .accessibilityIdentifier("settings.presageStatus")
                Button(keySaved ? "Replace API key" : "Add API key") {
                    credentialError = false
                    showsCredentialEntry = true
                }
                .frame(minHeight: 44, alignment: .leading)
                .accessibilityIdentifier("settings.presageEdit")
                if keySaved {
                    Button("Remove API key", role: .destructive) {
                        credentialError = !onRemoveCredential()
                        keySaved = hasLocalCredential()
                    }
                    .frame(minHeight: 44, alignment: .leading)
                    .accessibilityIdentifier("settings.presageRemove")
                }
                if credentialError {
                    Text("Could not remove the key. Finish any active jam and try again.")
                        .font(.footnote)
                        .foregroundStyle(.primary)
                }
            }

            Section {
                Text("Presage authentication and service traffic may still occur while sensing is active.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear { keySaved = hasLocalCredential() }
        .sheet(isPresented: $showsCredentialEntry, onDismiss: {
            keySaved = hasLocalCredential()
        }) {
            PresageCredentialEntryView(actionTitle: "Save key", onSave: onSaveCredential)
        }
        .alert("Delete all loops?", isPresented: $isConfirmingDelete) {
            Button("Delete all loops", role: .destructive) {
                guard !isDeleting else { return }
                isDeleting = true
                Task {
                    deletionError = !(await onDeleteAllLoops())
                    isDeleting = false
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This permanently removes every saved loop from this device.")
        }
        .navigationTitle("Settings & Privacy")
        .navigationBarTitleDisplayMode(.inline)
    }
}
