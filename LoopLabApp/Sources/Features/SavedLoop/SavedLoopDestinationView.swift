import SwiftUI

struct SavedLoopDestinationView: View {
    let loopID: UUID

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This saved loop is ready for playback and editing in a later milestone.")
                .font(.body)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("yourLoop.message.\(loopID.uuidString)")

            Spacer(minLength: 0)
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .navigationTitle("Your Loop")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }
}
