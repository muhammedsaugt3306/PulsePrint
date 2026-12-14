# Loop Lab — M07.6 local WAV export and native sharing

Status: **Accepted in automated CI at exact head `497b11855fa5790685a3c3ab20a08398adbd41d5`. CircleCI run `e3c57c2b-8f4f-4d93-b692-526444595af1` passed standard iPhone 13 150 app unit + 38 UI and compact iPhone 13 mini 150 app unit + 38 UI with zero failures; LoopLabCore also passed. Physical playback/destination compatibility remains open.**
Date: 2026-12-13.

## Objective

Let a user export the exact saved loop as a common audio file and hand it to the iOS system share sheet. Export must work from a saved Your Loop record without restarting camera/sensing, starting loop playback, creating a JamSession, mutating the library record or contacting a server.

The first format is uncompressed stereo WAV (44.1 kHz, 16-bit PCM). This is intentionally chosen before adding a compressed format: it is widely supported, easy to inspect and preserves the current renderer output without adding an encoder dependency. An eight-bar, twenty-second file is approximately 3.53 MB before the WAV header.

## Required preflight

Rechecked before implementation:
- AGENTS.md and skills/looplab/SKILL.md;
- MILESTONE-07.md and MILESTONES.md;
- LOCAL-PERSISTENCE-V1.md;
- M07-3-DETERMINISTIC-REPLAY.md;
- M07-5-DETERMINISTIC-REMIX.md;
- SCREEN-05-YOUR-LOOP.md;
- UI-DESIGN-STANDARD.md and SCREEN-ARCHITECTURE.md;
- IMPECCABLE-NATIVE-IOS-REFERENCE.md;
- TWXSTARS-ENGINEERING-REFERENCE.md and TWXSTARS-UIUX-RULES.md;
- UI-UX-QUALITY-GATE.md and M06-SCREEN-BY-SCREEN-PLAN.md;
- current SavedLoopDestinationView / SavedLoopViewModel / AppCoordinator / UITestDependencies / HomeNavigationUITests;
- current CompositionAudioRenderer and LoopAudioEngine;
- current LoopLabCore Composition / MusicalEvent / InstrumentTrack models;
- current saved-loop repository and record ownership;
- current TWXstars source, phase notes and functional tests;
- Apple AVAudioFile and UIActivityViewController documentation.

TWXstars source/test review:
- For You cache continuity: preserve useful visible content while a background refresh runs.
- Search generation: every new user intent invalidates older asynchronous work; late success/error cannot replace current intent.
- Video resource cache: every prepared resource has one owner, bounded lifetime and explicit disposal; do not copy its video-specific singleton or decoder limits.
- Functional navigation tests: inject deterministic loaders, block the network, and assert preserved state/scroll/request count rather than only checking widget existence.
- Phase 2/4/6/8 notes reinforce recovery copy, request ownership, route continuity, bounded resources and regression tests.

No Flutter visuals or architecture are copied. The export uses native Swift concurrency, AVFAudio and UIKit/SwiftUI.

## Export source of truth

The exporter receives the exact SavedLoopRecord loaded for the current saved-loop route.

It uses the same CompositionAudioRenderer that LoopAudioEngine.prepare uses to produce the percussion, bass and keys PCM tracks. It must not reconstruct a Composition from LoopSummary or regenerate a new composition from a seed.

The exporter:
1. renders the saved record's Composition using CompositionAudioRenderer at its 44.1 kHz default;
2. mixes the three deterministic mono track buffers to stereo;
3. applies one documented master soft limiter before integer PCM conversion so the file cannot hard-clip when track buffers overlap;
4. writes 16-bit little-endian linear PCM WAV through AVAudioFile and AVAudioPCMBuffer;
5. verifies the final file is present and has the expected frame count;
6. returns a unique URL inside the app-owned temporary LoopLabExports directory.

The playback and export path share the same per-track renderer. The export master limiter is an output-stage safety measure; do not claim physical playback and exported loudness are identical until listening comparison is completed.

The current CompositionAudioRenderer maximum duration is 60 seconds. The exporter must reject invalid/unsupported compositions through the renderer's existing validation and must not allocate an unbounded output buffer.

## File ownership and cleanup

- The WAV is a temporary share artifact, not a new saved-library record.
- It is not written to Application Support, iCloud, a Loop Lab server or any remote endpoint.
- The source SavedLoopRecord remains unchanged.
- Filenames are sanitized and unique; user titles are not used as raw filesystem paths.
- File creation and PCM rendering happen off the main actor.
- Write in bounded PCM chunks instead of allocating a second full-length stereo buffer.
- A failed/cancelled export removes its partial file.
- Navigating away while preparing cancels the request and invalidates its generation.
- A late result from an obsolete request is immediately deleted and cannot present a share sheet.
- The share file remains available for the entire native share presentation.
- Share-sheet completion or cancellation removes the temporary file and returns the export state to idle.
- A second export cannot start while one is preparing or while its share sheet is active.
- Cleanup may remove only files inside the owned LoopLabExports directory; never accept an arbitrary file URL for deletion.

## Ownership

### SavedLoopAudioExporting

Injected protocol used by the saved-loop export presentation model. It exposes asynchronous export and cleanup operations so tests can control success, failure, cancellation and file ownership.

### CompositionAudioExportService

Production implementation. It renders and writes off-main using a cancellable worker task. It uses AVAudioFile's PCM-buffer write path and validates output before returning its URL.

### SavedLoopExportViewModel

Route-level state owner:
- idle;
- preparing;
- failed;
- ready-to-share (represented by one owned temporary URL).

It has:
- one export generation;
- one cancellable export task;
- one current SavedLoopRecord request;
- a retry path that uses the same record;
- cleanup after share completion/cancel;
- stale-result rejection and duplicate-tap protection.

It does not own AVAudioEngine, AVAudioSession, camera, SmartSpectra or JamSession.

### Native share sheet

A small native UIKit activity-controller bridge presents the system UI with the exported file URL. The system share sheet is the only share UI; do not build a custom destination grid or copy another app's sharing design.

The iOS target is iPhone-only. If a future target adds iPad, the presentation must use an anchored popover as required by UIActivityViewController.

## Your Loop UI contract

Keep the existing screen hierarchy, scroll behavior, playback owner, Remix action, camera truth and Delete confirmation.

Replace the now-outdated "sharing isn't connected" part of the informational section with one compact **EXPORT & SHARE** section after Loop Details and before Camera.

Content:
- concise copy: **Create a WAV copy of this loop and share it from your device.**
- one plain-blue secondary **Export audio** action;
- native SF Symbol square.and.arrow.up;
- minimum 44 × 44 pt hit target.

Playback remains the only filled blue primary action. Remix and Export remain plain-blue secondary actions. Delete stays destructive and visually separate at the bottom.

No waveform, cover card, export percentage, file-size tile, progress ring, nested card, decorative divider or second filled CTA.

States:
- Idle: **Export audio**.
- Preparing: small native ProgressView and **Preparing audio…**; only the export action is disabled. Existing saved details and playback state remain visible.
- Failed: **This loop couldn't be exported. Try again.** with **Try again**; the saved record remains available.
- Ready: present the native iOS share sheet with the WAV.
- Share cancelled: dismiss harmlessly, clean the temporary file and return to Idle. Do not claim that the file was shared or saved.
- Share completed: clean the temporary file and return to Idle. Do not infer the destination or claim a successful upload.
- Route exit during preparation: cancel and clean partial output.
- App leaves active scene during preparation: cancel safely; a share sheet already presented owns its file until dismissal.

## Accessibility and visual gate

- Preserve semantic Dynamic Type and VoiceOver reading order.
- Export action is discoverable by the label **Export audio**, not icon alone.
- Keep 44 pt minimum touch target.
- Loading and failure are described with text, not color alone.
- Light/dark, AX3, contrast and scroll reachability remain covered.
- Use one action style and spacing language consistent with the accepted Your Loop / Remix screens.
- No hairline borders, nested cards or oversized marketing-style headings.

## Tests

Audio service:
- file has RIFF/WAVE signature and PCM16 stereo format;
- sample rate is 44.1 kHz;
- frame count and duration match the source Composition;
- both channels contain finite, non-silent samples;
- mixed output stays within the signed 16-bit range without hard clipping;
- same Composition produces identical PCM content across exports;
- unique file names do not overwrite;
- invalid Composition fails truthfully;
- cancellation/failure removes partial output;
- cleanup refuses URLs outside the owned export directory.

View model:
- idle -> preparing -> ready-to-share;
- idle -> preparing -> failed -> retry -> ready-to-share;
- duplicate activation is ignored;
- cancellation invalidates late completion;
- stale export completion is cleaned and never presented;
- share completion/cancel cleans the owned file and returns to idle.

UI:
- populated Your Loop exposes one Export audio action with minimum target size;
- tapping it presents the native share sheet with a WAV file;
- dismiss/cancel returns to the same saved loop with playback state intact;
- export failure preserves the saved loop and exposes Retry;
- no camera, SmartSpectra or JamSession is created;
- replay and Remix still work;
- delete confirmation and mutation remain unchanged;
- AX3 light/dark passes on standard iPhone 13 and compact iPhone 13 mini;
- normal-size idle/preparing/error screenshots pass Impeccable/TWXstars review.

Production acceptance:
- exact-head CircleCI passes LoopLabCore plus complete standard/compact app/UI suites;
- both xcresult bundles upload;
- file metadata/content is inspected in CI;
- physical iPhone verifies Save to Files/AirDrop or another available share destination and plays the exported WAV on speaker and headphones.
- Simulator tests do not prove physical audio quality, recipient-app compatibility or successful real-world delivery.

## Explicitly out of scope

- MP3/AAC compression or bitrate settings;
- cloud upload, account sync or a Loop Lab backend;
- automatic social posting;
- generated cover artwork or waveform;
- arbitrary sequencer editing, sound replacement or mix controls;
- storing exported copies permanently inside the library;
- recording raw camera frames or physiological streams.
