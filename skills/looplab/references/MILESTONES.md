# Loop Lab — complete milestone roadmap

Last updated: 2026-12-26.
Product: **Loop Lab**.
Repository currently named: muhammedsaugt3306/PulsePrint (the user plans to rename it manually).

This is the durable master plan. Individual milestone documents contain detailed scope and acceptance criteria. The GitHub roadmap, not a chat transcript, is the source of truth for what is planned, complete, blocked or deferred.

## Product destination

A native iPhone music-making game in which a coherent authored groove starts immediately and the user's live SmartSpectra signals, optional facial-expression commands and touch controls shape the music. The result is a replayable original loop with a cover card, local save, remix and share.

Three approved palette targets: Afro Groove, Lo-Fi Room and Night Drive. Three top-level roles: percussion, bass and keys/melody. Only Afro Groove is implemented today; additional palettes remain unavailable until their complete audio paths pass acceptance.

## Milestone sequence

Cumulative release candidate: [PR #3](https://github.com/muhammedsaugt3306/PulsePrint/pull/3) at `d5d1daff3787df7f86f5186f7c2d101cb7390826`, [CircleCI #528](https://app.circleci.com/workflow/f5b1a8c3-a85b-4f07-b4ac-c6aaafc1aa49). The production source is unchanged from the previous candidate. It preserves the starting feel on restart, applies a fresh snapshot after audio preparation, excludes blocked rate histories and distinguishes a connected camera from useful live inputs.

Previous validation #526 passed Core; both iPhone simulators passed 276/277 and failed the identical pulse-fixture assertion because median 97.5 maps exactly to 0.5. The corrected test independently checks normalized pulse, blocked breathing and changed fingerprint. Matching package [#529](https://app.circleci.com/workflow/9f2fc2c3-7f28-4b92-9ba0-42b509c26eac) is pending; App/Core trees match. Public Build 311 remains in place until both new workflows succeed. No private credential is included in the public package.

**Demo acceptance:** Real physical iPhone; show accepted SmartSpectra measurements in Live Jam, clearly audible signal-driven changes, and two sessions with the same sound kit and different arrangements. Keep narration brief; never present synthetic fixtures as live inputs. Physical verification and the demo remain open.

**Owner feedback, Dec 26 — release acceptance reopened.** Build 311 is installed privately; repeated-sounding music, missing Bass phrase controls, and excessive/repetitive UI text and unsafe action placement are owner-reported defects. Automated success is not a substitute for physical audio/UI acceptance.
- Library refinement: [48f08e9](https://github.com/muhammedsaugt3306/PulsePrint/commit/48f08e966fd4f05a20f944f6dd6a8d54807cacfa), CircleCI [#524](https://app.circleci.com/workflow/9e661518-7645-4808-8b49-fd0040cad7b6) running. Prior #523 passed Core and 267/268 standard iPhone tests; explicit native Cancel alert correction is under validation; compact regression remains required.
- Audio/guide refinement: [2e60379](https://github.com/muhammedsaugt3306/PulsePrint/commit/2e60379fe8ccba06e66ead3a0968db85801f8c2f), CircleCI [#525](https://app.circleci.com/workflow/ad29f5e6-1656-4ec0-883c-6d8fca9c922d) running. Candidate adds genuine Hold/Groove/Run Bass variants, quality-gated bar-boundary abdomen control and direct touch, corrected canonical player buffers, shared-key variants, differentiated percussion, starting intensity, stale-expression and background handling, and a condensed Control Guide. Requires full CI plus physical listening.
- Still open: late-valid body fingerprint adoption, two genuinely different real-device sessions, saved-loop detail/replay/export/delete hierarchy, New Jam and camera-readiness polish, additional sound palettes (not exposed as fake options), and final demo. See the [owner refinement contract](https://github.com/muhammedsaugt3306/PulsePrint/blob/2e60379fe8ccba06e66ead3a0968db85801f8c2f/skills/looplab/references/PRODUCTION-REFINEMENT-20261226.md). Do not merge or publish a new IPA on the strength of source edits alone. Build 311 remains the public key-free baseline, not an accepted demo.


| Milestone | Name | Status | Depends on |
|---|---|---|---|
| M00 | Product direction and interaction decisions | Complete at decision level | — |
| M01 | Core music grammar and signal interpreter | Complete | M00 |
| M02 | Native iOS foundation and app architecture | **Complete** — Build #130/#136: 112/112 automated executions green; architecture/state/accessibility shell verified. Placeholder visual approval deferred to M06 | M01 |
| M03 | Device bootstrap + SmartSpectra live integration and signal proof | **Automated reliability gate green; physical proof active** — latest exact head `875989d` passed **467/467** across Core + iPhone 13 + iPhone 13 mini; bounded retry/timeout/background ownership remains regression-verified. Public unsigned ARM64 Build 304 is key/config-free for touch-only checks; private OAuth/App Attest signing + real pulse/breathing/expression/reconnect proof remain | M02; physical iPhone |
| M04 | Local audio engine and first sound kit | **Active** — real touch-only groove + transport + 3 lanes + Mute + Solo implemented; M04.6 Solo passed #297 at 240/240. Physical iPhone listening/lifecycle quality remains blocking | M01; isolated work may proceed alongside M03 |
| M05 | Live Jam signal-to-music integration | **M05.6 automated CI GREEN (`8de8fde`, Pipeline #520: Core #284 + iOS #285 = 534/534, 0 failures); physical acceptance OPEN** — all five SmartSpectra channels (Pulse → Drums, Breath → Keys phrase, Chest → Keys tone, Abdomen → Bass, stable expressions → temporary `LIFT`/`SPARK`) and body-derived fingerprints are implemented; physical listening, differentiation & lifecycle proof remain | M03 + M04 + M06 |
| M06 | Product UI/UX design and native SwiftUI screens | **Main-flow convergence accepted** — exact commit 3524227 passed Build #302 at 240/240 across Core + standard/compact simulators; physical-device visual/VoiceOver review remains | M02; interaction contracts informed by M03–M05 |
| M07 | Finished loop, local library, editing and sharing | **M07.0 through M07.6 accepted in automated CI** — save, replay, delete, deterministic remix, temporary WAV export and native sharing are green; physical listening/share-destination compatibility remains | M04 + accepted M06 main-flow gate for bridge; M05 before full signal-result semantics |
| M08 | Reliability, privacy, accessibility and performance hardening | **Active** — M08.1 production-feel gate and M08.2 OAuth/App Attest configuration path pass the 467/467 exact-head run; physical OAuth/App Attest, haptic/VoiceOver/visual, lifecycle, privacy and thermal gates remain | M02–M07 |
| M09 | Beta validation, sound quality and release candidate | **Verified unsigned Build 311 package delivered; physical validation remains open** | M07 + M08 |
| M10 | Presage challenge submission and public handoff | **Contest-readiness planning active** — deadline Dec 27, 2026 11:59 PM PST; real-signal proof, consent/data handling, public repo/demo and category positioning are release blockers | M03 + M05 + contest-path M08/M09 gates |
| M11 | Post-V1 expansion backlog | Deferred, not approved for V1 | M10 or separate reprioritisation |

## What each stage delivers

### M00 — Product direction
**Complete.** See [MILESTONE-00-PRODUCT-DIRECTION.md](MILESTONE-00-PRODUCT-DIRECTION.md) for the signed-off product and V1 scope record. Approved decisions: Live Jam, authored musical grammar, Afro Groove, three instrument roles, signal mappings, optional LIFT/SPARK expression commands, touch editing, local-first V1 and no external music-generation API or Loop Lab-owned backend.

### M01 — Core logic
**Complete.** Platform-independent Swift package for timestamped signal handling, confidence/freshness gates, expression-command gating and deterministic authored composition. GitHub Actions run 48440278253 passed: 14 tests executed, 0 failures. This verifies the pure Swift core package on Linux only; it does not prove iOS, AVAudioEngine, SmartSpectra or physical-device behaviour.

Detailed plan: [MILESTONE-01.md](MILESTONE-01.md).

### M02 — Native app foundation
**Complete at engineering scope.** Build #130 first passed 112/112 across core + both simulator sizes; Build #136 repeated 112/112 while also verifying dual-device artifact preservation. The shell remains grayscale and is not the approved final product UI. Product-owner visual approval and full VoiceOver design acceptance are intentionally deferred to M06/M08. Real-device launch moves into M03.0 instead of blocking the foundation milestone.

Detailed plan: [MILESTONE-02.md](MILESTONE-02.md).

### M03 — Device bootstrap + real SmartSpectra proof
First produce and validate a sideloadable ARM64 device build from the verified M02 foundation. Then pin the current supported SmartSpectra Swift package, implement consent/camera lifecycle and the app-owned adapter, and verify real pulse/breathing/expression data on a physical iPhone with honest privacy/network evidence.

Detailed plan: [MILESTONE-03.md](MILESTONE-03.md).

### M04 — Local audio and first kit
Render the authored composition through AVAudioEngine, create original/licensed Afro Groove sounds, establish audio clock/sequencer and pass loop/audio quality checks.

Detailed plan: [MILESTONE-04.md](MILESTONE-04.md).

### M05 — Live Jam integration
**M05.1 and M05.2 authored gameplay/audio automated gate is GREEN; M05.3 signal-intelligence work is in progress; physical acceptance remains open.** Exact head `875989d061dcec9eeb67513ac7e81df7c9ef2c11` passed CircleCI run `3806f3b6-3306-433d-b3fa-49f50ad14e75`: Core 21/21 + 184 app unit/39 UI on each of iPhone 13 and iPhone 13 mini = **467/467, 0 failures**. Fresh stable pulse selects authored Light/Steady/Full Drums at a bar boundary; fresh stable breathing selects authored Soft/Open/Lifted Keys phrases at a bar boundary; touch can select the same states; Mute/Solo remains authoritative. Physical SmartSpectra listening/signal proof, speaker/headphone transition checks and loop-seam/thermal review remain mandatory. Unsigned Release ARM64 **Build 304** is publicly verified at [https://livepersona.app/downloads/LoopLab-iOS-Build304-unsigned.ipa](https://livepersona.app/downloads/LoopLab-iOS-Build304-unsigned.ipa) (SHA-256 `739118f9a4087096e4c92fd70bce4ef444ffdc3e18b431884fd62c2f80984b1e`); credential and OAuth plist are not embedded, so it is for touch-only physical audio review, not live sensing proof.

Detailed plan: [MILESTONE-05.md](MILESTONE-05.md). Signal diagnostics slice: [M05.3-SIGNAL-INTELLIGENCE.md](M05.3-SIGNAL-INTELLIGENCE.md). SmartSpectra channel inventory and mapping proposal: [SMARTSPECTRA-INPUT-INVENTORY-AND-MUSIC-MAPPING.md](SMARTSPECTRA-INPUT-INVENTORY-AND-MUSIC-MAPPING.md). User-facing interaction contract: [LIVE-JAM-EXPERIENCE.md](LIVE-JAM-EXPERIENCE.md).

### M06 — UI/UX and SwiftUI screens
**Main-flow convergence accepted in automated CI.** Exact commit 3524227 passed Build #302 at 240/240 across Core + standard/compact simulators. Physical-device visual approval and actual VoiceOver remain open. Before every screen task, the mandatory TWXstars UI/UX preflight remains required.

Detailed plan: [MILESTONE-06.md](MILESTONE-06.md). Screen-by-screen plan: [M06-SCREEN-BY-SCREEN-PLAN.md](M06-SCREEN-BY-SCREEN-PLAN.md). Visual tokens: [FACEBOOK-INSPIRED-VISUAL-DIRECTION.md](FACEBOOK-INSPIRED-VISUAL-DIRECTION.md). Live Jam hierarchy and gameplay proposal: [LIVE-JAM-EXPERIENCE.md](LIVE-JAM-EXPERIENCE.md).

### M07 — Result and ownership
**M07.0 through M07.6 are accepted automated slices.** M07.6 exact head `497b118` passed CircleCI run `e3c57c2b-8f4f-4d93-b692-526444595af1` with iPhone 13 150 app unit + 38 UI and iPhone 13 mini 150 app unit + 38 UI, zero failures; LoopLabCore passed. Temporary 44.1 kHz stereo PCM16 WAV export and native sharing are now green without camera/SmartSpectra/JamSession/network startup. Physical playback/share-destination compatibility remains open.

Detailed plan: [MILESTONE-07.md](MILESTONE-07.md).
Finish/result bridge: [FINISH-RESULT-FLOW.md](FINISH-RESULT-FLOW.md).

### M08 — Hardening
**Active; M08.1 production-feel and M08.2 OAuth/App Attest configuration paths are green in automated CI.** Exact head `875989d` passed CircleCI run `3806f3b6-3306-433d-b3fa-49f50ad14e75`: Core 21/21 + 184 app unit/39 UI on each of iPhone 13 and iPhone 13 mini = **467/467, zero failures**. Sound Kit contrast/selection/touch-target audits and the full Live Jam/Readiness/Your Loop regression passed. Build 304 is published as a key/config-free touch-only package. Physical OAuth/App Attest authentication, haptic tuning, spoken VoiceOver, visual approval, lifecycle matrix, resource/thermal profiling, privacy audit and deletion verification remain open. The control hierarchy is frozen in [M08-PRODUCTION-FEEL-CONTROL-MAP.md](M08-PRODUCTION-FEEL-CONTROL-MAP.md).

Detailed plan: [MILESTONE-08.md](MILESTONE-08.md).

### M09 — Beta and release candidate
Validate with at least five independent users, review at least ten loops, test the device matrix and produce a reproducible release candidate.

Detailed plan: [MILESTONE-09.md](MILESTONE-09.md).

### M10 — Challenge submission
Build 311 is publicly verified, main is synchronized and the official-format DEV draft is prepared. Physical live-signal proof, a demo video and final submission approval remain mandatory. Contest-readiness planning is active because the Round Two deadline is **Dec 27, 2026 at 11:59 PM PST**. Primary positioning is Best Game or Interactive Experience; the same entry may also enter Best Accessibility or Wellbeing Use without turning the product into a medical app. Public source/setup, a real-signal demo, consent/data disclosure, licences, secret scan and DEV submission are mandatory. Judges must be able to trace camera → SmartSpectra → accepted signal → musical change from the repo and demo.

Detailed plan: [MILESTONE-10.md](MILESTONE-10.md). Winning strategy and demo/repo proof plan: [M10-WINNING-SUBMISSION-PLAN.md](M10-WINNING-SUBMISSION-PLAN.md).

### M11 — Future backlog
Advanced editing beyond the focused voice editor, cloud sync, accounts, social features and optional AI remain deferred. The three approved local sound palettes are now tracked under M05.5 and are no longer an unspecified future-kit idea.

Detailed plan: [MILESTONE-11-FUTURE.md](MILESTONE-11-FUTURE.md).

## Mandatory UI/UX rule

Before every screen, component, form, sheet, navigation or interaction change, read:
- AGENTS.md and skills/looplab/SKILL.md;
- UI-DESIGN-STANDARD.md and SCREEN-ARCHITECTURE.md;
- IMPECCABLE-NATIVE-IOS-REFERENCE.md and relevant native playbooks;
- TWXSTARS-ENGINEERING-REFERENCE.md;
- TWXSTARS-UIUX-RULES.md and UI-UX-QUALITY-GATE.md;
- the relevant TWXstars source, phase documents and tests;
- relevant Apple Human Interface Guidelines and SwiftUI docs.

This is not optional and applies in every future chat and automated run. See [MILESTONE-06.md](MILESTONE-06.md).

## Continuous hardening rule

Every milestone follows: define → implement the smallest vertical slice → build → test → physical-device verify where relevant → harden → rerun → record evidence → update docs. A milestone does not become complete because code was written or compilation succeeded.

## V1 exclusions

No Loop Lab-owned backend, account system, admin dashboard, cloud sync, public gallery, social network, leaderboard, analytics, ads, external music-generation API or full professional DAW unless the user explicitly approves a later product change.

## M02 screen-by-screen delivery

The M02 grayscale shell in [M02-UI-SHELL-PLAN.md](M02-UI-SHELL-PLAN.md) remains the historical interaction/state baseline. Current visual work follows [FACEBOOK-INSPIRED-VISUAL-DIRECTION.md](FACEBOOK-INSPIRED-VISUAL-DIRECTION.md) and [M06-SCREEN-BY-SCREEN-PLAN.md](M06-SCREEN-BY-SCREEN-PLAN.md). Build one page at a time and do not proceed until its actions, navigation/state continuity, focused tests and accessibility/layout checks pass.


### Build #44 — automated Home gate passed (2026-12-10)

- Bitrise full workflow: SUCCESS; 0 credits. [Build report](https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/76068382-4a7e-46ba-81b2-28a867a4416e).
- LoopLabCore: 14/14 passed.
- App unit tests: 12/12 passed on standard iPhone 13 and 12/12 on compact iPhone 13 mini.
- Home UI tests: 7/7 passed on iPhone 13 and 7/7 on iPhone 13 mini.
- Apple accessibility audits passed for empty Home and populated Home (initial and scrolled) on both simulators. Dynamic Type, New Jam, retry/recovery, saved-loop selection and Settings/Control Guide navigation all passed.
- XCUITest screenshot export, test reports and artifact deployment succeeded.
- The automated Home gate was green. The user later explicitly authorised continuation through subsequent M02 shell pages; this did not waive screenshot approval, actual VoiceOver or physical-iPhone review. M02 must not be marked complete until those manual items and remaining page gates are recorded.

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


### Build #86 follow-up — Live Jam root surface investigation

- LoopLabCore 14/14 and native app unit tests 27/27 passed.
- Standard iPhone 13 UI suite: 13/14. Readiness AX3 passed; Live Jam title AX3 failed again despite semantic foreground and a direct title background fill.
- The Xcode test step stopped emitting output after the standard UI results; the worker was aborted to release it. Bitrise credit cost: 0. Compact iPhone 13 mini did not run.
- Source comparison: Readiness's content is wrapped in a full-height root `VStack` with a semantic background; Live Jam returned the `ScrollView` directly. The next targeted change aligns Live Jam's root/scroll container structure with Readiness without changing typography, copy or audit thresholds.


### Build #87 follow-up — Live Jam semantic foreground investigation

- LoopLabCore 14/14 and native app unit tests 27/27 passed.
- Standard iPhone 13 UI suite: 13/14. Readiness AX3 passed; Live Jam title AX3 failed despite the full-height root/ScrollView surface alignment.
- All 14 UI test methods emitted results; the Xcode worker did not finalize the test step and was aborted. Bitrise credit cost: 0. Compact iPhone 13 mini did not run.
- The next targeted experiment uses SwiftUI's native `.primary` foreground for the large Live Jam heading instead of bridging `UIColor.label` through the shared helper. Keep the semantic background and strict audit unchanged.


### Build #101 — Readiness scroll-viewport follow-up (2026-12-11)

- LoopLabCore: 14/14 passed.
- Native app unit tests: 27/27 passed on standard iPhone 13 and compact iPhone 13 mini.
- Standard iPhone 13 UI suite: 22/22 passed.
- Compact iPhone 13 mini UI suite: 20/22 passed; workflow status **ERROR**.
- Your Loop and Live Jam AX3 light/dark audits pass on both simulator sizes. Home, Sound Kit, navigation, saved-loop recovery and readiness state/route tests pass.
- The only failures are Readiness AX3 light and dark at the positioning viewport. The entry check confirms the introduction heading is fully inside the scroll viewport on entry; after scrolling to Positioning, the same heading is partly clipped at (24, -141, 217.33, 281.67) and Apple's contrast audit flags it.
- This narrows the remaining defect beyond the prior inherited-scroll-offset hypothesis. The next patch adds local semantic system-background surfaces to the page heading and section labels, following the proven Your Loop heading treatment, and captures the positioning viewport. The accessibility audit and contrast thresholds remain unchanged.
- M02 remains active pending a full automated pass, user screenshot approval, actual VoiceOver and physical-iPhone review. M03 must not start yet.

### Build #130 — M02 automated gate green (2026-12-11)

- Exact commit `3b4d429b341c0f57ce4733c907dd08ea9428b2d0`.
- Core 14/14; standard 27/27 app unit + 22/22 UI; compact 27/27 app unit + 22/22 UI.
- 112/112 automated executions passed; Bitrise SUCCESS, cost 0.
- M02 remains active only for screenshot approval, VoiceOver and physical-iPhone review.
