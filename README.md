# Loop Lab

- **SmartSpectra input inventory:** five requested channels, current audio-use gaps and the proposed personalised musical mapping are documented in [SMARTSPECTRA-INPUT-INVENTORY-AND-MUSIC-MAPPING.md](skills/looplab/references/SMARTSPECTRA-INPUT-INVENTORY-AND-MUSIC-MAPPING.md).

- **Live Jam visual reference:** the approved Facebook-style top/lower-scroll composition and its functional state contract are in [LIVE-JAM-FACEBOOK-REFERENCE-SPEC.md](skills/looplab/references/LIVE-JAM-FACEBOOK-REFERENCE-SPEC.md).

**Make music with your live rhythm, expressive play and simple touch controls.**

- **Historical Build 306 (Dec 15):** exact app-source 9105ecde4cf37d77f741aba3b7064bc2d8a92959 passed CircleCI b3fd4739-0bde-4faa-9162-eb440ddf3498 with **475/475, zero failures** — Core 21/21; iPhone 13 187 unit + 40 UI; iPhone 13 mini 187 unit + 40 UI. Both Xcode runs ended TEST SUCCEEDED. Build 306 is the current public key-free unsigned ARM64 candidate: https://livepersona.app/downloads/LoopLab-iOS-Build306-unsigned.ipa; SHA-256 6af9c2744d5f6359b538befbf360ec916107b2a809d047972dec8753d2664fce. It includes the AppIcon, corrected connected-camera → Live Jam entry, and the real native Control Guide. Physical SmartSpectra/audio/product-feel acceptance remains open.

Loop Lab is a native iPhone music-making game. It turns live SmartSpectra signals into meaningful musical changes, gives users optional facial-expression commands to learn and play, and lets them shape the result with simple touch controls.

The music is composed locally from authored musical patterns and original/licensed sound assets. It is not a random track generator or a medical app.

## Current status

**Owner feedback, Dec 26 — release acceptance reopened.** Build 311 is installed privately; repeated-sounding music, missing Bass phrase controls, and excessive/repetitive UI text and unsafe action placement are owner-reported defects. Automated success is not a substitute for physical audio/UI acceptance.
- Library refinement: [48f08e9](https://github.com/muhammedsaugt3306/PulsePrint/commit/48f08e966fd4f05a20f944f6dd6a8d54807cacfa), CircleCI [#524](https://app.circleci.com/workflow/9e661518-7645-4808-8b49-fd0040cad7b6) running. Prior #523 passed Core and 267/268 standard iPhone tests; explicit native Cancel alert correction is under validation; compact regression remains required.
- Audio/guide refinement: [2e60379](https://github.com/muhammedsaugt3306/PulsePrint/commit/2e60379fe8ccba06e66ead3a0968db85801f8c2f), CircleCI [#525](https://app.circleci.com/workflow/ad29f5e6-1656-4ec0-883c-6d8fca9c922d) running. Candidate adds genuine Hold/Groove/Run Bass variants, quality-gated bar-boundary abdomen control and direct touch, corrected canonical player buffers, shared-key variants, differentiated percussion, starting intensity, stale-expression and background handling, and a condensed Control Guide. Requires full CI plus physical listening.
- Still open: late-valid body fingerprint adoption, two genuinely different real-device sessions, saved-loop detail/replay/export/delete hierarchy, New Jam and camera-readiness polish, additional sound palettes (not exposed as fake options), and final demo. See the [owner refinement contract](https://github.com/muhammedsaugt3306/PulsePrint/blob/2e60379fe8ccba06e66ead3a0968db85801f8c2f/skills/looplab/references/PRODUCTION-REFINEMENT-20261226.md). Do not merge or publish a new IPA on the strength of source edits alone. Build 311 remains the public key-free baseline, not an accepted demo.


- **M05.6 / latest verified automated CI head (Dec 23–25, 2026):** commit `8de8fde548ab8cb29cad75a430382b15d677c664` on `codex/m05.6-abdomen-expression-20261221` passed **CircleCI Pipeline #520** (workflow `aeb61e41-c23e-4ebc-8fdd-5f8c49986031`):
  - `looplab-core` (job **284**): **SUCCESS**
  - `looplab-ios` (job **285**): **534/534 passed, 0 failures, 0 skipped, 0 build errors** — iPhone 13 **267/267** + iPhone 13 mini **267/267** (Xcode 27.1 / iOS 27.0)
  - All five requested SmartSpectra channels now have a live authored musical path: **Pulse → Drums**, **Breathing rate → Keys phrase**, **Chest trace → Keys tone/filter**, **Abdominal trace → Bass expression/velocity/duration/syncopation**, and **stable Happy/Surprise expressions → temporary one-bar `LIFT`/`SPARK` events**.
  - Public product/status page: https://kurtstechservices.xyz/loop/ (`/loop/api/health` — static/status surface only; no secret broker, no camera frames, no biometric history persisted).
  - Draft DEV submission (do **not** publish until physical iPhone proof + demo video are ready): [DEV-SUBMISSION-DRAFT.md](docs/submission/DEV-SUBMISSION-DRAFT.md).
  - **Build 311 (Dec 26):** verified unsigned Release ARM64 package, iOS 17+, on the unchanged Pipeline #520 app/Core source. CircleCI packaging job #287 passed. [IPA](https://kurtstechservices.xyz/loop/downloads/LoopLab-iOS-Build311-unsigned.ipa) · [manifest](https://kurtstechservices.xyz/loop/downloads/LoopLab-iOS-Build311-manifest.txt). SHA-256 `e85dc35302cb2d53e1d252804e509438db2735019d313674afd184353679b64f`. Public re-download matched the CI manifest. The canonical `main` tree now includes the validated app and current documentation; the VPS product and status page are updated.
  - **Still open before Dec 27, 2026, 11:59 PM PST (Dec 28, 2026, 8:59 AM WAT):** private signing and Presage credential configuration, physical-iPhone signal-to-music and lifecycle verification, 60–90 s physical-device demo video and final approved DEV entry.

- **Build 307 / Live Jam gameplay candidate (Dec 15):** exact app-source ba23750fb9c49f83eac16df9a6f78c2064cad849 passed 5b7dbccd-7092-45bd-a389-1bca26c6ff03 with **475/475, zero failures**. Live Jam is now signal-first (BODY → MUSIC; Pulse → Drums; Breath → Keys), uses Beat 1–4 as the headline clock, distinct real-event lane visuals, truthful next-bar/apply feedback, and physical audio-start validation. Public key-free IPA: https://livepersona.app/downloads/LoopLab-iOS-Build307-unsigned.ipa; SHA-256 6e2ec563b88b9a17774be48f6d2112adfee55d37fedd784b3f3b843872c0b622. Historical baseline only; superseded by M05.6.

**Canonical memory snapshot — 2026-12-14**

- **Contest priority is now explicit:** Round Two closes **Dec 27, 2026 at 11:59 PM PST**. M07.6 export/share is accepted in automated CI; M03 physical SmartSpectra proof and M05 real signal-to-music integration are now the highest product priority over additional nonessential result features. Primary category: Best Game or Interactive Experience; secondary category: Best Accessibility or Wellbeing Use only without medical framing. See M10-WINNING-SUBMISSION-PLAN.md.
- **M00, M01 and M02 are complete.** M02 is closed at engineering-foundation scope; the old grayscale shell is historical scaffolding, not the current milestone.
- **M03 automated production-sensing + reliability gate is green; physical proof remains open:** exact head `f39253d` passed CircleCI run `102ac64a-c817-4e75-a129-ba3d61afc921`: LoopLabCore **20/20**, iPhone 13 **170 app unit + 39 UI**, iPhone 13 mini **170 app unit + 39 UI** = **438/438, 0 failures**. This includes bounded 3-attempt SmartSpectra startup, finite stop/retry behavior, background cancellation, distinct network/API vs biometric-warm-up states, simplified staged camera setup and AX3 light/dark coverage. Device-package run `25b0244b-1055-4844-a3bf-b9d1581fbabd` produced verified unsigned Release ARM64 **Build 167**, SHA-256 `f434b289b0c108d04fb24affece1cf3a56e6bd7324eb206d5cf995c6ca4bad05`; its manifest truthfully reports `smartspectra_credential=not-embedded`. Credential provisioning plus genuine physical pulse/breathing/expression/reconnect evidence are still required before M03 acceptance.
- **M04 is active:** real local Afro Groove playback, sample-time transport, three authored Live Jam lanes, per-track Mute and single-track Solo are implemented. **M04.6 Solo passed Build #297 with 240/240 automated executions.** Physical-iPhone speaker/headphone listening, loop-seam, interruption/route and longer stability evidence remain open.
- **M06 main-flow convergence is accepted in automated CI:** exact commit 3524227099facdf67bfea94b707a6a839d34086c passed Build #302 on standard iPhone 13 and compact iPhone 13 mini. Core 14/14 + (89 app unit + 24 UI) × 2 = **240/240, 0 failures**. Builds #300/#301 were superseded only by CI infrastructure events; no product source changed for them. Physical-device visual review and actual VoiceOver remain open.
- **M07.0 through M07.6 are accepted in automated CI.** Exact M07.6 head `497b118` passed CircleCI run `e3c57c2b-8f4f-4d93-b692-526444595af1`: iPhone 13 **150/150 app unit + 38/38 UI**, iPhone 13 mini **150/150 app unit + 38/38 UI**, all zero failures; LoopLabCore also passed. WAV export renders the exact saved composition to temporary 44.1 kHz stereo PCM16 and opens the native share sheet without starting camera/SmartSpectra/JamSession/network.

- **M05 authored gameplay/audio gate is green in automated CI; physical acceptance remains open:** exact head `875989d061dcec9eeb67513ac7e81df7c9ef2c11` passed CircleCI run `3806f3b6-3306-433d-b3fa-49f50ad14e75`: LoopLabCore **21/21**; iPhone 13 **184 app unit + 39 UI**; iPhone 13 mini **184 app unit + 39 UI** = **467/467, 0 failures**. This full regression includes Sound Kit light/dark contrast, selection continuity, instrument previews, Dynamic Type/touch targets, Live Jam/Readiness/Your Loop accessibility and authored Drums/Keys gameplay. Physical SmartSpectra causality, audio listening, speaker/headphone transitions, loop seams, thermal/battery and spoken VoiceOver remain open. Public unsigned Release ARM64 **Build 304** is verified at [https://livepersona.app/downloads/LoopLab-iOS-Build304-unsigned.ipa](https://livepersona.app/downloads/LoopLab-iOS-Build304-unsigned.ipa) (SHA-256 `739118f9a4087096e4c92fd70bce4ef444ffdc3e18b431884fd62c2f80984b1e`); the manifest confirms neither a reusable SmartSpectra key nor the OAuth plist is embedded, so use it for re-signed touch-only/audio checks, not live-sensing proof.
- **M08.1 production-feel slice is green in automated CI; physical approval remains open.** The Live Jam screen now behaves as one performance surface, with compact status, lane-attached selectors, fixed-footer placement assertions, immediate tactile feedback and optional haptics. An AX3 clipping regression was corrected with a dedicated vertical header for accessibility text sizes; the original audits remain enabled. See `M08-PRODUCTION-FEEL-CONTROL-MAP.md`. This does not close all M08 reliability/privacy/thermal/physical-device work.
- **Centralized SmartSpectra access requirement (Dec 14):** end users must never enter a Presage API key. Preferred production path is the documented Presage OAuth registration; a custom Loop Lab broker is blocked until Presage confirms a supported short-lived token exchange. Never return the master key to the app. Home remains authentication-free; authentication starts only after explicit camera-sensing intent. A private API-key-provisioned IPA may be used only for the owner's pre-Dec-20 physical proof and must never be shared or uploaded. See skills/looplab/references/SMARTSPECTRA-AUTH-ARCHITECTURE.md.
- **M08.2 OAuth/App Attest configuration path is green in automated CI; physical authentication remains open:** the runtime resolves Presage OAuth from a private local `PresageService-Info.plist`, gives OAuth precedence, fails closed on invalid configuration, and checks authentication before requesting camera permission. The app target declares the App Attest environment; public CircleCI/Bitrise packages reject both reusable API keys and the private OAuth plist. Exact head `875989d` passed the 467/467 two-device run above. Presage registration for Bundle ID `com.looplab.ios` plus the Apple Team ID, private plist, local signing and physical OAuth/App Attest proof remain outstanding. Build 304 is deliberately key/config-free and cannot prove live sensing.

Active refinement branches: `codex/production-refinement-20261226` and `codex/audio-refinement-20261226`; both pending validation. Prior verified implementation: `codex/m05.6-abdomen-expression-20261221`.

**Memory rule:** implementation may remain on the active feature branch, but main must carry the latest verified project-memory snapshot after every accepted milestone or material gate change. Historical build notes are evidence only; they must never override this current-status block.

The repository may still be named PulsePrint until the owner renames it. The product name is **Loop Lab**.

## Judge quick verification

The challenge-defining path is intentionally reviewable from a small set of files:

1. **Consent and camera permission:** [CameraPermissionService.swift](LoopLabApp/Sources/Core/Sensing/CameraPermissionService.swift) and [ReadinessPlaceholderView.swift](LoopLabApp/Sources/App/ReadinessPlaceholderView.swift).
2. **SmartSpectra configuration and SDK-to-domain translation:** [SmartSpectraSensingService.swift](LoopLabApp/Sources/Core/Sensing/SmartSpectraSensingService.swift). Telemetry (`enableTelemetry = false`) and image output (`imageOutputEnabled = false`) are disabled before every start; all five requested metrics (pulse rate, breathing rate, chest trace, abdomen trace, expressions) enter app-owned transient snapshots.
3. **Production lifecycle and secret boundary:** [AppCoordinator.swift](LoopLabApp/Sources/App/AppCoordinator.swift) and [SmartSpectraRuntimeConfiguration.swift](LoopLabApp/Sources/Core/Sensing/SmartSpectraRuntimeConfiguration.swift).
4. **Deterministic body-driven session fingerprint:** [BodySessionMusicProfiler.swift](LoopLabApp/Sources/Core/Audio/BodySessionMusicProfiler.swift).
5. **Validated signal → audible music (all 5 channels):** [LiveJamAudioController.swift](LoopLabApp/Sources/Core/Audio/LiveJamAudioController.swift). Signal quality gates and Mute/Solo precedence are implemented and simulator-tested; physical stale-data and expression lifecycle behavior remain to be demonstrated.
6. **Visible proof during the jam:** [LiveJamView.swift](LoopLabApp/Sources/Features/LiveJam/LiveJamView.swift) and [LiveJamSignalStrip.swift](LoopLabApp/Sources/Features/LiveJam/LiveJamSignalStrip.swift). LIVE INPUTS displays pulse/breath/chest/abdomen targets with honest “Finding…” states and event-based `LIFT`/`SPARK` feedback only after audio changes.
7. **Consent, storage, sharing and deletion disclosure:** [CONSENT-DATA-HANDLING.md](CONSENT-DATA-HANDLING.md).
8. **Contest submission draft (unpublished pending physical proof + video):** [DEV-SUBMISSION-DRAFT.md](docs/submission/DEV-SUBMISSION-DRAFT.md).

Synthetic fixtures are automated-test inputs only and are not accepted as demo evidence. The final submission must show this same causal path on a physical iPhone with a real consented SmartSpectra session.

### Judge/local iOS setup

Requirements:
- macOS with a current Xcode capable of iOS 17+;
- XcodeGen;
- a valid SmartSpectra SDK credential obtained from Presage.

Generate the reviewable Xcode project:

```sh
cd LoopLabApp
xcodegen generate --spec project.yml
open LoopLab.xcodeproj
```

`LoopLabApp/Package.resolved` pins the SmartSpectra Swift package used by the project. Do not commit a credential.

For a local Xcode run, add the credential to the Loop Lab scheme as the environment variable:

```text
LOOPLAB_SMARTSPECTRA_API_KEY=<your Presage credential>
```

The runtime resolver can also read the packaged Info.plist key `LoopLabSmartSpectraAPIKey` for controlled local development, but **CI packaging intentionally forces that field empty and refuses to publish an IPA if a reusable SmartSpectra API key is present**. A private unsigned IPA can be provisioned locally for device testing with `tools/provision_smartspectra_ipa.py`; never upload that credentialed derivative.

The judge-facing release target is Presage OAuth + App Attest after the exact Bundle ID/Apple Team ID registration and physical-device authentication gate pass. API-key mode remains a development fallback, not the public release architecture.

For private OAuth setup, register Bundle ID `com.looplab.ios` with the exact 10-character Apple Team ID in the Presage developer portal, enable sandbox for locally signed testing, and download `PresageService-Info.plist`. Place it at `LoopLabApp/PresageService-Info.plist` on the private Mac. The XcodeGen app target bundles it automatically; `.gitignore` keeps it out of Git. The runtime validates `IS_OAUTH_ENABLED`, `CLIENT_ID`, `SUB` and optional `BUNDLE_ID`, gives OAuth precedence over any API key, and fails closed on invalid OAuth config. Do not upload this private plist or a credentialed IPA to public CI/downloads.

App Attest is configured through `LoopLabApp/LoopLabApp.entitlements`; local/sandbox signing defaults to the `development` environment. For a production archive override `APP_ATTEST_ENVIRONMENT=production`. App Attest must be tested on a supported physical iPhone, not the simulator. See [SmartSpectra iOS notes](skills/looplab/references/SMARTSPECTRA-IOS.md).

Without either a valid OAuth plist or a private development API key, the app remains reviewable and the touch-only music path works, but it truthfully reports that SmartSpectra sensing is not configured rather than fabricating live data.

## Product decisions

- Live Jam is the core experience: the music starts immediately and valid signals shape it.
- First palette: Afro Groove.
- First instrument roles: percussion, bass, keys/melody.
- Facial-expression controls are optional and experimental: LIFT and SPARK.
- Touch gestures are app controls, not SmartSpectra output.
- Constrained local composition, not random music.
- Swift + SwiftUI + AVAudioEngine.
- No external music-generation API or Loop Lab-owned backend in V1.

## Core package

Run the pure Swift core tests:

```sh
cd LoopLabCore
swift test
```

Synthetic signal fixtures are unit-test inputs only. They must never be presented as live Presage proof.

## Project memory

Read AGENTS.md before contributing.

The durable skill and references live in skills/looplab/:

- [Loop Lab project skill](skills/looplab/SKILL.md)
- [Product definition](skills/looplab/references/PRODUCT.md)
- [Approved output direction](skills/looplab/references/OUTPUT-DIRECTION.md)
- [Live Jam interaction contract](skills/looplab/references/LIVE-JAM-INTERACTION.md)
- [Music engine specification](skills/looplab/references/MUSIC-ENGINE.md)
- [UI/UX craft standard](skills/looplab/references/UI-DESIGN-STANDARD.md)
- [Screen architecture](skills/looplab/references/SCREEN-ARCHITECTURE.md)
- [Milestone 00 — Product direction](skills/looplab/references/MILESTONE-00-PRODUCT-DIRECTION.md) — complete
- [Milestone 01](skills/looplab/references/MILESTONE-01.md) — complete
- [Milestone 02](skills/looplab/references/MILESTONE-02.md) — complete at engineering-foundation scope
- [Milestone 03](skills/looplab/references/MILESTONE-03.md)
- [Milestone 04](skills/looplab/references/MILESTONE-04.md)
- [Milestone 05](skills/looplab/references/MILESTONE-05.md)
- [Milestone 06](skills/looplab/references/MILESTONE-06.md)
- [Milestone 07](skills/looplab/references/MILESTONE-07.md)
- [Milestone 08](skills/looplab/references/MILESTONE-08.md)
- [M08 production-feel and button-placement map](skills/looplab/references/M08-PRODUCTION-FEEL-CONTROL-MAP.md)
- [Milestone 09](skills/looplab/references/MILESTONE-09.md)
- [Milestone 10](skills/looplab/references/MILESTONE-10.md)
- [Future backlog](skills/looplab/references/MILESTONE-11-FUTURE.md)
- [Milestone plan](skills/looplab/references/MILESTONES.md)
- [SmartSpectra iOS notes](skills/looplab/references/SMARTSPECTRA-IOS.md)
- [Contest compliance](skills/looplab/references/CHALLENGE.md)
- [TWXstars engineering reference](skills/looplab/references/TWXSTARS-ENGINEERING-REFERENCE.md)
- [TWXstars UI/UX rules](skills/looplab/references/TWXSTARS-UIUX-RULES.md)
- [UI/UX quality gate](skills/looplab/references/UI-UX-QUALITY-GATE.md)
- [Project status](skills/looplab/references/PROJECT-STATUS.md)
- [CircleCI iOS fallback pipeline](skills/looplab/references/CIRCLECI-PIPELINE.md)
- [Bitrise iOS pipeline and historical acceptance evidence](skills/looplab/references/BITRISE-PIPELINE.md)
- [M02 manual acceptance packet](skills/looplab/references/M02-MANUAL-ACCEPTANCE.md)

## Design and engineering rules

The UI must look intentionally designed and native to iOS, not like a generic AI-generated mockup. Use Apple Human Interface Guidelines, grayscale wireframes, real-device review, clear musical controls and repeated user feedback. Do not copy the Akai MPC's proprietary UI or assets.

No secrets, API keys, OAuth configuration, signing credentials or personal data belong in this repository.

## Historical M02 shell reference

The original six-screen grayscale shell and its M02 acceptance history remain in [M02-UI-SHELL-PLAN.md](skills/looplab/references/M02-UI-SHELL-PLAN.md) for reference only. Current visual implementation follows [M06-SCREEN-BY-SCREEN-PLAN.md](skills/looplab/references/M06-SCREEN-BY-SCREEN-PLAN.md), [FACEBOOK-INSPIRED-VISUAL-DIRECTION.md](skills/looplab/references/FACEBOOK-INSPIRED-VISUAL-DIRECTION.md) and [IMPECCABLE-NATIVE-IOS-REFERENCE.md](skills/looplab/references/IMPECCABLE-NATIVE-IOS-REFERENCE.md).

- [Home / My Loops screen specification](skills/looplab/references/SCREEN-01-HOME.md) — Screen 01 implementation and automated gate; manual screenshot, VoiceOver and physical-iPhone review remain open.

## Native iOS app foundation

The first M02 app-shell implementation is in [LoopLabApp](LoopLabApp/README.md). It uses a reviewable XcodeGen manifest and imports LoopLabCore as a local package. The generated Xcode project is not committed.

The Bitrise macOS workflow remains defined in [bitrise.yml](bitrise.yml), but its workspace reached the plan resource limit. The explicitly requested CircleCI fallback is defined in [.circleci/config.yml](.circleci/config.yml) and documented in [CIRCLECI-PIPELINE.md](skills/looplab/references/CIRCLECI-PIPELINE.md). Latest exact-head iOS acceptance is `875989d`: Core 21/21 + iPhone 13 184 app/39 UI + iPhone 13 mini 184 app/39 UI = **467/467**, with both result bundles uploaded. Public unsigned Release ARM64 Build 304 is verified for physical touch-only/audio review; it contains no SmartSpectra key or OAuth plist.
