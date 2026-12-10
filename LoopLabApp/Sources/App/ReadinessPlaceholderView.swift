import SwiftUI
import UIKit

struct ReadinessPlaceholderView: View {
    @Bindable var sessionStore: JamSessionStore
    let sessionID: UUID

    private var activeSession: JamSession? {
        guard let session = sessionStore.currentSession, session.id == sessionID else {
            return nil
        }
        return session
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            if let session = activeSession, let selectedKit = session.selectedKit {
                Text("Your kit is set")
                    .font(.title2.weight(.semibold))
                    .accessibilityAddTraits(.isHeader)

                VStack(alignment: .leading, spacing: 6) {
                    Text("SELECTED KIT")
                        .font(.caption.weight(.semibold))
                        .tracking(1.0)
                        .foregroundStyle(Color(uiColor: .label).opacity(0.72))
                    Text(selectedKit.rawValue)
                        .font(.headline)
                        .accessibilityIdentifier("readiness.selectedKit")
                }

                Text("Camera access has not started.")
                    .font(.body.weight(.medium))
                    .accessibilityIdentifier("readiness.cameraNotStarted")

                Text("The next step will explain camera use and ask for permission before positioning begins.")
                    .font(.body)
                    .foregroundStyle(Color(uiColor: .label).opacity(0.72))
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text("This jam is no longer available.")
                    .font(.body)
            }

            Spacer(minLength: 0)
        }
        .padding(24)
        .frame(maxWidth: 560, alignment: .leading)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(uiColor: .systemBackground))
        .navigationTitle("Camera Consent & Positioning")
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("readiness.destination")
    }
}
