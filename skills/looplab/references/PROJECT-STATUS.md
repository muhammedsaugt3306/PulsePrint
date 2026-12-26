# Loop Lab — project status

As of: 2026-12-26.
Repository currently named: muhammedsaugt3306/PulsePrint (user plans to rename it manually).
Product name: **Loop Lab**.

## 2026-12-26 — owner feedback and pending refinement candidates

Cumulative release candidate: [PR #3](https://github.com/muhammedsaugt3306/PulsePrint/pull/3) at `d5d1daff3787df7f86f5186f7c2d101cb7390826`, [CircleCI #528](https://app.circleci.com/workflow/f5b1a8c3-a85b-4f07-b4ac-c6aaafc1aa49). The production source is unchanged from the previous candidate. It preserves the starting feel on restart, applies a fresh snapshot after audio preparation, excludes blocked rate histories and distinguishes a connected camera from useful live inputs.

Previous validation #526 passed Core; both iPhone simulators passed 276/277 and failed the identical pulse-fixture assertion because median 97.5 maps exactly to 0.5. The corrected test independently checks normalized pulse, blocked breathing and changed fingerprint. Matching package [#529](https://app.circleci.com/workflow/9f2fc2c3-7f28-4b92-9ba0-42b509c26eac) is pending; App/Core trees match. Public Build 311 remains in place until both new workflows succeed. No private credential is included in the public package.

**Demo acceptance:** Real physical iPhone; show accepted SmartSpectra measurements in Live Jam, clearly audible signal-driven changes, and two sessions with the same sound kit and different arrangements. Keep narration brief; never present synthetic fixtures as live inputs. Physical verification and the demo remain open.

**Owner feedback, Dec 26 — release acceptance reopened.** Build 311 is installed privately; repeated-sounding music, missing Bass phrase controls, and excessive/repetitive UI text and unsafe action placement are owner-reported defects. Automated success is not a substitute for physical audio/UI acceptance.
- Library refinement: [48f08e9](https://github.com/muhammedsaugt3306/PulsePrint/commit/48f08e966fd4f05a20f944f6dd6a8d54807cacfa), CircleCI [#524](https://app.circleci.com/workflow/9e661518-7645-4808-8b49-fd0040cad7b6) running. Prior #523 passed Core and 267/268 standard iPhone tests; explicit native Cancel alert correction is under validation; compact regression remains required.
- Audio/guide refinement: [2e60379](https://github.com/muhammedsaugt3306/PulsePrint/commit/2e60379fe8ccba06e66ead3a0968db85801f8c2f), CircleCI [#525](https://app.circleci.com/workflow/ad29f5e6-1656-4ec0-883c-6d8fca9c922d) running. Candidate adds genuine Hold/Groove/Run Bass variants, quality-gated bar-boundary abdomen control and direct touch, corrected canonical player buffers, shared-key variants, differentiated percussion, starting intensity, stale-expression and background handling, and a condensed Control Guide. Requires full CI plus physical listening.
- Still open: late-valid body fingerprint adoption, two genuinely different real-device sessions, saved-loop detail/replay/export/delete hierarchy, New Jam and camera-readiness polish, additional sound palettes (not exposed as fake options), and final demo. See the [owner refinement contract](https://github.com/muhammedsaugt3306/PulsePrint/blob/2e60379fe8ccba06e66ead3a0968db85801f8c2f/skills/looplab/references/PRODUCTION-REFINEMENT-20261226.md). Do not merge or publish a new IPA on the strength of source edits alone. Build 311 remains the public key-free baseline, not an accepted demo.

## 2026-12-26 — Build 311 packaged and publicly verified

- Version-number correction: historical Build 310 (Dec 15) was from `862374f7ed9abda04637213031afdab236ed4d61`, an ancestor of the current green app source. The earlier Dec 26 package numbered 308 used the newer source but had a non-monotonic version number; Build 311 supersedes that package without changing any app/Core source.

- Main synchronized at `35fd1c6444b8bafb0f4af72389fb6e6c6523311e` with both historical branches preserved; app/Core source matches `8de8fde` exactly.
- CircleCI packaging [job #287](https://app.circleci.com/workflow/bc597dec-a539-4cb5-b3e3-c6a7354ec043/job/979b9468-ee8e-48c7-b0ce-1ac60b70b2d8) passed on the packaging-only commit `9b6491d7ebe4e78f75fb73cf5e57b9e660461112`. The release branch differs from the current source/documentation snapshot only in `.circleci/config.yml`; no app/Core changes.
- Build 311: unsigned Release ARM64, bundle `com.looplab.ios`, version 0.1.0 (311), minimum iOS 17.0, 32,921,016 bytes. [IPA](https://kurtstechservices.xyz/loop/downloads/LoopLab-iOS-Build311-unsigned.ipa) · [manifest](https://kurtstechservices.xyz/loop/downloads/LoopLab-iOS-Build311-manifest.txt). SHA-256 `e85dc35302cb2d53e1d252804e509438db2735019d313674afd184353679b64f`. Archive and metadata verified; public re-download matches manifest, no embedded API key or private OAuth plist.
- New VPS Termalin connector reachable; CircleCI GitHub statuses and public artifact API reachable. The authenticated CircleCI CLI is not installed/configured on the inspected VPS. No change to LivePersona/Telviq.
- Physical iPhone verification remains mandatory; specifically verify queued expression events when capture becomes invalid/stale and temporary overrides during backgrounding. No app code change since CI green.
- [DEV draft](../../../docs/submission/DEV-SUBMISSION-DRAFT.md) now follows the official entry sections. Do not publish without demo and owner review. Deadline Dec 27 at 11:59 PM PST / Dec 28 at 8:59 AM WAT.

## 2026-12-25 — M05.6 GREEN on CircleCI Pipeline #520 (authoritative checkpoint)

- **Branch:** `codex/m05.6-abdomen-expression-20261221`
- **Verified exact app-source head:** `8de8fde548ab8cb29cad75a430382b15d677c664`
- **CircleCI Pipeline #520** (workflow `aeb61e41-c23e-4ebc-8fdd-5f8c49986031`):
  - `looplab-core` (job **284**): **SUCCESS**
  - `looplab-ios` (job **285**): **SUCCESS — 534/534 passed, 0 failures, 0 skipped, 0 build errors**
    - iPhone 13 (`LoopLab-standard-iphone13.xcresult`): **267/267** (`succeeded`)
    - iPhone 13 mini (`LoopLab-compact-iphone13-mini.xcresult`): **267/267** (`succeeded`)
- **What M05.6 fixed and verified in CI:**
  - All five requested SmartSpectra channels now connect to authored musical paths (Pulse → Drums, Breathing rate → Keys phrase, Chest trace → Keys tone/filter, Abdomen trace → Bass expression/velocity/duration/syncopation, stable Happy/Surprise → temporary one-bar `LIFT`/`SPARK` events).
  - Deterministic body-derived session fingerprint incorporates accepted pulse, breath, chest, abdomen and expression inputs without wall-clock randomness or creating a body session from expression alone.
  - Resolved the Live Jam AX3 contrast/wrapping regression carried over from M05.5 (`d7e1f98`): restored single-row `HStack` for `LIVE INPUTS` + DEBUG Signal Inspector, removed AX3 decorative tracking, changed non-interactive signal cell headings from `interactiveBlue` (`4.32:1` light mode) to `primaryText` (`18.82:1` light / `17.01:1` dark), added explicit `secondarySurface` cell backgrounds, and added `liveJam.abdomenSignal` UI assertions.
  - Visually inspected both `LiveJam-accessibility-xxxl` screenshots from job **285** on iPhone 13 and iPhone 13 mini.
- **Public web surface:** `https://kurtstechservices.xyz/loop/` (`/loop/api/health` returned HTTP `200`, static/status only; still reports `76f6bf68` / `core-green-ios-pending` until updated on the VPS).
- **Still open before Round Two deadline (Dec 27, 2026, 11:59 PM PST / Dec 28, 8:59 AM WAT):**
  1–3. Build 311, VPS update, and main synchronization completed Dec 26.
  4. Sign and install privately with Presage OAuth/App Attest (`PresageService-Info.plist` local only; never committed).
  5. Complete physical-iPhone five-channel + two-session differentiation proof, camera-loss/recovery/Mute/Solo tests, audio listening and VoiceOver.
  6. Record 60–90 s physical-iPhone demo video and publish the single DEV submission from `docs/submission/DEV-SUBMISSION-DRAFT.md`.

## 2026-12-15 — Build 307 Live Jam gameplay foundation integrated

The M05.4 chest-trace branch now includes the later Build 307 signal-first Live Jam surface, authored Drums/Bass/Keys visualizations, truthful body-to-music move feedback, output-route/volume startup checks, transport-advancement verification, the branded AppIcon, and the native Control Guide. Historical integration checkpoint; superseded by M05.6 (`8de8fde`).

## Historical snapshot — 2026-12-14 (superseded by M05.6 above)

**Older dated build sections below are historical evidence snapshots and must not be interpreted as the current milestone.**

- **M00 + M01 complete.**
- **M02 complete at engineering-foundation scope.** Build #130/#136 closed the automated foundation. Do not resume M02 as active.
- **M03 automated production-sensing + reliability gate is GREEN; physical proof remains open.** Latest exact head `875989d061dcec9eeb67513ac7e81df7c9ef2c11` passed CircleCI run `3806f3b6-3306-433d-b3fa-49f50ad14e75`: LoopLabCore **21/21**; iPhone 13 **184 app unit + 39 UI**; iPhone 13 mini **184 app unit + 39 UI** = **467/467, 0 failures**. The regression retains explicit consent, real SDK lifecycle/live snapshots, bounded 3-attempt startup (7 s per attempt), 450 ms / 1.2 s backoff, fatal-vs-transient classification, ~2 s teardown, background/route cancellation, distinct network-vs-biometric warm-up states, responsive touch/audio fallback and AX3 light/dark reachability.
- **Fresh exact-head public physical package verified.** CircleCI device-package run `a994722d-edcf-42a2-a7d3-82015d25f3b4` / job `9f20f57d-46e0-4478-ba69-75d40a24fcb6` produced unsigned Release ARM64 **Build 304** from `875989d061dcec9eeb67513ac7e81df7c9ef2c11`. Bundle `com.looplab.ios`, minimum iOS 17.0, version 0.1.0 (304), SHA-256 `739118f9a4087096e4c92fd70bce4ef444ffdc3e18b431884fd62c2f80984b1e`. Public copy https://livepersona.app/downloads/LoopLab-iOS-Build304-unsigned.ipa was downloaded back and matched byte-for-byte. Manifest confirms `smartspectra_credential=not-embedded` and `presage_oauth_configuration=not-embedded`. This package is for touch-only/audio review; private OAuth/App Attest signing and genuine physical signal proof remain outstanding.
- **M04 active.** M04.2 audition #269, M04.3 transport #274, M04.4 real touch-only groove #290, Live Jam stage #292, M04.5 Mute #294 and **M04.6 Solo #297** are accepted automated checkpoints. Build #297 = LoopLabCore 14/14 + standard 89 unit/24 UI + compact 89 unit/24 UI = **240/240, 0 failures**. Physical listening/lifecycle quality is still open.
- **M05 authored gameplay/audio gate is green in automated CI; physical acceptance remains open:** exact head `875989d061dcec9eeb67513ac7e81df7c9ef2c11` passed CircleCI run `3806f3b6-3306-433d-b3fa-49f50ad14e75`: LoopLabCore **21/21**; iPhone 13 **184 app unit + 39 UI**; iPhone 13 mini **184 app unit + 39 UI** = **467/467, 0 failures**. This full regression includes Sound Kit light/dark contrast, selection continuity, instrument previews, Dynamic Type/touch targets, Live Jam/Readiness/Your Loop accessibility and authored Drums/Keys gameplay. Physical SmartSpectra causality, audio listening, speaker/headphone transitions, loop seams, thermal/battery and spoken VoiceOver remain open. Public unsigned Release ARM64 **Build 304** is verified at [https://livepersona.app/downloads/LoopLab-iOS-Build304-unsigned.ipa](https://livepersona.app/downloads/LoopLab-iOS-Build304-unsigned.ipa) (SHA-256 `739118f9a4087096e4c92fd70bce4ef444ffdc3e18b431884fd62c2f80984b1e`); the manifest confirms neither a reusable SmartSpectra key nor the OAuth plist is embedded, so use it for re-signed touch-only/audio checks, not live-sensing proof.
- **M05.3 signal intelligence is in progress on branch codex/m05-signal-intelligence-20261215.** The implementation candidate adds bounded in-memory histories for all five requested SmartSpectra channels, separates SDK sample cadence from app delivery cadence, reports per-channel freshness/confidence/stability/validation, preserves pulse when only chest visibility is invalid, coalesces high-frequency sensor publication to SwiftUI, and adds a Debug-only Signal Inspector. Automated tests have been added, but this slice is **not accepted yet**: exact-branch CircleCI and physical-iPhone cadence/quality verification are pending. See [M05.3-SIGNAL-INTELLIGENCE.md](M05.3-SIGNAL-INTELLIGENCE.md).
- **M06 main-flow convergence accepted in automated CI.** Exact commit 3524227099facdf67bfea94b707a6a839d34086c passed Build #302: Core 14/14, standard 89 app unit + 24 UI, compact 89 app unit + 24 UI = **240/240, 0 failures**. Builds #300/#301 were CI-infrastructure supersessions only. Physical-device visual review and actual VoiceOver remain open.
- **M07.0 transient Finish → Your Loop is accepted in automated CI.** Product implementation commit a5162cae2b93db925fcb8c1b5ad596ad19449314 is contained unchanged in tested head 45ad6fc93fe86cb24aada208435a202f008e1e3a. Finish is the in-content 44 pt action; toolbar variants from Builds #305–#308 remain rejected. CircleCI passed the exact iPhone 13 + iPhone 13 mini Apple-audit path, including Finish/result UI and AX3 light/dark checks.
- **M07.1 versioned local persistence infrastructure is accepted in automated CI.** Storage commit 810b9e0c6ca003e713b85baf5a285fd7f998d7a8 is contained unchanged in tested head 45ad6fc93fe86cb24aada208435a202f008e1e3a. Its 10 LocalLoopLibraryRepository tests are part of the 105/105 app-unit suite on both simulators. The earlier Swift 6.2.4 Linux 10/10 + warnings-as-errors evidence remains supplemental.
- **M07.2 Save + production local-library wiring is accepted in automated CI.** Exact head a7640569f1f8d85bc859ff4086ae4c10941385ad passed CircleCI run 0b39357e-e934-4143-91fc-1ceb96e9c041: Core 14/14; iPhone 13 111/111 app + 28/28 UI; iPhone 13 mini 111/111 app + 28/28 UI = **292/292, 0 failures**. Both xcresult bundles uploaded. Save success/failure/retry, exact Composition persistence, explicit XCUITest repository isolation, Home refresh and Your Loop AX3 light/dark all passed. Normal-size unsaved/saved/error screenshots on both device classes were visually reviewed against the Loop Lab Impeccable/TWXstars gate and accepted.
- **M07.3 deterministic saved-loop replay is accepted in automated CI.** Exact head 71e1323513e4c8827a76e0f748a7a3ebdf446374 passed CircleCI run c01b2a08-e353-4fae-98a5-1ce77c5b9296: Core 14/14; iPhone 13 117/117 app + 28/28 UI; iPhone 13 mini 117/117 app + 28/28 UI = **304/304, 0 failures**. Full-record loading, exact Composition prepare/play, Pause/Resume, interruption/background handling, Back cleanup, reopen-to-Ready, no JamSession/audio-engine-on-open, and Your Loop AX3 light/dark all passed. Both xcresult bundles uploaded. Normal-size Ready/Playing screenshots on both device classes were visually reviewed against the Loop Lab Impeccable/TWXstars gate and accepted.
- **M07.4 local delete/ownership controls are accepted in automated CI.** Exact head fa6b8ebbea16422c91947797707056ec51f51900 passed CircleCI run 2c6f52a1-ab2c-4a10-8484-d3643d1dd68d: Core 14/14; iPhone 13 127/127 app + 31/31 UI; iPhone 13 mini 127/127 app + 31/31 UI = **330/330, 0 failures**. Delete-one/delete-all persistence, route ownership, replay stop-before-delete, Home refresh, failure-preserving retry, saved-loop AX3 light/dark and both xcresult uploads passed. Normal-size delete-one/delete-all confirmations and delete failure states were visually reviewed on both device classes and accepted under the Loop Lab Impeccable/TWXstars gate.
- **M07.5 deterministic Groove Feel remix is accepted in automated CI.** Exact head ba9653b9413cfdb71fbd3d2352e9d58f83b8680f passed CircleCI run 86c675b1-c5cf-4ee8-b423-bd489e73c86b: Core 19/19; iPhone 13 140 app + 35 UI; iPhone 13 mini 140 app + 35 UI = **369/369, 0 failures**. Original-preserving Lighter/Original/Fuller transforms, preview Pause/Resume, Save Remix, failure retry, source-route continuity, Home refresh and AX3 light/dark passed. Both xcresult bundles uploaded. Normal-size Fuller selection, preview and save-error screenshots were visually reviewed on both devices and accepted. Physical-device remix listening remains open.
- **M07.6 local WAV export and native sharing is accepted in automated CI.** Exact head `497b11855fa5790685a3c3ab20a08398adbd41d5` passed CircleCI run `e3c57c2b-8f4f-4d93-b692-526444595af1`: iPhone 13 150 app unit + 38 UI, iPhone 13 mini 150 app unit + 38 UI, zero failures; LoopLabCore passed. The prior 43.99999999999994 pt accessibility measurement was corrected to a deliberate 46 pt Export/Retry hit region. WAV export/share lifecycle, error/retry, preparing/cancel, native share sheet and AX3 gates are green. Physical playback/destination compatibility and fresh manual screenshot inspection remain separate checks.
- **M08.1 Live Jam production-feel slice is accepted in automated CI; physical review remains open.** Tactile controls, optional single-owner haptics, compact performance header, lane-attached Drums/Keys selectors, touch-only instructional-copy removal and explicit lane/footer placement tests are implemented. The AX3 regression found in the first hierarchy run was fixed without weakening audits: accessibility sizes now use a deliberate vertical header. The latest full regression on exact app-source head `875989d` passed the 467/467 two-device run above. The durable interaction contract is `M08-PRODUCTION-FEEL-CONTROL-MAP.md`. Physical iPhone feel, haptic tuning, VoiceOver and visual approval remain open; M08 as a whole is not complete.
- **M08.2 OAuth/App Attest configuration path is green in automated CI; physical authentication remains open:** the runtime resolves Presage OAuth from a private local `PresageService-Info.plist`, gives OAuth precedence, fails closed on invalid configuration, and checks authentication before requesting camera permission. The app target declares the App Attest environment; public CircleCI/Bitrise packages reject both reusable API keys and the private OAuth plist. Exact head `875989d` passed the 467/467 two-device run above. Presage registration for Bundle ID `com.looplab.ios` plus the Apple Team ID, private plist, local signing and physical OAuth/App Attest proof remain outstanding. Build 304 is deliberately key/config-free and cannot prove live sensing.
- **CircleCI fallback is GREEN.** Latest exact app-source head is `875989d061dcec9eeb67513ac7e81df7c9ef2c11` / run `3806f3b6-3306-433d-b3fa-49f50ad14e75`: LoopLabCore 21/21 + iPhone 13 184 unit/39 UI + iPhone 13 mini 184 unit/39 UI = **467/467, 0 failures**. Both Xcode runs ended `TEST SUCCEEDED`; standard and compact `.xcresult` bundles were uploaded. The exact simulators ran on Xcode 27.1 against iOS 27.0; keep one macOS validation run per candidate and continue cancelling duplicate-project runs.
- **Contest-readiness priority:** official Round Two deadline is **Dec 27, 2026 at 11:59 PM PST**. Judges verify SmartSpectra use from the public repo and demo video and score underlying technology, UX/usability and originality/creativity. Primary category is Best Game or Interactive Experience; the entry should also select Best Accessibility or Wellbeing Use only through non-medical mindful/creative play. Detailed strategy: M10-WINNING-SUBMISSION-PLAN.md.
- **M05 authored arrangement slice is green in automated CI and remains submission-blocking on physical proof.** Latest tested app-source head `875989d` verifies fresh stable pulse→bar-quantized authored Drums patterns and breathing→bar-quantized authored Keys phrases, touch selection of the same states, stale/invalid rejection, truthful LIVE INPUTS, Mute/Solo authority and the accepted Live Jam performance-surface hierarchy. Real-iPhone SmartSpectra listening/signal proof remains mandatory; no submission-ready claim is allowed yet.
- Active M05 signal-intelligence validation branch: codex/m05-signal-intelligence-20261215; prior accepted gameplay/audio baseline remains on codex/m05-gameplay-audio-ux-20261214.
- Main-memory synchronization rule: after each accepted milestone or material gate change, refresh README + PROJECT-STATUS + MILESTONES (and relevant milestone references) on main even when production code remains on a feature branch.

## CircleCI M07.2 Save + persistent Home library — GREEN (2026-12-12)

- Exact tested head: **a7640569f1f8d85bc859ff4086ae4c10941385ad**.
- CircleCI run: **0b39357e-e934-4143-91fc-1ceb96e9c041**.
- LoopLabCore: **14/14**.
- iPhone 13: **111/111 app unit + 28/28 UI**.
- iPhone 13 mini: **111/111 app unit + 28/28 UI**.
- Total: **292/292 automated executions, 0 failures**.
- Both xcodebuild runs ended TEST SUCCEEDED; standard and compact exit codes were 0.
- Artifact upload succeeded for both xcresult bundles.
- Focused paths green on both devices: Save success -> Home row, failed Save -> Retry -> success, Your Loop AX3 light, Your Loop AX3 dark.
- Production app entry now uses LocalLoopLibraryRepository.applicationSupport(); deterministic test repositories require an explicit XCUITest fixture signal.
- Save persists the exact finished Composition under the result UUID and refreshes the existing HomeViewModel from the same repository.
- Normal-size unsaved, saved and error screenshots on both device classes passed the Loop Lab Impeccable/TWXstars visual review: one restrained blue primary action, native SF Symbols, open spacing and no decorative card/gradient/glow treatment.
- Physical-device persistence/relaunch inspection remains a separate manual gate.
- Next bounded M07 slice: deterministic replay from SavedLoopRecord without camera/SmartSpectra startup.

## CircleCI M07.0 + M07.1 acceptance — GREEN (2026-12-12)

- Exact tested repository head: **45ad6fc93fe86cb24aada208435a202f008e1e3a**.
- CircleCI run: **18f89676-bf00-4d34-a67d-b1a79fb5a5ba**; workflow `looplab-ios-validation`.
- macOS: Xcode 27.1 / Apple silicon `m4pro.medium`.
- Exact acceptance simulators created by CI: iPhone 13 + iPhone 13 mini on installed iOS 27.0 runtime.
- LoopLabCore: **14/14**.
- iPhone 13: **105/105 app unit + 27/27 UI**.
- iPhone 13 mini: **105/105 app unit + 27/27 UI**.
- Total: **278/278 automated executions, 0 failures**.
- Both xcodebuild runs ended `TEST SUCCEEDED`; standard and compact exit codes were 0.
- Artifact upload succeeded for both xcresult bundles.
- M07 Finish lifecycle, transient result truthfulness, Your Loop AX3 light/dark audits, and M07.1 persistence tests all passed on both devices.
- This closes M07.0 and the M07.1 storage-infrastructure gate. It does **not** claim physical-device audio/VoiceOver/SmartSpectra acceptance and does not imply Save/replay/edit/share are implemented.
- Next bounded slice: wire the accepted local repository into production and add a truthful Save state/action with failure/retry behavior before persistent Home-library behavior.

## Build #302 — M06 main-flow convergence GREEN (2026-12-12)

- Exact tested app/source commit: 3524227099facdf67bfea94b707a6a839d34086c.
- LoopLabCore: **14/14**.
- Standard iPhone 13: **89/89 app unit + 24/24 UI**.
- Compact iPhone 13 mini: **89/89 app unit + 24/24 UI**.
- Total: **240/240 automated executions, 0 failures**.
- Both device screenshot/result-bundle steps and artifact deployment passed.
- Build #300 had a compact XCUITest simulator background-assertion failure; exact-head Build #301 was then aborted by Bitrise after **Lost connection to build agent** while compact tests were passing. No source change was made for either infrastructure event.
- Build #302 is the clean exact-head acceptance run.
- Accepted presentation: restrained rounded primary actions, stable Sound Kit percussion icon, concise Camera Setup, visible readiness state, one-line Live Jam Drums lane, truthful sample-time playhead and normal-size Live Jam screenshot evidence.
- Product-owner physical-device visual/VoiceOver review remains separate; this automated M06 convergence gate is closed.
- **Next implementation slice: M07.0 truthful Finish → transient Your Loop result.**

## Build #293 — current green Live Jam Release IPA (2026-12-12)

- Workflow m03_device_bootstrap: SUCCESS on commit 4634914bc7218915e2f59d7db1c45f39cc971f8f.
- Release configuration, Release-iphoneos, arm64, iOS 17+, bundle com.looplab.ios.
- Version 0.1.0 / CFBundleVersion 293.
- SHA-256: a7467873377277c355bc527dd6cad15d4743335203b10222fadc5c7c4b92ac8f.
- Public IPA: https://livepersona.app/downloads/LoopLab-iOS-Build293-unsigned.ipa
- Server-side file and public re-download both match the Bitrise manifest byte-for-byte.
- This IPA contains the Build #292-green Live Jam stage. It predates the new M04.5 mute controls.

## M04.5 — real per-track mute slice (2026-12-12)

- Added real Mute/Unmute for percussion, bass and keys through the shared LoopAudioEngineOwner.
- Muting changes AVAudioPlayerNode gain only; composition and sample-time transport remain unchanged.
- LiveJamAudioController owns mutedTracks and resets it for a new/restarted session.
- Added unit and UI coverage for real gain changes, inactive-state rejection and minimum hit targets.
- Full standard + compact CI regression is pending before acceptance.

## Build #288 / #290 — current M04.4 Release + regression gate GREEN (2026-12-12)

- Build #288 workflow m03_device_bootstrap: SUCCESS on app-source commit 3e93ef85644d6d3ad6bc95ac8b90a1cfb8276d39.
- Xcode configuration: Release; output: Release-iphoneos; executable architecture: arm64.
- Bundle com.looplab.ios; iOS 17 minimum; version 0.1.0; CFBundleVersion 288.
- Build #288 IPA SHA-256: e0e54a9ce1ac4d3717a5c9242139dff54085834136126879f146c0aabec5c2b0.
- Public IPA: https://livepersona.app/downloads/LoopLab-iOS-Build288-unsigned.ipa.
- Public HTTP fetch and SHA-256 re-download verification passed against the Bitrise manifest.
- Build #289 failed only because new LoopAudioEngineOwnerTests used Swift 6-incompatible async autoclosure/NSLock test code; no app source failure was reported.
- Commit 5ba3b2fd6eee789bbd9306569c82977532225d71 changes only that test harness.
- Exact-head Build #290: SUCCESS. Standard iPhone 13 and compact iPhone 13 mini Xcode test steps both passed; screenshot/diagnostic export and artifact deployment also passed.
- Since the only source difference between Build #288 and Build #290 is the test file, Build #288 is the current physical-device M04.4 candidate.
- M04 is not complete until the physical listening/lifecycle checklist passes on an iPhone.

## Build #280 — M04.4 audio logic held; accessibility gate correction required (2026-12-12)

- Exact tested M04.4 source commit: `ae16341a8794a579993d944390e9380a15c02d33`.
- LoopLabCore and project generation passed; the standard iPhone 13 Xcode step reached the UI suite.
- The run failed on three accessibility assertions, not on the new audio-controller/unit behavior:
  - Readiness AX3 light: `readiness.introductionExplanation` contrast failed while its very tall AX3 frame extended into the reduced viewport created by the new two-action footer.
  - Readiness AX3 dark: the same node/frame failed.
  - Live Jam AX3 dark: the **second** `performAccessibilityAudit` in the same launch, after scrolling, reported an unassociated “Potentially inaccessible text” node. The first strict audit in that launch passed.
- The project’s established Build #127/#130 rule is one strict Apple audit per fresh screen/appearance; later AX3 scrolling is verified by reachability/geometry. The redundant second Live Jam audit is removed without changing the first audit or any threshold.
- Readiness is corrected in production, not hidden from the audit: its oversized large-title introduction is reduced to a native `.title2`, section rhythm tightens from 30/12 pt to 24/8 pt, and the touch-only action receives a robust 48 pt minimum height. This keeps the explanation inside a cleaner AX3 viewport and also advances the anti-oversized-text design rule.
- No audio-state assertion, camera truth boundary, accessibility threshold or sensor gate is weakened.
- Replacement full standard + compact regression is required before M04.4 can close.

## Build #274 — M04.3 audio-clock transport GREEN (2026-12-12)

- Exact tested commit: `61c733221630761e1dc04c61ad9106000b59fcf9`.
- Build #273 on the same commit failed only because XCUITest could not obtain/terminate the simulator target app; compact testing never started. No product source changed in response.
- Exact-head retry Build #274: **SUCCESS**.
- LoopLabCore: **14/14**.
- Standard iPhone 13: app unit **62/62** + UI **23/23**.
- Compact iPhone 13 mini: app unit **62/62** + UI **23/23**.
- Total: **184/184** executions including LoopLabCore, 0 failures.
- The new seven-test LoopTransport suite is included in the 62 app-unit total on both simulators.
- Transport is projected from AVAudioPlayerNode sample time and the exact rendered frame count; no SwiftUI timer or wall-clock counter owns musical time.
- M04.3 adds no playhead UI and makes no physical-device synchronization claim.

## Build #269 / #270 — M04.2 green regression + public Release device candidate (2026-12-12)

- Exact tested app-source commit: `4d5954501596e6b3e9c0810ad93827d7bfb7315d`.
- Build #269 workflow `m02_ios_test`: **SUCCESS**.
- LoopLabCore: **14/14**.
- Standard iPhone 13: app unit **55/55** + UI **23/23**.
- Compact iPhone 13 mini: app unit **55/55** + UI **23/23**.
- Simulator total: **156/156**; including LoopLabCore: **170/170**.
- All 11 SoundKitPreviewController tests passed, including real audio-completion callback state, replacement/stale-completion rejection, preparation/playback failure, interruption and route-exit stop behaviour.
- Sound Kit light/dark Apple accessibility audits, AX3 Dynamic Type and the three Preview minimum-hit-target checks passed on both simulator sizes.
- Build #266's disabled-Continue/subtitle contrast and sub-44-point preview findings are fixed without weakening audit thresholds.
- Build #270 workflow `m03_device_bootstrap`: **SUCCESS** from the same source commit, unsigned **Release** configuration, ARM64, iOS 17 minimum, bundle `com.looplab.ios`, version 0.1.0 / build 270.
- Build #270 SHA-256: `91e0356b30fc67236dc86760e006865c3971b9e4bef452cedb88a7cf79ef5ca4`.
- Public IPA: https://livepersona.app/downloads/LoopLab-iOS-Build270-unsigned.ipa
- Public server returned HTTP 200 with the expected 32,011,840-byte artifact.
- Physical-iPhone playback/listening remains required; CI does not prove sound quality.

## Build #254 — M04.1 audio foundation and full cross-device regression GREEN (2026-12-12)

- Tested commit: cfafbc3b7a9be65434d0306c2f3aa474f7b18a24 on codex/m03-device-bootstrap-smartspectra-20261211.
- Bitrise workflow: m02_ios_test, status SUCCESS.
- LoopLabCore test step: SUCCESS.
- Standard iPhone 13: app unit 44/44, UI 22/22.
- Compact iPhone 13 mini: app unit 44/44, UI 22/22.
- Total: 132 successful test executions, 0 failures across both simulator sizes.
- All seven CompositionAudioRendererTests passed, including eight-bar/20-second duration, three track buffers, deterministic PCM, loop-tail wrapping, finite/bounded samples, supported sample rates and duration bounds.
- The previously failing testLibraryFailureShowsRetryAndRecovers passed in the compact run.
- Both Xcode test steps, result-bundle capture, screenshot/diagnostic export and artifact deployment succeeded.
- Build #254 verifies M04.1 source only; it does not prove audible output on a physical iPhone.

## Build #221 — Home contrast passes; compact test-manager timeout (2026-12-11)

- Exact tested commit: 9b7ad340f46f5253d92821ce37ceab6f55517c39.
- Standard iPhone 13 Xcode test step: SUCCESS.
- Compact iPhone 13 mini app unit tests: 37/37 passed.
- Compact UI run: the strict Home empty/populated light/dark audits, Sound Kit light/dark audits, Readiness, Live Jam and Your Loop checks emitted passing results. The Xcode step nevertheless reported testLibraryFailureShowsRetryAndRecovers as failed after the test session restarted following an unexpected exit.
- The attached crash log is for Apple's testmanagerd process and reports LIBXPC / XPC_EXIT_REASON_SIGTERM_TIMEOUT; it is not a Loop Lab app crash. The xcodebuild log shows the automation session starting and the test-manager process exiting before the recovery test produced a result.
- Treat this as a simulator/test infrastructure timeout pending exact-head reproduction, not as proof of a product regression and not as a green build.
- Build #222 reran the exact same commit without source changes but remained in the Xcode test step without emitting log output for over an hour. It was aborted to release the worker and produced no test result. The workspace plan does not expose Bitrise test-report API results, so the raw xcodebuild log and crash artifact are the available evidence.

## M04.1 — local audio foundation started (2026-12-12)

- Read MILESTONE-04.md, MUSIC-ENGINE.md and CODE-ORGANIZATION-STANDARD.md before implementation.
- Composition now preserves its requested bar count, which is necessary to calculate exact loop duration even when the last event is not at the end of the composition.
- Added an offline deterministic PCM renderer for the three authored instrument roles. Initial original synthesis covers kick/clap/hat percussion, bass and electric-piano-like keys.
- Added a single-owner AVAudioEngine service with three looping AVAudioPlayerNode tracks, independent track gain, master gain and explicit pause/resume/stop.
- Rendering runs in a detached preparation task; it is not performed on the audio render callback. The engine is not connected to UI and does not start automatically.
- Added tests for 8-bar duration, three audible track buffers, deterministic PCM, bounded finite output, loop-boundary bass-tail wrapping, sample-rate validation and maximum duration.
- This first slice does not yet expose a bar-accurate transport clock/playhead or live note-level editing; AVAudioPlayerNode loops the pre-rendered buffer. PCM allocation is bounded to 8–48 kHz and 60 seconds. CI verification is the next gate.
- Build #254 passed the M04.1 renderer tests. M04.2's one-bar instrument audition controls are implemented in source and await the next CI regression. Physical-iPhone playback, sound quality, loop seam, interruption and route testing remain unverified.

## M04.2 — Sound Kit instrument auditions (2026-12-12)

- Added a single-owner preview controller that lazily creates the AVAudioEngine service only after an explicit audition tap. The app coordinator owns the controller; SwiftUI does not own native audio resources.
- The audition composer creates a deterministic one-bar, 96 BPM Afro Groove composition. The playback service schedules only the requested percussion, bass or keys track; the other two players are stopped.
- The Sound Kit screen now exposes three labelled Preview actions. Previewing does not select the kit, start the camera or change the jam session.
- One preview can play at a time. Tapping the active preview stops it; choosing another instrument replaces the current preview. It stops on natural one-bar completion, screen exit, explicit Continue or audio interruption/headphone removal.
- Preparation is asynchronous and generation-guarded; late preparation results cannot restart playback after the user cancels or changes route.
- A failure is shown as a retryable state. No waveform, playback indicator or success state is fabricated.
- Added controller tests for composition duration/track selection, replacement, stop, auto-completion, preparation failure, cancellation race, interruption and shutdown. UI tests assert all three actions are labelled and meet minimum touch targets.
- CI and physical-iPhone listening are pending for M04.2. The original procedural timbres remain prototypes, not final sound-quality approval.

## Latest acceptance-artifact verification — Build #136 GREEN (2026-12-11)

- Build #130 remains the first complete automated M02 gate on source/test commit `3b4d429b`: 112/112 executions passed.
- Build #136 tested commit `762653748ba85509281b6ae6170c8c3bcf9ed57b`; app source and UI-test behavior are unchanged from the Build #130 green baseline. The intervening changes are documentation plus Bitrise artifact preservation.
- Build #136: LoopLabCore **14/14**; standard iPhone 13 app unit **27/27** + UI **22/22**; compact iPhone 13 mini app unit **27/27** + UI **22/22**. Total **112/112**, 0 failures.
- Both result-bundle capture scripts, dual-device screenshot export and artifact deployment passed.
- Private Bitrise artifacts now contain separate `standard-iphone13--...` and `compact-iphone13mini--...` PNG sets plus separate manifests.
- Build #135's compact `Failed to terminate com.looplab.ios` launch error did not reproduce on exact-head Build #136; do not change the launch helper from that one transient run.
- Bitrise status SUCCESS; cost **0 credits**.
- Remaining M02 work is manual only: product-owner screenshot approval, physical-iPhone VoiceOver review and physical-iPhone smoke review.
- PR #1 remains draft/unmerged. M03 remains blocked.

## Latest verification — Build #130 GREEN (2026-12-11)

- Current milestone: **M02 — Native iOS foundation**. Automated simulator gate is green; M02 is still open for manual acceptance. M03 has not started.
- Exact tested source/test commit: `3b4d429b341c0f57ce4733c907dd08ea9428b2d0`.
- LoopLabCore: **14/14**.
- Standard iPhone 13: app unit **27/27**, UI **22/22**.
- Compact iPhone 13 mini: app unit **27/27**, UI **22/22**.
- Total: **112 successful test executions, 0 failures**.
- Both Xcode test steps, screenshot/diagnostic export and artifact deployment succeeded. Bitrise status SUCCESS; cost **0 credits**.
- The validated test contract performs one strict Apple accessibility audit per screen/appearance on a fresh launch, then verifies later AX3 scroll sections with deterministic reachability/layout assertions.
- Runtime product truth remains unchanged: M02 does not start production camera/SmartSpectra or audio playback.
- Remaining M02 gates: product-owner screenshot approval; actual VoiceOver spoken-navigation/focus-order review; physical-iPhone smoke review with observations.
- PR #1 remains draft and unmerged. Do not start M03 until those manual gates close.

## Previous cross-device checkpoint — Build #101 (2026-12-11)

- Current milestone: **M02 — Native iOS foundation**. M03 has not started.
- Tested commit: 3c96d331 on `codex/m02-native-ios-foundation-20261210`; PR #1 remains open, draft and unmerged.
- Build #101 reran the exact Build #100 source commit; no source changes were included in that verification run.
- LoopLabCore: 14/14. Native app unit tests: 27/27 on both simulator sizes.
- Standard iPhone 13 UI suite: 22/22 passed.
- Compact iPhone 13 mini UI suite: 20/22 passed; workflow status **ERROR**.
- The Readiness entry reset is verified: the AX3 introduction heading is fully inside the scroll viewport on entry. Standard Readiness AX3 light/dark passes.
- The only compact failures are Readiness AX3 in light and dark after scrolling to the positioning section. Apple's audit reports the introduction heading partly clipped at (24, -141, 217.33, 281.67).
- This means the initial inherited-Sound-Kit-offset theory is not the remaining cause. Your Loop and Live Jam AX3 light/dark audits pass on both simulator sizes; all other compact UI tests passed.
- Next: add a local semantic system-background surface to the Readiness introduction heading and section labels, matching the proven Your Loop heading treatment. Keep the Apple audit and contrast thresholds unchanged; capture the positioning viewport and rerun the full workflow.
- M02 remains open. Screenshot approval, actual VoiceOver spoken-navigation and physical-iPhone review remain outstanding. Do not start M03 yet.

## Latest verification attempts — Builds #102 and #103 (2026-12-11)

- Current milestone: **M02 — Native iOS foundation**. M03 has not started. PR #1 remains open, draft and unmerged.
- Both builds tested the same exact source commit `d7c9d33c7e7a0fa240e70b2628194eb60df1365b` on `codex/m02-native-ios-foundation-20261210`; neither changed source.
- Build #102: LoopLabCore 14/14; native app unit tests 27/27; standard iPhone 13 UI suite 21/22. The single failure was `Failed to terminate com.looplab.ios:5432` during the XCUITest fresh-launch path. Compact iPhone 13 mini was skipped. Bitrise cost: 0 credits.
- Build #103: LoopLabCore 14/14; standard iPhone 13 UI suite 21/22. The single failure was Apple's AX3 contrast audit in dark appearance for “Understand what the camera is for, then position yourself for a stable jam.” The corresponding light Readiness audit and the other 21 UI tests passed. Compact iPhone 13 mini was skipped. The Xcode log compiled the app unit-test target but contained no app-unit test execution results; no app-unit pass is claimed for this run. Bitrise cost: 0 credits.
- Build #103 did not reproduce Build #102's launch/termination error. Keep the two findings separate; do not change the launch helper unless that failure reproduces.
- Source review found that the Readiness introduction heading and section labels have local semantic system-background surfaces, but the introduction explanation does not. Next: add the same dynamic system-background surface and a stable accessibility identifier to that paragraph, assert it is fully visible at AX3 in both appearances, and rerun the complete standard + compact workflow. Keep Apple's audit and contrast thresholds unchanged.
- M02 remains open. Screenshot approval, actual VoiceOver spoken-navigation and physical-iPhone review remain outstanding. Production camera/SmartSpectra and audio remain intentionally disconnected until M03/M04.
## Latest verification attempt — Build #105 (2026-12-11)

- Current milestone: **M02 — Native iOS foundation**. M03 has not started. PR #1 remains open, draft and unmerged.
- Tested exact candidate commit `33f26862a115922e6ab0e9ceca14afc904adae08` on `codex/m02-native-ios-foundation-20261210`.
- LoopLabCore: 14/14. Native app unit tests: 27/27.
- Standard iPhone 13 UI suite: 20/22. Both failures are the newly added Readiness AX3 light/dark assertions requiring the entire introduction explanation to fit inside the initial scroll viewport. The failures occur before `performAccessibilityAudit`, so Build #105 does not yet verify whether the paragraph's contrast correction passes.
- The screen contract requires the introduction heading to be fully visible on entry; at AX3, subsequent explanatory content may extend below the initial viewport and remain reachable through normal scrolling. The test must audit the paragraph in its own visible viewport rather than require it to fit alongside the heading.
- Compact iPhone 13 mini was skipped after the standard suite failed. Bitrise cost: 0 credits.
- Build #104 was aborted before test results and is not a product/CI failure finding. Build #105 completed normally and surfaced the test assertion issue.
- Next: retain the fully visible entry-heading assertion; verify the explanation text and scroll reachability; after scrolling it into view, run a separate strict Apple audit in light and dark. Do not lower audit thresholds or suppress contrast findings.
- M02 remains open. Screenshot approval, actual VoiceOver spoken-navigation and physical-iPhone review remain outstanding. Production camera/SmartSpectra and audio remain intentionally disconnected until M03/M04.
## Latest verification attempt — Build #108 (2026-12-11)

- Current milestone: **M02 — Native iOS foundation**. M03 has not started. PR #1 remains open, draft and unmerged.
- Exact tested commit: `56b37b4c92e206bb86293313b81c5383d24f452c`.
- LoopLabCore: 14/14 passed. Native app unit tests: 27/27 passed.
- Standard iPhone 13 Readiness AX3: light and dark both passed. This verifies the corrected strategy of keeping the introduction heading anchored on entry and auditing the explanation in its own visible viewport.
- Standard Your Loop remains the blocker. Apple's audit reports contrast on `yourLoop.arrangementUnavailable` (“Arrangement details aren't available in this build.”) during later section audits; the element frame is `(24, 668.33, 342, 249.33)`.
- Build #99 had passed Your Loop with the same secondary foreground; current source already gives the full scroll-content container a semantic system-background. The next isolated candidate adds the same local semantic background directly to the three explanatory text nodes and makes UI tests bring each exact node fully into view before auditing.
- Compact iPhone 13 mini was skipped after the standard failure. Bitrise cost: 0 credits.
- Screenshot artifacts and diagnostics were published. M02 remains open; manual screenshot approval, VoiceOver and physical-iPhone review remain outstanding.

## Latest verification attempt — Build #111 (2026-12-11)

- Current milestone: **M02 — Native iOS foundation**. M03 has not started. PR #1 remains open, draft and unmerged.
- Exact tested commit: `7f116a81e3c1b81a62fd207a36400f4bdcdc9826`.
- Your Loop semantic paragraph surfaces compiled. The standard AX3 tests failed before the relevant Apple contrast audit because repeated full `swipeUp()` gestures overscrolled the target paragraphs.
- Geometry proves the overshoot: Arrangement heading `(24, -435, 330.33, 51.33)`; Arrangement explanation `(24, -373.67, 342, 249.33)`; Playback heading `(24, -71.33, 235.67, 102.33)`; reported scroll frame `(0, 0, 390, 844)`.
- This is a test-positioning failure, not evidence that the new semantic surfaces fail contrast. Keep the surfaces and Apple's audit unchanged.
- Compact iPhone 13 mini was skipped after the standard failure. Bitrise cost: 0 credits.
- Next isolated correction: replace full-page swipe loops with a bounded bidirectional drag helper that converges the exact AX3 target into the viewport without overshooting; then rerun standard + compact.

## Latest verification attempt — Build #114 (2026-12-11)

- Current milestone: **M02 — Native iOS foundation**. M03 has not started. PR #1 remains open, draft and unmerged.
- Exact tested commit: `915ce64582d7c8d8776990e29c49edcd35fce4f5`.
- LoopLabCore 14/14 passed; native app unit tests 27/27 passed.
- Standard UI executed 22 methods with five assertion failures, all inside three AX3 methods: Readiness dark and Your Loop light/dark. Readiness light passed.
- Build #111's overscroll assertions are resolved; the bounded helper reached the actual audits.
- Readiness dark: the introduction explanation passes its dedicated audit, then is re-reported at the later Camera audit while still hittable. Next: isolate Camera so the already-verified intro is non-hittable.
- Your Loop light/dark: visible `yourLoop.kit` is a real contrast finding; add a direct semantic background and an initial top-viewport audit. Arrangement passes its dedicated audit but is re-reported at the later Playback audit while still hittable; isolate sequential section viewports instead of suppressing the finding.
- Compact iPhone 13 mini was skipped after standard failure. Bitrise cost: 0 credits.
- Next candidate changes only these semantic surfaces/test viewport contracts; no feature behavior, camera/audio ownership or audit threshold changes.

## Latest verification attempt — Build #117 (2026-12-11)

- Current milestone: **M02 — Native iOS foundation**. M03 has not started. PR #1 remains open, draft and unmerged.
- Exact tested commit: `425c0261924d6edefd8252c36c26a74599e27e5e`.
- LoopLabCore 14/14 passed; native app unit tests 27/27 passed.
- Readiness failures are viewport isolation: clipped intro heading during the intro-explanation audit (y=-109) and `SELECTED KIT` still visible during the later Camera audit.
- Your Loop has one genuine visible contrast defect: `yourLoop.kit` still fails light/dark despite a local background. Arrangement contrast is no longer reported.
- Your Loop Playback/Camera failures are geometry assertions: body-only positioning can push a heading offscreen, and `isHittable` is too weak as the only prior-section-hidden signal.
- Next docs-first candidate: `yourLoop.kit` -> native SwiftUI `.primary`; add stable selected-kit heading ID; isolate Readiness intro/selected-kit block by frame; position Your Loop heading+body pairs as whole sections and use frame-based previous-section isolation.
- Compact iPhone 13 mini was skipped after standard failure. Build #117 cost 0 credits. M02 remains open.
## Latest verification attempt — Build #120 (2026-12-11)

- Current milestone: **M02 — Native iOS foundation**. M03 has not started. PR #1 remains open, draft and unmerged.
- Exact tested commit: `94375baf7c4a1fad5534b0b9b19b920b128096f5`.
- Build #120 confirms the recent accessibility instrumentation is overfitted: Readiness whole-section assertions require geometry that cannot fit at AX3, and Your Loop still reports `yourLoop.kit` after direct background + `.primary` while new whole-section assertions fail valid scrollable layouts.
- Proven checkpoints now control the next change: Build #99 (`154387ce`) passed Your Loop AX3 light/dark on both simulator sizes; Build #108 (`56b37b4c`) passed Readiness AX3 light/dark on standard iPhone 13.
- Next docs-first correction: restore Your Loop production source + its two AX3 methods from Build #99; restore only the two Readiness AX3 methods from Build #108. Keep all other source/tests, strict Apple audits and M02 truth boundaries unchanged.
- Then rerun the complete standard + compact workflow. A green standard run is not enough; compact evidence is required before automated M02 closure.
- Manual screenshot approval, actual VoiceOver and physical-iPhone review remain open.
## Latest verification attempt — Build #123 (2026-12-11)

- Current milestone: **M02 — Native iOS foundation**. M03 has not started. PR #1 remains open, draft and unmerged.
- Exact tested commit: `5a28cb24f3087548e6f73ba0c008c204795c12c6`.
- The checkpoint restoration worked: the standard Xcode step now reports a single UI failure instead of the recent Your Loop/geometry cascade.
- Remaining failure: dark Readiness contrast on `readiness.introductionExplanation` at frame `(24, 184.67, 302.33, 373.33)`.
- LoopLabCore 14/14 passed. Compact iPhone 13 mini was skipped because the standard step failed.
- The paragraph already has an explicit local system-background surface. Its remaining UIKit-bridged semantic foreground is the same class of issue previously resolved for the Live Jam title by commit `e0c7c68` using native SwiftUI `.primary`.
- Next docs-first source slice: switch only that Readiness explanation foreground to `.primary`; preserve background, typography, identifier, geometry and strict Apple audit. Then rerun standard + compact.
- Manual screenshot approval, VoiceOver spoken-navigation/focus-order review and physical-iPhone M02 smoke remain open.
## Latest verification attempt — Build #126 (2026-12-11)

- Current milestone: **M02 — Native iOS foundation**. M03 has not started. PR #1 remains open, draft and unmerged.
- Exact tested commit: `9fa2468122d15c6fc032648084fb9daac82319de`.
- LoopLabCore 14/14 and native app unit tests 27/27 passed.
- Standard UI: 20/22. Failures are dark-only: `readiness.introductionExplanation` and `yourLoop.arrangementHeading`.
- Readiness `.primary` did not resolve its recurring dark contrast finding.
- Your Loop source is byte-for-byte identical to Build #99 and the shared semantic-color helper is unchanged; Build #99 passed that screen in light/dark on both simulator sizes. Build #126 therefore creates contradictory audit evidence rather than proof of a source regression.
- Compact iPhone 13 mini was skipped after standard failure. Cost: 0 credits.
- Next: exact-head reproducibility rerun with no source/test changes. Do not add another style patch unless the same node reproduces.
- Manual screenshot approval, VoiceOver and physical-iPhone review remain open.
## Latest verification attempt — Build #127 (2026-12-11)

- Current milestone: **M02 — Native iOS foundation**. M03 has not started. PR #1 remains draft/unmerged.
- Exact commit: `6db15f38f66c7cb7795aec940e6e16c71f093831`. Only docs differ from Build #126; app/test source is identical.
- LoopLabCore 14/14; app unit 27/27; standard UI 21/22.
- Build #126 had two dark failures: Readiness explanation and Your Loop Arrangement. Neither reproduced in #127.
- Your Loop light/dark both passed in #127.
- The only #127 failure is `SELECTED KIT`, reported during the final repeated Readiness audit. This node moved without source/test changes, confirming repeated-audit/render-state nondeterminism.
- Apple documents `performAccessibilityAudit` as a screen audit; next candidate keeps one strict audit per screen/appearance, uses scroll/visibility assertions for later sections, and only uses a dedicated fresh-launch audit if a later section gets a concrete issue.
- Revert the unproven Readiness `.primary` experiment and remove now-unused isolation helpers/identifier.
- Compact iPhone 13 mini remains pending; manual screenshot, VoiceOver and physical-iPhone gates remain open.
## Product decisions

- Music-making game / micro-instrument, not visual art.
- Live Jam mode selected.
- User's body signals influence music; facial-expression classifications may trigger learned LIFT/SPARK commands; touch controls provide deliberate arrangement.
- First palette: Afro Groove.
- First tracks: percussion, bass, keys/melody.
- Local constrained music engine; no external music-generation API.
- No Loop Lab-owned backend for V1.
- Admin dashboard deferred.
- Native Swift + SwiftUI + AVAudioEngine.

## Documentation completed

- Full M00–M11 roadmap and individual milestone briefs.
- Loop Lab project skill and product definition.
- Live Jam interaction contract and music engine specification.
- Mandatory TWXstars-derived UI/UX rules and per-screen quality gate.
- UI design standard, screen architecture and M02 page-by-page shell plan.
- SmartSpectra iOS integration notes and contest compliance.
- Bitrise iOS build/test pipeline and native iOS architecture decision.

## Code and verification

### M01 core

The platform-independent Swift package at LoopLabCore/ contains signal freshness/confidence handling, pulse-to-groove mapping, breathing modulation, LIFT/SPARK command gating and deterministic Afro Groove composition.

- GitHub Actions: 14/14 tests passed on Ubuntu 24.04.
- Bitrise macOS: 14/14 core tests passed in M02 build #1.

### M02 native app

The initial native iOS app target is scaffolded in LoopLabApp/ and imports LoopLabCore as a local Swift package.

- XcodeGen project generation: verified on Bitrise.
- Native SwiftUI app compilation: passed on Xcode 27.2 / iOS Simulator.
- Navigation/session foundation: AppCoordinator, typed routes and JamSessionStore.
- Home / My Loops: empty, populated, loading, error and retry states through LoopLibraryRepository.
- Saved-loop route now receives the selected LoopID and does not start camera capture.
- UI test fixtures are compiled only in DEBUG and are selected through explicit test launch environment values.
- Build #1 passed: 14 core + 8 app unit + 2 UI tests (24 total).
- Build #26: the complete Bitrise workflow succeeded. 14/14 core tests, 12/12 native app unit tests and 4/4 Home UI tests passed (30/30). Populated saved-loop opening, retry recovery, Settings and Control Guide navigation are green. Four named screenshots were published as standalone private PNG artifacts; .xcresult and test log were uploaded. Build cost: 0 Bitrise credits.

The first build is real macOS/Xcode evidence, not a Linux syntax-only check. It does not yet prove SmartSpectra, AVAudioEngine, physical-device behaviour or final visual quality.

## Not completed

- M02 manual review: user approval of the latest verified grayscale screenshots for Home, Sound Kit, Readiness, Live Jam and Your Loop.
- M02 actual VoiceOver spoken-navigation and focus-order review on an iPhone.
- M02 physical-iPhone smoke review and observations.
- Any remaining M02 page gate not yet implemented/accepted, including Your Loop / Arrange.
- M03 physical-device SmartSpectra proof and production camera/consent lifecycle.
- M04 audio renderer, AVAudioEngine lifecycle and original/licensed sound assets.
- Real signal-to-audio mapping and expression reliability.
- Final screen-by-screen visual design (blocked on the user's admired interface reference and approval).
- Local audio export, persistent library, remix and sharing.
- Code-verified privacy disclosure.
- Demo video and DEV submission.

## Current milestone

**Milestone 02 — Native iOS foundation and app architecture. Active.** Build #101 passed LoopLabCore 14/14, native app unit tests 27/27 on both simulators and the standard iPhone 13 UI suite 22/22. Compact iPhone 13 mini passed 20/22; the only failures are Readiness AX3 light/dark after scrolling to Positioning. The entry heading visibility assertion passes, so the previous scroll-offset hypothesis is not the remaining cause. Next: apply local semantic system-background surfaces to the introduction heading and section labels, retain the strict Apple audit and rerun both simulator suites. Your Loop and Live Jam audits pass on both simulator sizes and appearances. Screenshot approval, actual VoiceOver and physical-iPhone review remain open. Do not start M03.

See MILESTONE-02.md and SCREEN-03-CAMERA-READINESS.md.

## Immediate next work

1. Apply the targeted Readiness heading/section-label semantic background correction, capture the positioning viewport and run the complete Bitrise workflow as Build #102. Do not suppress or filter any visible contrast finding.
2. If Build #102 passes both simulator suites, review its grayscale screenshots for Home, Sound Kit, Readiness, Live Jam and Your Loop; obtain approval before final visual styling.
3. Record actual VoiceOver spoken-navigation, labels, grouping and focus order on an iPhone.
4. Complete the physical-iPhone M02 smoke review and record the device/build and observations. Simulator results do not prove physical-device behaviour.
5. Only after all M02 automated and manual acceptance gates are genuinely closed, begin M03: verify the current official SmartSpectra iOS API, then implement explicit camera consent and one capture-session owner.
6. Keep AVAudioEngine playback and sound rendering in M04; do not introduce fake playback into the M02 shell.

## Backend decision

No first-party backend is needed for local-only V1. Presage's own authentication/service traffic remains external. Reassess only if accounts, cloud sync, server-side processing or remote sharing become real requirements.

## UI quality

Do not use generic AI-generated UI. Follow UI-DESIGN-STANDARD.md; use Apple HIG, real iPhone review and user-approved references. SwiftUI is the implementation tool, not the design decision-maker. Final colour, typography, textures and motion remain blocked on an admired interface reference and user approval.

## One-page-at-a-time rule

The current page must build, work, pass focused tests and accessibility/layout review, and have evidence recorded before the next page. No final visual style is selected until the user supplies and approves the admired interface.


### Build #27 / #28 accessibility follow-up

- Build #27 failed one real UI assertion: the empty-library `Try again` button measured 34.3 pt high instead of the required 44 pt. The failure confirms the new hit-target test is useful; the assertion is not being relaxed.
- Both Retry variants now share a helper with `frame(minHeight: 44)` and `contentShape(Rectangle())`.
- Build #28 repeated the same commit and was aborted before Xcode tests to avoid duplicating the known failure; 0 credits used.
- Build #29 is the next verification run.


### Build #29 — accessibility gate update

- 14 core + 12 app unit + 5 Home UI tests passed (31/31); complete Bitrise workflow success; 0 credits.
- AX3 Dynamic Type and all tested 44 × 44 pt hit targets pass, including the corrected Retry button.
- Five standalone private screenshot artifacts are published. The Test Reports API remains unavailable on this workspace plan, and the assistant cannot fetch private PNG bytes directly; the user can open the team-only links in SCREEN-01-HOME.md.
- Remaining: user screenshot review, compact-width simulator review, actual VoiceOver focus review and physical-iPhone review. Sound Kit remains gated.


### VoiceOver semantics follow-up

- Added explicit accessibility hints to Settings, New Jam, Retry and Control Guide.
- Decorative arrow/chevron symbols are hidden from VoiceOver.
- UI tests now assert exact New Jam and Control Guide labels and verify returning Home from Settings and Control Guide.
- Actual VoiceOver focus order remains a device-review item; labels/hints passing in XCTest do not substitute for spoken-navigation review.


### Build #33 — latest verification

- 14 core + 12 native app unit + 5 Home UI tests passed (31/31).
- Explicit accessibility labels/hints and return navigation from Settings/Control Guide passed.
- AX3 layout, Retry recovery, saved-loop opening and all tested 44 pt hit targets passed.
- Full Bitrise workflow and screenshot artifact publishing succeeded; 0 credits.
- Builds #31/#32 were aborted before completion while tests were still progressing; Build #33 reran the full suite successfully.
- Private screenshot links are in SCREEN-01-HOME.md. Visual review, compact-width, actual VoiceOver and physical-iPhone checks remain open.


### Compact-width CI extension

The Bitrise workflow runs the same iOS test suite on standard iPhone 13 and compact iPhone 13 mini (375 pt logical width). Build #37 passed both simulator runs. Physical-iPhone and actual VoiceOver review remain manual.


### Build #35 — compact-width investigation

- LoopLabCore: 14/14 passed.
- Standard iPhone 13: 12/12 app unit tests and 5/5 Home UI tests passed (31/31 including core).
- iPhone 13 mini: 12/12 app unit tests and first 3/5 Home UI tests passed. The compact run stopped emitting logs before the populated saved-loop test result; no assertion failure was captured.
- Build #35 was aborted to avoid wasting time/credits; cost 0 credits.
- Removed eager app.debugDescription interpolation from all Home UI-test failure messages. Build #37 later passed the complete compact suite, including populated saved-loop navigation; the earlier abort was premature.
- Home remains open for compact-width, screenshot, actual VoiceOver and physical-iPhone review.


### Build #37 — both simulator suites green

- LoopLabCore: 14/14.
- iPhone 13: app unit 12/12 + Home UI 5/5.
- iPhone 13 mini (375 pt): app unit 12/12 + Home UI 5/5.
- 48 successful test executions; no failures.
- Screenshot export, test reports and artifact deployment all succeeded; 0 credits.
- Compact-width automated acceptance is complete. Remaining: user screenshot approval, actual VoiceOver and physical-iPhone review.
- The Build #35 compact run was stopped before the normal suite duration elapsed; it was not a confirmed product failure.


### Apple accessibility-audit hardening — Build #39 pending

- Added two XCUITest cases using Apple's built-in performAccessibilityAudit(): empty Home and populated Home (initial viewport plus scrolled content).
- The audit runs on both standard iPhone 13 and compact iPhone 13 mini through the existing CI matrix.
- It checks Apple's automated accessibility heuristics; it does not replace actual VoiceOver spoken-navigation or physical-iPhone review.
- Build #39 must pass before this audit layer is marked green.


### Build #39 — accessibility contrast audit failed

- 14 core + 12 app unit tests passed.
- Standard Home navigation/AX3/retry/saved-loop tests passed.
- Apple audit reported 2 contrast-nearly-passed issues on empty Home and 6 across populated Home initial/scrolled views. No element details were captured by the default handler.
- Compact step was skipped after standard audit failure; Build #39 cost 0 credits.
- Build #40 will collect full issue details, including element label, identifier and frame. Do not suppress the contrast findings; correct the underlying visual contrast while preserving hierarchy.


### Build #39 — accessibility audit findings

- LoopLabCore: 14/14 passed; app unit tests: 12/12 passed.
- Existing Home navigation, Dynamic Type and retry UI tests passed on the standard iPhone 13.
- New Apple accessibility audits reported eight contrast findings (two empty-state, six populated/scrolled). No audit issue is being ignored.
- Compact step skipped after standard Xcode Test failed. Build #39 ended with error; 0 credits.
- Next: capture detailed issue descriptions and exact affected element labels/identifiers, then fix source styling and rerun both simulator sizes.


### Build #40 — audit issue details not yet visible

- Core 14/14 and app unit 12/12 passed.
- All five non-audit Home UI tests passed.
- Empty audit failed once and populated audit failed on both initial and scrolled passes (three contrast failures; audit type raw value 1).
- xcbeautify truncated the multiline assertion payload, so affected elements are still unknown. Compact run skipped; 0 credits.
- Build #41 prints each issue's full details and element metadata on one line before asserting. No contrast token will be changed by guesswork.


### Home contrast remediation — Build #44 passed

- Build #40's exported Apple audit descriptions pinpointed the low-contrast labels: Home introduction subtitle, empty-library message, saved-loop kit/duration and saved-loop date. All used the default .secondary style.
- Replaced all seven Home .secondary text styles, including loading and error copy, with a shared dynamic UIColor.label colour at 72% opacity to preserve hierarchy while improving contrast in light and dark modes.
- No accessibility audit issue is suppressed. The unused duplicate diagnostic helper was removed; the detailed issue logger remains.
- Build #44 passed the full Home audit suite on iPhone 13 and iPhone 13 mini. Screenshot approval, real VoiceOver and physical-device review remain open.


### Build #44 — automated Home gate passed (2026-12-10)

- Bitrise full workflow: SUCCESS; 0 credits. [Build report](https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/76068382-4a7e-46ba-81b2-28a867a4416e).
- LoopLabCore: 14/14 passed.
- App unit tests: 12/12 passed on standard iPhone 13 and 12/12 on compact iPhone 13 mini.
- Home UI tests: 7/7 passed on iPhone 13 and 7/7 on iPhone 13 mini.
- Apple accessibility audits passed for empty Home and populated Home (initial and scrolled) on both simulators. Dynamic Type, New Jam, retry/recovery, saved-loop selection and Settings/Control Guide navigation all passed.
- XCUITest screenshot export, test reports and artifact deployment succeeded.
- The automated Home gate is green. M02 remains active until the user approves the screenshots and manual VoiceOver/physical-iPhone review is completed. Do not start Sound Kit or mark M02 complete before that review.


### Build #53 — Sound Kit automated gate passed

- Full Bitrise workflow succeeded on standard iPhone 13 and compact iPhone 13 mini.
- LoopLabCore: 14/14.
- Standard simulator: 16/16 app unit tests + 10/10 UI tests.
- Compact simulator: 16/16 app unit tests + 10/10 UI tests.
- AX3 selection, fixed-footer interaction, minimum hit targets, accessibility audits, Continue/Back navigation and selected-kit state preservation are green.
- Sound Kit screenshots were exported and deployed for selected, restored and AX3 states on both simulator sizes.
- Manual screenshot approval, actual VoiceOver spoken-navigation and physical-iPhone review remain open.
- The user explicitly continued the page-by-page implementation, so Screen 03 begins while those manual review items stay recorded rather than being falsely marked complete.

### Screen 03 — current implementation boundary

- Production M02 state must show camera access **not started** and sensing **not connected**.
- M02 must not request iOS camera permission, start AVFoundation, initialize SmartSpectra, show a fake preview or claim real readiness.
- A DEBUG-only XCUITest fixture may inject a clearly labeled ready state solely to verify navigation into the Live Jam shell.
- Release builds remain locked to the integration-pending readiness state until M03 introduces the verified camera/SmartSpectra owner.


## Latest continuation — 2026-12-10

- Screen 02 Sound Kit automated gate: Builds #53 and #54 both succeeded on standard iPhone 13 and compact iPhone 13 mini. The compact AX3 selection regression was fixed in the app/test flow and verified with real selected-state propagation.
- Screen 03 Consent / Position & Readiness automated gate: Build #54 succeeded. Production remains truthfully blocked; no camera or SmartSpectra session is started in M02. The explicit DEBUG fixture is visibly labelled and only exercises route mechanics.
- Screen 04 Live Jam: implementing a truthful M02 shell that shows the selected kit and disconnected audio/camera states. No fake transport, playhead, sensor values or active capture/playback.
- Manual review debt remains open for Home, Sound Kit and Readiness: user screenshot approval, actual VoiceOver spoken-navigation and physical-iPhone review.


### Screen 04 accessibility correction — 2026-12-10

Build #55 compiled LiveJamView and passed all 21 app unit tests. The standard simulator UI suite exposed one Apple AX3 contrast failure in the primary integration-pending explanation. The explanatory sentence now uses full semantic primary text colour; no accessibility issue was suppressed. Full standard and compact rerun is pending.


### AX3 follow-up — 2026-12-10

Build #57 confirms the Live Jam explanatory text now passes its AX3 audit. The same standard-device run caught a separate Readiness section-heading contrast issue at “WHY THE CAMERA”. Section labels have been switched to semantic primary colour and explicit vertical sizing; a full standard + compact rerun is pending.


### Build #58 — Live Jam AX3 verification

- LoopLabCore: 14/14 passed.
- Native app unit: 21/21 passed.
- Standard iPhone 13 UI: 13/14 passed. Home, Sound Kit, Readiness, saved-loop, Settings and Control Guide tests passed. Live Jam's AX3 audit still flags the main integration-pending explanatory paragraph, despite the SwiftUI .primary style.
- Compact iPhone 13 mini step was skipped after the standard suite failed.
- Readiness section-heading correction passed the standard AX3 audit.
- Screenshot export and failure diagnostics deployed successfully.
- Next correction: use explicit dynamic Color(uiColor: .label) on the Live Jam explanatory paragraph; keep the accessibility audit enabled and rerun both simulators.

Build report: https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/477fdc9e-f5de-4015-9a11-5cb5fb0ccfc7.


### Build #59 — Readiness semantic colour follow-up

- 14/14 LoopLabCore and 21/21 native app unit tests passed.
- Live Jam AX3 audit passed on standard iPhone 13 after its main explanatory paragraph switched to explicit dynamic Color(uiColor: .label).
- Home and populated-library checks passed.
- Readiness AX3 audit again flagged the “WHY THE CAMERA” heading; prior SwiftUI .primary treatment was not stable across runs.
- Remaining UI cases were aborted after the known failure to conserve CI time; compact suite did not run.
- Readiness section labels now use explicit dynamic Color(uiColor: .label), matching the Live Jam treatment.
- Next: full standard and compact simulator verification.

Build report: https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/9ba545cd-dc90-46b3-a131-761fd153c0f6.


### Build #60 — Live Jam layout follow-up

- 14/14 LoopLabCore and 21/21 native app unit tests passed.
- The first four standard Home UI tests passed.
- Live Jam AX3 contrast audit again flagged the long integration-pending paragraph despite explicit dynamic UIColor.label; remaining cases were aborted to conserve CI time and compact did not run.
- Reworked the introduction into two shorter independent text nodes with explicit semantic label colour and test identifiers.
- Next: rerun full standard and compact simulator suites, including Readiness AX3.

### Build #61 — complete automated M02 cross-screen verification (2026-12-10)

- [x] Bitrise full workflow: **SUCCESS**, 0 credits. [Build report](https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/ae7ff28f-3e33-424a-b1f1-cb03254fb57a).
- [x] LoopLabCore: 14/14 tests passed.
- [x] Standard iPhone 13: 21/21 native app unit tests and 14/14 UI tests passed.
- [x] Compact iPhone 13 mini (375 pt): 21/21 native app unit tests and 14/14 UI tests passed.
- [x] Total: **84 successful test executions** (14 core + 42 app unit + 28 UI), with no failed tests.
- [x] Home empty/populated/error/recovery and saved-loop navigation; Settings and Control Guide navigation passed.
- [x] Sound Kit selection, selected-state propagation, Continue/Back continuity, Dynamic Type and minimum touch-target checks passed.
- [x] Readiness production-pending state, DEBUG-only route fixture and AX3 accessibility audit passed; no camera permission or capture session was started.
- [x] Live Jam same-session kit continuity, truthful disconnected audio/camera state, no fake transport controls and AX3 accessibility audit passed.
- [x] Apple accessibility audits passed for the implemented Home, Sound Kit, Readiness and Live Jam states on both simulator sizes.
- [x] Screenshot export, screenshot manifest, Xcode result bundle, test log and artifact deployment succeeded.
- [ ] User review/approval of the grayscale screenshots remains open.
- [ ] Actual VoiceOver spoken-navigation/focus-order review on an iPhone remains open.
- [ ] Physical-iPhone M02 smoke review remains open; simulator results do not substitute for device evidence.

Build #61 verifies the current M02 code. It does not prove real SmartSpectra sensing, camera permission/lifecycle, AVAudioEngine playback or physical-device behaviour. Keep production readiness and audio states disconnected until M03/M04 implement their real owners.


### Screen 04 — Live Jam accessibility re-verification (2026-12-10)

- Build #61 remains the last complete standard/compact cross-screen pass (84 successful test executions).
- Build #80's standard iPhone UI run exposed one remaining AX3 contrast finding on the Live Jam title after the redundant “Your kit is selected” text node was removed. The run was stopped so a targeted semantic-background correction could be tested.
- Commit `1fa4285` adds an explicit semantic system-background surface behind the Live Jam scroll-content container. Build #81 was aborted before a complete result because `testReadinessReadyFixtureCanContinueThroughTestOnlyNavigation` still expected the removed `liveJam.kitSelected` element.
- Commit `614ea3e` corrected the test contract: the selected kit appears once in its dedicated section, while the redundant sentence remains absent. Build #82 confirmed the navigation test passes; Build #83 confirmed the Live Jam AX3 title audit now passes after commit `060c9b4`.
- No post-#61 full pass is claimed. Keep Apple's accessibility audit strict; rerun the complete standard iPhone 13 and compact iPhone 13 mini suites before closing the automated gate.
- User screenshot approval, actual VoiceOver spoken-navigation and physical-iPhone smoke review remain open. PR #1 remains open and draft; do not merge or start M03.

### TWXstars reference preflight — Live Jam follow-up

- Inspected the private `rahmon-tech/twxstars` sources: `influencer_home_screen.dart`, `for_you_screen.dart`, `search_screen.dart`, `video_controller_cache.dart`, `custom_bottom_nav_bar.dart`, `for_you_navigation_test.dart` and `ui_fixture.dart`.
- Reviewed the TWXstars phase 1–4, phase 6 and phase 8 UX/continuity documents. Applied the engineering lessons only: preserve navigation state, invalidate stale async work, keep resource ownership explicit, dispose resources deterministically and test real UI behavior with controlled fixtures and blocked network calls.
- Apple HIG Accessibility and SwiftUI background/ScrollView documentation were reviewed. The audit, semantic colours and Dynamic Type checks remain enabled; manual VoiceOver and physical-iPhone validation are separate gates.


### Build #82 — Live Jam title contrast remains open (2026-12-10)

- LoopLabCore tests: 14/14 passed.
- Native app unit tests: 27/27 passed.
- Standard iPhone 13 UI suite: 13/14 passed. The corrected `testReadinessReadyFixtureCanContinueThroughTestOnlyNavigation` passed; the remaining failure is `testLiveJamPassesAccessibilityAuditAtAX3`, reporting contrast failure for `liveJam.title` (“Live Jam is not active yet”).
- Compact iPhone 13 mini suite was skipped after the standard-device failure.
- Screenshot export, diagnostics and XCUITest result-bundle deployment succeeded. Bitrise credit cost: 0.
- The explicit system-background surface added in commit `1fa4285` did not clear the title contrast finding. The other Live Jam text nodes already use `AccessibleSemanticColors.label(for:)`; the next targeted change applies that explicit semantic foreground to the title itself.
- Keep the audit strict. Do not close Screen 04 until both simulator suites pass. PR #1 remains open and draft.


### Build #83 — Live Jam audit passes; Readiness remains the blocker (2026-12-10)

- LoopLabCore tests: 14/14 passed.
- Native app unit tests: 27/27 passed.
- Standard iPhone 13 UI suite: 13/14 passed. `testLiveJamPassesAccessibilityAuditAtAX3` passed; `testReadinessPassesAccessibilityAuditAtAX3` failed on the “WHY THE CAMERA” heading (frame 24.0, 740.7, 209.3, 102.3).
- The corrected Live Jam selected-kit/navigation assertion passed. All other reported standard UI checks passed.
- Compact iPhone 13 mini suite was skipped after the standard failure.
- Screenshot export, diagnostics and XCUITest result-bundle deployment succeeded. Bitrise credit cost: 0.
- Source comparison: `ReadinessPlaceholderView` has explicit semantic backgrounds on its root and ScrollView but not on the inner scroll-content VStack; Live Jam now has an explicit surface on the inner content as well, and its AX3 audit passes. The next targeted fix adds that surface to Readiness without changing layout or weakening the audit.
- Keep M02 open until both simulator suites pass. User screenshot approval, actual VoiceOver and physical-iPhone review remain separate gates. PR #1 remains draft.


### Build #84 — SwiftPM worker stall (2026-12-10)

- The build remained in the LoopLabCore SwiftPM “Planning deferred tasks” phase without new log output and never reached Xcode tests.
- Bitrise aborted the stalled worker via API; no application test result was produced. The exact same commit was retried as Build #85.

### Build #85 — Readiness passes; Live Jam title remains blocker (2026-12-10)

- LoopLabCore: 14/14 passed.
- Native app unit tests: 27/27 passed.
- Standard iPhone 13 UI suite: 13/14 passed. Readiness AX3 passed after the inner content background correction. Live Jam AX3 failed again on `liveJam.title`, despite the explicit semantic label foreground and parent system-background surfaces.
- The Live Jam audit passed once in Build #83 but failed again in Build #85; treat it as unstable and not accepted.
- Compact iPhone 13 mini suite was skipped after the standard failure.
- Screenshot export, diagnostics and XCUITest result-bundle deployment succeeded. Bitrise credit cost: 0.
- Next: add a direct system-background fill to the Live Jam title Text node, then rerun both simulator sizes. Keep M02 open; PR #1 remains draft.


### Build #86 — Readiness passes; Live Jam title still fails (2026-12-10)

- LoopLabCore: 14/14 passed.
- Native app unit tests: 27/27 passed.
- Standard iPhone 13 UI suite: 13/14. Readiness AX3 passed; Live Jam title AX3 failed despite the direct title-background candidate.
- The Xcode test worker stopped emitting output after the standard UI results and was aborted to release it. Compact iPhone 13 mini did not run. Bitrise credit cost: 0.
- The direct Text background did not resolve the contrast finding. Readiness's content is wrapped in a full-height root `VStack` with semantic background; Live Jam returns the ScrollView directly. The next candidate aligns that root container structure without weakening the audit.
- PR #1 remains open and draft; M02 remains active.


### Build #87 — Live Jam title contrast persists (2026-12-10)

- LoopLabCore 14/14; native app unit tests 27/27.
- Standard iPhone 13 UI: 13/14. Readiness AX3 passed; Live Jam title AX3 failed again after the full-height root surface alignment.
- All 14 standard UI test methods emitted results, but the Xcode worker did not finalize; it was aborted to release the runner. Compact did not run. Bitrise cost: 0 credits; no final artifact deployment.
- Next isolated experiment: use SwiftUI `.primary` for the large Live Jam title instead of the `UIColor.label` bridge, without changing the background or audit threshold.
- PR #1 remains open and draft; M02 remains active.


### Build #101 — exact-head Readiness accessibility recheck (2026-12-11)

- Build #101 reran commit 3c96d331 without source changes to determine whether Build #100's compact failure was reproducible.
- LoopLabCore 14/14; native app unit tests 27/27 on standard and compact simulator runs.
- Standard iPhone 13 UI suite 22/22 passed.
- Compact iPhone 13 mini UI suite 20/22 passed; the two failures are Readiness AX3 light/dark at the positioning viewport.
- The initial Readiness heading is fully visible on entry. The failure occurs later, when that large heading is partly clipped during scroll; Apple reports frame (24, -141, 217.33, 281.67).
- Your Loop and Live Jam AX3 audits pass in both appearances on both simulator sizes. All other compact UI tests pass.
- Build #101 workflow status is ERROR because the two compact Readiness contrast findings remain. No audit threshold or failure filter was changed.
- Next Build #102 applies the local semantic system-background surface to the introduction heading and section labels, captures the positioning viewport, and reruns the full workflow.

## M02 manual acceptance preparation (2026-12-11)

- Automated baseline remains Build #130, source/test commit `3b4d429b`, 112/112 green.
- Review found that the screenshot export step preserves only the last `BITRISE_XCRESULT_PATH`, so the deploy root does not provide a trustworthy dual-device screenshot set from the same green revision.
- This is a CI artifact-preservation gap, not a product/test failure.
- Next: CI-only patch to preserve/export both standard iPhone 13 and compact iPhone 13 mini result-bundle attachments with device-prefixed names.
- Manual review procedure is documented in `M02-MANUAL-ACCEPTANCE.md`.
- M03 remains blocked.

## M03.0 device-package checkpoint — Build #142 GREEN (2026-12-11)

- Branch: `codex/m03-device-bootstrap-smartspectra-20261211`.
- Exact commit: `d6c725876d8d0e915fbaebf4f827dddbfd5070c6`.
- ARM64 device build and unsigned IPA package are verified.
- Bundle ID `com.looplab.ios`; minimum iOS 17.0; architecture arm64.
- IPA SHA-256 `b883374771c2c8604d60cbe377d1eba6937001eaa6c7312b9924ff093570d60c`.
- Private artifact `LoopLab-M03-DeviceBootstrap-unsigned-IPA.zip` contains the IPA + manifest.
- Build #142 SUCCESS, 0 credits.
- Next gate: re-sign/sideload inner IPA on a physical iPhone and verify cold launch/navigation/background-resume. SmartSpectra remains intentionally unintegrated until this device-bootstrap gate passes.

## Build #142 public delivery checkpoint

- Verified IPA uploaded to LivePersona VPS: `/srv/livepersona-downloads/LoopLab-iOS-Build142-unsigned.ipa`.
- Public link: `https://livepersona.app/downloads/LoopLab-iOS-Build142-unsigned.ipa`.
- End-to-end public SHA-256 matches CI: `b883374771c2c8604d60cbe377d1eba6937001eaa6c7312b9924ff093570d60c`.
- Future verified Loop Lab device builds should be delivered through this VPS downloads path automatically.

## M03.1 linked-SDK slice started (2026-12-11)

- Pin target: SmartSpectra Swift 3.5.0 stable, not 3.6.0-rc.1.
- Package URL: official `Presage-Security/SmartSpectra-Swift`; current docs/samples are in the unified SmartSpectra repo.
- SDK is linked/configured but camera capture is not wired to production UI and no credential is embedded.
- Telemetry off; SDK preview conversion off.
- Requested metrics: breathing bundle + pulse rate + expressions only.
- SDK payloads are adapted into Loop Lab-owned timestamped models.
- Next: full standard/compact simulator regression + SwiftPM lock capture, then ARM64 device build and VPS delivery.

## M03.1 cross-device checkpoint — Build #146 GREEN (2026-12-11)

- Exact app/test commit: `6ed7772ddce598b2ae999a9a1ea0be0966bb5bb6`.
- SmartSpectra 3.5.0 successfully resolves, links and compiles.
- Core 14/14; standard app unit 30/30 + UI 22/22; compact app unit 30/30 + UI 22/22.
- **118/118 total, 0 failures.**
- Build #145 already proved the same app/test commit builds as an unsigned ARM64 device IPA.
- Build #146 proves the same commit preserves the complete standard/compact simulator regression.
- Camera capture remains intentionally dormant; no credential is embedded and no physical sensing claim is made.
- Xcode-generated `LoopLabApp/Package.resolved` is being committed, followed by one device build from the locked state and VPS publication.

## Current sideload baseline — Build #147 GREEN + public (2026-12-11)

- Exact locked head: `3b51778a2de9f5881913d2007940f952d8c8529b`.
- Build #146 verified the underlying app/test source at **118/118** across core + standard/compact simulators.
- Build #147 verified the committed SmartSpectra 3.5.0 lock in an unsigned ARM64 iPhone package.
- Public IPA: `https://livepersona.app/downloads/LoopLab-iOS-Build147-unsigned.ipa`.
- IPA SHA-256: `77b9980c61557de5011437cae67a2dcf1ffd816736ff929bf2cf807c098d520d`.
- End-to-end VPS/public integrity check passed.
- Physical install/cold-launch/background-resume evidence is still not claimed until the product owner actually sideloads the artifact.
- SmartSpectra is linked but dormant: no API key in the IPA, no automatic camera permission prompt and no live-signal claim.


## Impeccable native UI standard adopted — 2026-12-11

- The user asked for fewer decorative hairline borders, more restrained typography and control sizing, and precise alignment of button labels, icons and supporting text.
- Added `skills/looplab/references/IMPECCABLE-NATIVE-IOS-REFERENCE.md`, adapting Impeccable's native iOS, typography, layout, critique, audit and polish guidance for Loop Lab.
- Updated the project skill, root agent instructions, UI craft standard, UI/UX quality gate, M06 plan, roadmap and visual-reference protocol.
- This does not install web-only Impeccable tooling or change the app's visual identity. No palette/typeface/material has been selected.
- M03 remains the active engineering milestone. The current grayscale shell remains structural; final screen redesign and product-owner visual approval remain in M06 after M03–M05 functional proof.
- The 44 × 44 pt minimum touch target, Dynamic Type, VoiceOver, Reduce Motion, contrast and real-device verification requirements remain mandatory.


## Latest cross-device regression — Build #163 GREEN (2026-12-11)

- Exact source/test commit: 2ebe78a42633658d9e133c16d25fb36a783be73f.
- LoopLabCore: 14/14.
- iPhone 13: app unit 37/37; UI 22/22.
- iPhone 13 mini: app unit 37/37; UI 22/22.
- Total: **132/132 test executions, 0 failures**.
- Build #163 exact-head retry passed after Build #162's two transient compact simulator launch/session failures. No app code change was required.
- Bitrise workflow m02_ios_test: SUCCESS; 0 credits.
- The app remains a linked/configured but dormant SmartSpectra integration. No physical live-signal proof is claimed.

## Package metadata correction verified — Build #179

- Build #161 successfully compiled and packaged an unsigned ARM64 IPA from the same commit, but independent Info.plist inspection found missing CFBundleShortVersionString and CFBundleVersion.
- That artifact was staged privately for inspection and was not publicly deployed.
- The repository defines marketing version 0.1.0. The Bitrise app's separately stored workflow configuration was synchronized with the repository YAML so the build-number override and Info.plist assertions actually run.
- Build #179 verified CFBundleShortVersionString=0.1.0 and CFBundleVersion=179; the manifest agrees.
- Public IPA: https://livepersona.app/downloads/LoopLab-iOS-Build179-unsigned.ipa.
- CI, VPS and public-download SHA-256 all match: 59117e9bbf8332350c0a0e05a774890509575433f8e1c997d1df688f0cb4c832.
- Next gate: run the corrected device-bootstrap workflow, verify its manifest and IPA, then publish only after the package checks pass.
- The user has confirmed Build #179 opens on a physical iPhone. Basic navigation and background/resume remain outstanding.


## Live Jam experience direction — 2026-12-11

- Added LIVE-JAM-EXPERIENCE.md as the proposed product interaction contract for the central gameplay screen.
- The experience is a musical performance stage, not a clinical telemetry dashboard or camera-scanning novelty.
- The first kit remains Afro Groove with drums/percussion, bass and keys/melody. The three instrument roles receive real audition actions when M04 audio playback exists; guitar is not part of this first kit.
- The screen will explain the actual musical consequence of a valid signal only after the composition/audio layer applies or schedules it.
- A large face preview is not the main screen. A small optional mirror may be tested through SmartSpectra's SDK-owned imageOutput; current M03 keeps preview output disabled.
- The proposed interaction contract is documented now; final visual approval and screen implementation remain deferred to M06 after M03–M05 functional proof.
- The contest rules were rechecked against the official Round Two and general rules pages. Best Game or Interactive Experience remains the strongest category fit only if real live signals visibly and audibly change the experience.


## Latest user feedback — physical app opened; grayscale rejected (2026-12-11)

- The user confirms the Build #179 app opens successfully on a physical iPhone.
- Do not overstate this as full physical-device acceptance: Home navigation, background/resume, repeated lifecycle and live SmartSpectra capture are not yet verified.
- The user explicitly rejected the grayscale appearance and requested a Facebook-inspired blue-and-white visual direction.
- The working visual tokens are in skills/looplab/references/FACEBOOK-INSPIRED-VISUAL-DIRECTION.md.
- The complete screen plan is in skills/looplab/references/M06-SCREEN-BY-SCREEN-PLAN.md.
- M06 planning is now active. The Home screen is the first bounded visual prototype; all existing Home state, navigation, library and accessibility behaviour must remain intact.
- The grayscale M02 shell remains a historical engineering baseline only. It is not the target visual identity.


## Home visual prototype — Build #216 follow-up

- Build #216 confirmed the first supporting-copy contrast correction worked: that sentence no longer appeared in Apple's audit output.
- Remaining findings were the empty-library message and populated-loop kit/duration metadata, in light and dark appearances.
- Home's remaining secondary-label foreground uses have been changed to semantic primary text; hierarchy remains in native text styles and spacing.
- No audit threshold, assertion, test, navigation, state owner or UI action was weakened or removed.
- The full standard iPhone 13 + compact iPhone 13 mini workflow must pass before Home's automated visual/accessibility gate can close.
- Physical-device screenshot approval, VoiceOver spoken order and background/resume review remain manual gates.


## M04.2 audio completion and Release configuration — 2026-12-12

- Build #254 passed M04.1: all nine Bitrise workflow steps succeeded; the compact Xcode log reported 44/44 app tests (including 7/7 audio renderer tests) and 22/22 UI tests. Standard and compact Xcode steps both reported success.
- Build #259 failed during the ARM64 compile because Sound Kit referenced theme token names that did not exist in the shared theme definition.
- Build #260 succeeded and produced an unsigned ARM64 IPA with bundle ID com.looplab.ios, iOS 17 minimum, version 0.1.0 and build 260. Its xcodebuild command used Debug-iphoneos; it is not a production Release artifact and must not be distributed.
- The m03_device_bootstrap workflow was corrected in commit b80ab44 to use Xcode Release configuration and Release-iphoneos packaging. Its manifest now needs to record build_configuration=Release; Build #264 was held before worker start and was aborted when M04.2 source hardening superseded it.
- M04.2 no longer uses a fixed 2.5-second timer. The preview ends from AVAudioPlayerNode's data-played-back callback, marshalled to the main actor. ScenePhase backgrounding and route exit stop playback; interruption state is explicit and never auto-resumes.
- The previous M02 test run on commit 3ed9521 was stopped because the audio-completion change supersedes it. Run one full regression and one Release device-bootstrap build after this commit.
- Do not upload Build #260. Only a verified Release build from the corrected workflow can be promoted to the public downloads area.


## Release manifest synchronization — 2026-12-12

- Build #265 was confirmed to have used the old stored Debug workflow, so its IPA remains non-distributable.
- The Bitrise-stored workflow now explicitly builds Release, packages Release-iphoneos/LoopLab.app, labels the artifact unsigned-release-device-bootstrap and writes configuration=Release in the manifest.
- The repository bitrise.yml is aligned with the stored config. Its manifest heredoc indentation was corrected and the YAML validator now returns zero errors and zero warnings.
- The next automatic M03 build is the first candidate after the stored/repository config synchronization. Verify its build-specific YAML and manifest before uploading.


## M04.4 — touch-only base-groove vertical slice started (2026-12-12)

- Production Readiness keeps the sensing Continue action blocked while SmartSpectra is not genuinely ready.
- A separate **Play without camera** path can enter Live Jam without fabricating camera/sensing readiness.
- Live Jam now has an app-owned LiveJamAudioController that prepares and starts the real deterministic eight-bar Afro Groove, projects bar/beat from the M04.3 audio clock, supports Pause/Resume, stops on route exit, pauses on background and never auto-resumes after an audio interruption.
- The UI labels camera state as **Off — touch only** in that mode. It does not show pulse, breathing, expressions or any fake sensing state.
- Unit and UI coverage were added for start, stale preparation rejection, transport projection, pause/resume, interruption, failure and the touch-only production route.
- Full simulator regression is Build #277 and remains pending at this documentation commit.


## M04.4 pre-gate lifecycle correction (2026-12-12)

- Build #277 was aborted intentionally after source review found two acceptance-blocking lifecycle/ownership issues.
- Background during `preparing` can no longer fall through to a later audio start; the generation is invalidated and the UI requires explicit restart.
- Sound Kit and Live Jam now share one lazy `LoopAudioEngineOwner` from AppCoordinator. There is no second retained native engine per surface.
- The shared owner does not allocate AVAudioEngine on Home/app launch; allocation occurs on first explicit audio request.
- Build #278 tests hardened source commit `3b31a03d5049e9f04cdc18b558aedbcdc4d67efd`.


## M04.4 final source gate (2026-12-12)

- Builds #277–#279 were intentionally superseded during pre-acceptance source review; they must not be counted as M04.4 acceptance runs.
- Final source commit for the next gate: `ae16341a8794a579993d944390e9380a15c02d33`.
- Additional hardening: shared-owner retention after child shutdown, background preparation invalidation, paused/interrupted reconciliation, truthful non-resumable errors, audio-session reactivation on Resume, and output-route removal while paused.
- Build #280 is the current full standard + compact regression.


## M06 Live Jam real-stage slice — 2026-12-12

- Started immediately after Build #290 closed the M04.4 automated gate and Build #288 was published.
- Adds sixteenth-note projection to LoopTransport using rendered frame boundaries.
- LiveJamAudioController retains the real prepared Composition and exposes current-bar authored steps per track.
- LiveJamView renders Drums / percussion, Bass and Keys / melody as three clean 16-step lanes; event cells come from MusicalEvent data and the playhead comes from AVAudioPlayerNode sample time.
- No fake sensor state, waveform, random animation, decorative face scan or invented musical activity is permitted.
- Unit and UI coverage are added; full standard + compact regression is the acceptance gate for this slice.


## Build #291 — Live Jam stage AX3 layout correction (2026-12-12)

- New sixteenth-note transport/pattern source compiled and reached the UI suite.
- Standard iPhone 13 failed only the Live Jam AX3 light/dark audits because the redundant SELECTED KIT label was partially clipped in the accessibility-size viewport.
- Screenshot inspection confirmed an overly tall historical hierarchy rather than a transport/audio defect.
- Corrected production UI: shorter playing/readiness copy, title3 at ordinary sizes, headline at accessibility sizes, 24 pt section rhythm, and a compact Afro Groove + real bar summary with no redundant micro-heading.
- No audit type, contrast threshold, audio behavior, camera truth boundary or step/playhead source was weakened.
- Replacement full regression: Build #292.


## M04.5 accepted / M04.6 Solo started — 2026-12-12

- Build #294: SUCCESS on exact M04.5 head.
- LoopLabCore 14/14; iPhone 13 app 84/84 + UI 24/24; iPhone 13 mini app 84/84 + UI 24/24; **230/230 total**.
- M04.5 real per-track Mute/Unmute is accepted for automated CI.
- Physical iPhone audio listening and M03 real SmartSpectra sensing remain separate open gates.
- Build #297: SUCCESS on exact Solo commit b3985610f794d0e69cebbefa36a05d06a4b8c860.
- LoopLabCore 14/14; iPhone 13 app 89/89 + UI 24/24; iPhone 13 mini app 89/89 + UI 24/24; **240/240 total**.
- M04.6 real single-track Solo/Unsolo is accepted for automated CI while preserving independent mute state and the sample-time transport.
- Lane focus is deferred until it has a real editing/detail purpose. Finish/result remains blocked until a truthful lifecycle/result owner is implemented.
