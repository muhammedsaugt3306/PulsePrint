# Decision 0001 — Native iOS app foundation

Date: 2026-12-10  
Status: Accepted for M02

## Context

Loop Lab's product direction and platform-independent music core are complete. The repository still needs a native iOS application target, a clear navigation owner, a session owner and a local-library boundary. The user has confirmed that the product should be implemented in Swift and SwiftUI and must not look like a generic AI-generated interface.

## Decision

- Build the iPhone application with SwiftUI and target iOS 17 or later.
- Keep LoopLabCore platform-independent and add it to the app as a local Swift package dependency.
- Use a value-based NavigationStack path with lightweight route identifiers.
- Keep the current jam session in a dedicated JamSessionStore.
- Keep saved-loop reads behind a LoopLibraryRepository protocol.
- Implement Home / My Loops first, in grayscale, with empty, loading, populated and recoverable error states.
- Use native system typography and controls until the user supplies and approves the final visual reference.
- Use the connected Bitrise macOS Xcode 27.2 stack for iOS builds and Simulator tests; do not pretend a Linux runner can compile SwiftUI.

## Consequences

- XcodeGen is used as the project manifest/generation tool so the project structure is reviewable in source control.
- The generated Xcode project is ignored; it is reproducibly generated from LoopLabApp/project.yml.
- No camera, SmartSpectra or audio engine is started by Home.
- Sound Kit, Your Loop, Control Guide and Settings remain route shells until their own page gates.
- Bitrise is already connected to the repository. The repository-root bitrise.yml is validated; the first macOS build and Simulator test run remain pending.
- The provisional bundle identifier must be confirmed before signing or distribution.

## Rejected shortcuts

- A Linux build is not presented as an iOS build.
- Fake saved loops, fake sensor readings, fake audio playback and decorative waveform UI are not used.
- A polished visual theme is not selected without inspecting and confirming the user's reference.
