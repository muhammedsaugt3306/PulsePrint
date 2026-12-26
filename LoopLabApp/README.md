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

## Current architecture

- App: app entry point and composition root.
- AppCoordinator: value-based navigation path and new-jam routing.
- JamSessionStore: one current local jam session; a rapid repeated New Jam tap cannot create a duplicate route/session.
- Home: a presentation model backed by a local-library repository protocol and a native SwiftUI screen.
- LoopLabCore: deterministic music grammar, signal interpreter and composition model.
- Core/Audio: CompositionAudioRenderer creates deterministic PCM; LoopAudioEngine is the concrete AVAudioEngine service; LoopAudioEngineOwner is the single lazy app-lifetime owner shared by Sound Kit and Live Jam; SoundKitPreviewController coordinates one-bar auditions; LoopTransport projects bar/beat from real player sample time; LiveJamAudioController owns full-groove intent/UI projection without owning native audio resources.

The production repository currently returns an empty local library. It does not invent sample loops. Persistence and real saved-loop metadata are later M07 work.

Sound Kit has real local auditions. Live Jam now has a touch-only local-audio path that can play the real eight-bar groove while camera sensing remains explicitly off. The sensing route is still gated by Readiness and cannot claim SmartSpectra is ready. Your Loop loads saved-loop metadata by LoopID; durable replay/edit/remix/persistence/sharing remain M07 work. Saved-loop routes never start camera sensing.

## Design constraints

The M02 grayscale shell is historical scaffolding, not the final visual identity. Current M06 work follows the user's Facebook-inspired blue-and-white direction. The Home prototype is the first bounded redesign; screenshot approval, physical-device review and VoiceOver review remain separate acceptance gates. Keep native system typography and controls, useful whitespace and direct actions. Avoid gradients, glass effects, decorative charts, fake waveforms, fabricated content and dashboard cards.

Sound Kit's Preview actions are backed by real local one-shot audio. Live Jam may show real bar position because M04.3 transport is verified in CI; do not invent per-track playheads/meters or sensor-driven activity until their real owners apply those events. Follow the Loop Lab project skill, UI design standard and Apple's Human Interface Guidelines.
