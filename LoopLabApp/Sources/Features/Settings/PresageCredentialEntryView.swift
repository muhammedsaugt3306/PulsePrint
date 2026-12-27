import SwiftUI

/// The only credential entry surface. A user never needs to disclose an API key
/// to Loop Lab's website or support team; only the on-device SDK receives it.
struct PresageCredentialEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var key = ""
    @State private var storageError = false
    let actionTitle: String
    let onSave: (String) -> Bool

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField("Presage API key", text: $key)
                        .textContentType(.none)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .accessibilityIdentifier("presage.apiKey")
                    if storageError {
                        Text("Could not save the key on this device. Try again or continue without camera.")
                            .font(.footnote)
                            .foregroundStyle(.primary)
                            .accessibilityIdentifier("presage.storageError")
                    }
                } header: {
                    Text("Enter your own key")
                } footer: {
                    Text("Saved only in this device’s Keychain. SmartSpectra authenticates directly with Presage. Loop Lab’s server never receives your key.")
                }
                Section {
                    Link("Get a key from Presage",
                         destination: URL(string: "https://physiology.presagetech.com/")!)
                    .accessibilityIdentifier("presage.getKey")
                }
                Section {
                    Button(actionTitle) {
                        guard let value = LocalPresageCredentialInput.normalized(key) else { return }
                        if onSave(value) {
                            key = ""
                            dismiss()
                        } else {
                            storageError = true
                        }
                    }
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .disabled(LocalPresageCredentialInput.normalized(key) == nil)
                    .accessibilityIdentifier("presage.saveKey")
                } footer: {
                    Text("You can replace or remove your key in Settings & Privacy.")
                }
            }
            .navigationTitle("Connect SmartSpectra")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { key = ""; dismiss() }
                        .accessibilityIdentifier("presage.cancel")
                }
            }
            .tint(LoopLabTheme.interactiveBlue)
            .onDisappear { key = "" }
        }
    }
}
