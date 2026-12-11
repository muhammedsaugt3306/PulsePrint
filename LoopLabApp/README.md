# Loop Lab iOS app

This folder contains the native SwiftUI application target. The platform-independent music and signal rules remain in the sibling LoopLabCore package.

## Requirements

- macOS with Xcode 27.2 or a compatible newer Xcode.
- Swift 6 language mode.
- XcodeGen.

Install XcodeGen with Homebrew, then generate the Xcode project:

    brew install xcodegen
    cd LoopLabApp
    xcodegen generate
    open LoopLab.xcodeproj

Select the LoopLab scheme and an iPhone Simulator in Xcode.

## Tests

From the repository root, generate the project, select an installed iPhone Simulator in Xcode, then use Product > Test. The Bitrise m02_ios_test workflow generates the project and uses Bitrise's prewarmed iOS Simulator to run the app unit and UI tests. It also runs LoopLabCore's Swift package tests.

## Architecture in this first slice

- App: app entry point and composition root.
- AppCoordinator: value-based navigation path and new-jam routing.
- JamSessionStore: one current local jam session; a rapid repeated New Jam tap cannot create a duplicate route/session.
- Home: a presentation model backed by a local-library repository protocol and a native SwiftUI screen.
- LoopLabCore: the existing deterministic music grammar and signal interpreter.

The production repository currently returns an empty local library. It does not invent sample loops. Persistence and real saved-loop metadata are later M07 work.

Sound Kit and Live Jam have their own M02 shell gates. Your Loop now loads saved-loop metadata by LoopID and exposes honest loading, missing and retry states; playback, arrangement editing, remix, persistence and sharing remain later-milestone work. Control Guide and Settings & Privacy still need their own page-by-page gates. No camera session, SmartSpectra SDK or audio engine is started by the saved-loop route.

## Design constraints

The first Home screen is grayscale and structural, not the final visual identity. It uses native system typography and controls, a clear reading hierarchy, useful whitespace and direct actions. It intentionally avoids gradients, glass effects, decorative charts, fake waveforms, fabricated content and dashboard cards.

No external UI skill is required. Follow the Loop Lab project skill, UI design standard and Apple's Human Interface Guidelines. The user's admired visual reference is still required before final colour, type, texture and motion decisions are approved.
