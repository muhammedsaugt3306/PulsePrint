# Milestone 06 — Product UI/UX design and native SwiftUI screens


## 2026-12-15 — Build 306 accepted automated candidate

Exact app-source head 9105ecde4cf37d77f741aba3b7064bc2d8a92959 passed CircleCI run b3fd4739-0bde-4faa-9162-eb440ddf3498 with **475/475 tests, zero failures**: LoopLabCore **21/21**; iPhone 13 **187 app unit + 40 UI**; iPhone 13 mini **187 app unit + 40 UI**. Both Xcode device-class runs ended TEST SUCCEEDED.

This head includes the branded AppIcon, the corrected Camera Setup → Live Jam entry gate, the native Control Guide, and hardened async export-test waits. There are no placeholder destinations left in LoopLabApp/Sources.

Unsigned ARM64 Release **Build 306** was produced by package run 5120a413-c717-4cf5-94fd-aea0764da3be / job dc930882-076b-43c0-b8c8-9a125291d64e from the same exact app-source head. Public IPA: https://livepersona.app/downloads/LoopLab-iOS-Build306-unsigned.ipa. SHA-256: 6af9c2744d5f6359b538befbf360ec916107b2a809d047972dec8753d2664fce. Independent inspection confirms com.looplab.ios, version 0.1.0 (306), iOS 17+, ARM64, compiled AppIcon assets, empty reusable SmartSpectra API-key field, no Presage OAuth plist, and no signature. The public re-download matched the CI artifact byte-for-byte.

Build 306 is the current public key-free device candidate. For the owner's private physical SmartSpectra proof only, provision a separate local copy with the hidden-key provisioner and re-sign it privately. Do not upload or share the credentialed derivative.

Automated acceptance does **not** close physical sensing, listening, haptic, VoiceOver, visual, lifecycle or thermal gates.

Status: **MAIN-FLOW UI IMPLEMENTED; AUTOMATED GATE GREEN; PHYSICAL VISUAL/VOICEOVER REVIEW OPEN.** Exact app-source head 9105ecde4cf37d77f741aba3b7064bc2d8a92959 passed the 475/475 two-device CircleCI gate. Home, Sound Kit, Camera Setup, Live Jam, Your Loop, Remix, Settings & Privacy and the native Control Guide are implemented; there are no placeholder destinations in the app source. Physical-device screenshot approval, actual VoiceOver speech/focus review and product-owner feel remain open.

## Objective
Deliver a distinctive, carefully crafted native iOS experience that feels like a real musical instrument, not a generic AI-generated interface.

## Mandatory preflight before every screen or UI change
Read:
1. Repository AGENTS.md.
2. skills/looplab/SKILL.md.
3. references/UI-DESIGN-STANDARD.md.
4. references/FACEBOOK-INSPIRED-VISUAL-DIRECTION.md and references/M06-SCREEN-BY-SCREEN-PLAN.md.
5. references/LIVE-JAM-EXPERIENCE.md for the Live Jam screen and any shared signal-feedback components.
6. references/IMPECCABLE-NATIVE-IOS-REFERENCE.md and the relevant Impeccable native playbooks.
7. references/SCREEN-ARCHITECTURE.md.
8. references/TWXSTARS-ENGINEERING-REFERENCE.md.
9. references/TWXSTARS-UIUX-RULES.md.
10. The current screen's spec, implementation and relevant TWXstars source/tests.
11. Apple's Human Interface Guidelines relevant to the screen.

Do not begin screen code until this review is done. Record the applicable TWXstars lessons and any behaviour that must be preserved in the screen's implementation/review notes.

## Screens and supporting surfaces
- Home / My Loops.
- New Jam / sound-kit selection and sound preview.
- Camera consent and privacy explanation.
- Position & Readiness.
- Live Jam instrument view: three track lanes, playhead, kit/pattern, meaningful live state and essential transport.
- Your Loop / Arrange: replay and a small set of musical edits.
- Local library and saved-loop detail.
- Control Guide / Learn LIFT and SPARK.
- Settings & Privacy.
- Permission, error, interruption, empty, loading and recovery states.

## Design process
- Start with the user task, screen hierarchy and low-fidelity wireframe. Apply the working blue-and-white tokens from the visual-direction document; do not return to the rejected grayscale identity.
- Apply the user's approved compactness and alignment constraints: fewer decorative hairlines, restrained type scale, proportionate controls and deliberate button-label placement.
- Use native semantic text styles and Dynamic Type; do not shrink body copy or hit areas to make a screenshot look compact.
- Prefer grouping, spacing and clear hierarchy over repeated outlined cards or divider-heavy layouts.
- Use the central blue-and-white visual system with restrained typography, spacing and motion after hierarchy and control grouping are sound.
- Use native SwiftUI conventions for navigation, sheets, buttons, safe areas and accessibility unless a custom control has a clear musical purpose.
- Use MPC as a musical interaction reference only, not a visual or asset template.
- Review real screenshots and actual interaction on a physical iPhone.
- Refine in multiple passes; never accept a glossy static mockup as proof of a usable screen.
- Every control must do something real, be accessible and have a tested state.

## Explicit exclusions
No gratuitous neon gradients, repeated glass cards, floating orbs/particles, fake waveforms, decorative signal charts, generic dashboard patterns, excessive rounded cards, oversized marketing text or meaningless badges. Do not copy TWXstars styling; transfer its engineering and UX discipline.

## 2026-12-14 — Control Guide implementation

The last placeholder destination is replaced by a native Control Guide. It teaches only release-owned inputs: Pulse → Drums, Breathing → Keys and direct touch alternatives. LIFT/SPARK are intentionally omitted because their core command logic is not yet physically accepted/enabled for this release. The guide starts no camera, audio or Presage authentication and contains no simulated detector.

Automated coverage now verifies real Home → Control Guide navigation, no provider-auth/camera side effects, AX3/dark layout reachability and absence of premature LIFT/SPARK teaching. Physical visual/VoiceOver approval remains open.

## Acceptance criteria
- [ ] Every planned screen has a written goal, wireframe, states, navigation and acceptance test.
- [ ] TWXstars preflight is completed for every screen implementation.
- [ ] All controls have real actions and accessible labels/values/hints.
- [ ] Typography, button-label alignment, control proportions and separator/border use pass the Impeccable native review.
- [ ] All tappable targets remain at least 44 × 44 pt while visual styling stays restrained.
- [ ] Dynamic Type, VoiceOver, Reduce Motion, contrast and safe areas are checked.
- [ ] Loading, empty, offline, permission-denied, SDK-error and interruption states are designed.
- [ ] No high-frequency SDK update causes broad SwiftUI redraws.
- [ ] No expensive work occurs in View bodies or on the main actor unnecessarily.
- [ ] Layout is reviewed on multiple iPhone sizes and actual device screenshots.
- [ ] The user reviews and approves the real implementation, not just mockups.

## Sequencing decision — 2026-12-11

The product owner has now opened the device build, rejected the grayscale appearance and requested a Facebook-inspired blue-and-white direction. M06 design planning begins now. The Home screen is the first bounded visual prototype because its core navigation/library actions already have automated coverage. The full Live Jam visual rollout remains tied to M03–M05 functional proof so we do not style fake audio or sensing states.

M06 owns screen-by-screen visual design, product-owner screenshot approval, production hierarchy/spacing/typography/colour/motion, final VoiceOver focus/order review for real controls and multi-device visual QA. Earlier milestones still keep truthful states, safe areas, Dynamic Type and non-broken accessibility/navigation.


## Current visual direction — 2026-12-11

- User feedback: the grayscale app is visually unacceptable.
- Working reference: Facebook-inspired blue and white, interpreted as clean light surfaces, clear blue action emphasis, familiar iOS controls and strong hierarchy.
- The user did not request a social feed or Facebook feature set. No social features, logos, assets or copied trade dress are allowed.
- See [FACEBOOK-INSPIRED-VISUAL-DIRECTION.md](FACEBOOK-INSPIRED-VISUAL-DIRECTION.md) for central tokens and [M06-SCREEN-BY-SCREEN-PLAN.md](M06-SCREEN-BY-SCREEN-PLAN.md) for every screen.
- First implementation slice: Home only. Preserve HomeViewModel, AppCoordinator, JamSessionStore, LoopLibraryRepository, routes and all current accessibility identifiers.
- Review the actual native Home build before propagating the theme to other screens.


## Home prototype implementation update — 2026-12-11

The first blue-and-white Home prototype has been implemented:
- Shared dynamic brand tokens in LoopLabApp/Sources/Shared/LoopLabTheme.swift.
- Updated Home presentation in LoopLabApp/Sources/Features/Home/HomeView.swift.
- Existing navigation, local-library state ownership, session creation and saved-loop routing remain unchanged by design.
- Bitrise Build #201 is currently the first verification run for this source. Do not mark the Home visual gate complete until the test workflow, screenshot inspection and physical-device review pass.


### First Home accessibility result — Build #201

Build #201 found a real contrast defect in the Home supporting sentence. Six audit assertions failed across light/dark empty/populated Home states; the remaining UI tests passed. The body copy now uses the primary semantic label colour, and the compact blue brand mark is in place. All accessibility checks remain enabled. Rerun standard and compact iPhone suites before visual acceptance.


### Build #216 — Home contrast follow-up

The first correction removed the supporting-sentence audit finding. Build #216 then identified the empty-library sentence and populated-loop kit/duration metadata as remaining low-contrast nodes in light and dark appearances. All Home secondary-label uses have now been switched to the primary semantic text token while preserving native text styles, spacing, controls and state ownership. No accessibility test was relaxed. Full standard and compact rerun is required.
