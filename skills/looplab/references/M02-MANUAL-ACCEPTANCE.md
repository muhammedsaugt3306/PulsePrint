# M02 manual acceptance packet

Status: **Ready for product-owner visual review. Automated simulator acceptance is green on Build #130, and Build #136 verifies the dual-device private screenshot export. Physical-iPhone VoiceOver and physical-iPhone smoke review remain pending.**

## Purpose

This document closes the manual portion of M02 without confusing automated simulator evidence with physical-device evidence. Final visual styling is still deferred; this review is for hierarchy, truthful states, readability, navigation, accessibility and native iOS behavior.

## Automated baseline

- Build #130: SUCCESS.
- Exact source/test commit: `3b4d429b341c0f57ce4733c907dd08ea9428b2d0`.
- LoopLabCore: 14/14.
- Standard iPhone 13: app unit 27/27; UI 22/22.
- Compact iPhone 13 mini: app unit 27/27; UI 22/22.
- Total: 112/112 successful executions.
- Bitrise cost: 0 credits.
- PR #1 remains draft/unmerged.
- M03 has not started.

## Screenshot evidence rule

Product-owner screenshot approval must use artifacts from the same source/test commit that passed both simulator sizes.

Build #136 closes the artifact-export limitation. It reran the same app/test baseline successfully and preserves both result bundles separately. The private artifact list contains device-prefixed standard and compact screenshot sets plus separate manifests. Use Build #136 for product-owner visual review.

## Visual review matrix

When the dual-device artifact build is available, review the same screen/state on **standard iPhone 13** and **compact iPhone 13 mini**.

### Home / My Loops

Approve when:
- Loop Lab identity and Settings entry are quiet and native.
- New Jam is the obvious primary action.
- Empty state is understandable without fake content.
- Populated/error/recovered fixture states have stable hierarchy.
- No element is clipped at AX3.
- The page still reads as a grayscale functional shell, not a final decorative design.

Required artifact states:
- empty library;
- populated library;
- local read error;
- recovered library;
- AX3 accessibility viewport.

### Sound Kit

Approve when:
- Afro Groove selection is unmistakable.
- Selected/restored states are visually consistent.
- Continue is clearly associated with the current selection.
- Text remains readable and controls remain reachable at AX3.
- No fake preview/audio behavior is shown.

Required artifact states:
- selected;
- restored after Back;
- AX3 accessibility viewport.

### Camera Consent / Readiness

Approve when:
- The screen clearly explains why the camera will be needed.
- Production truth is explicit: camera Not started; sensing Not connected.
- Continue is disabled in production.
- No fake camera preview, scan animation, health metric or readiness score appears.
- Introduction and positioning guidance remain readable in light/dark AX3.
- Fixed Continue footer does not cover scroll content.

Required artifact states:
- AX3 light;
- AX3 dark;
- positioning viewport light;
- positioning viewport dark;
- integration-pending production state.

### Live Jam

Approve when:
- It is unmistakably a placeholder shell in M02.
- Selected Sound Kit continuity is visible.
- Audio engine and camera sensing say Not connected.
- There are no fake transport controls, waveform, BPM, physiological values or implied playback.
- Light/dark AX3 hierarchy is readable.

Required artifact states:
- AX3 light;
- AX3 dark.

### Your Loop

Approve when:
- Saved loop identity is primary and metadata is secondary.
- Arrangement/playback/camera limitations are truthful.
- Opening a saved loop does not imply camera use.
- Error/retry state does not fabricate metadata.
- Light/dark AX3 hierarchy is readable.

Required artifact states:
- AX3 light;
- AX3 dark;
- saved metadata;
- load error.

### Control Guide and Settings & Privacy

These supporting destinations do not currently have a dedicated Build #130 named-screenshot artifact. Review them on the physical iPhone during the smoke pass:
- native navigation/back behavior;
- readable hierarchy;
- no broken controls;
- no camera/audio side effects;
- VoiceOver focus order.

## VoiceOver physical-iPhone gate

Use an iPhone with VoiceOver enabled. Do not substitute simulator accessibility audit results for this gate.

Verify:
1. Launch Home. The first meaningful focus is understandable and the page name/context is clear.
2. Swipe through Home in visual order. New Jam, saved-loop rows if present, Control Guide and Settings have useful labels.
3. Activate New Jam. Sound Kit announces Afro Groove and its selected state; Continue is discoverable and not ambiguously labelled.
4. Enter Readiness. Headings, explanatory text, current statuses and disabled Continue are announced in a sensible order.
5. Confirm disabled Continue is announced as disabled.
6. Navigate Back and forward again. Focus does not become trapped or jump to an unrelated hidden element.
7. Open Control Guide and Settings & Privacy from Home and verify native Back navigation and sensible focus order.
8. With larger text enabled, repeat the critical Home → Sound Kit → Readiness path and confirm focus follows visible content rather than clipped/offscreen nodes.

Record:
- device model;
- iOS version;
- VoiceOver issues found;
- focus-order issues found;
- result: PASS or CHANGES REQUIRED.

## Physical-iPhone M02 smoke gate

Production M02 must remain truthful. On a physical iPhone:

1. Cold-launch Loop Lab to Home.
2. Confirm no camera permission prompt appears on launch or Home.
3. Open Settings & Privacy; return to Home.
4. Open Control Guide; return to Home.
5. Tap New Jam.
6. Confirm Afro Groove is selected and Continue works to Readiness.
7. On Readiness, confirm camera is Not started, sensing is Not connected, and production Continue is disabled.
8. Confirm entering Readiness does **not** request camera permission, start a camera preview, start SmartSpectra or play audio.
9. Navigate Back to Sound Kit and forward again; selected-kit continuity remains intact.
10. Background the app and return; the shell remains stable and does not invent a live camera/audio state.

Record:
- device model;
- iOS version;
- launch/navigation issues;
- background/resume issues;
- unexpected permission prompts;
- result: PASS or CHANGES REQUIRED.

## M02 close rule

M02 may close only when all three are recorded:
- [ ] Product-owner screenshot approval from current dual-device artifacts.
- [ ] Physical-iPhone VoiceOver spoken-navigation/focus-order PASS.
- [ ] Physical-iPhone smoke PASS.

After those three pass, update this file, MILESTONE-02.md, PROJECT-STATUS.md and PR #1. Only then may PR #1 be considered for merge and M03 begin.

## Build #136 artifact-review baseline

- Build URL: https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/f17cf6c0-b399-4ace-83b0-33062107770c
- Commit: `762653748ba85509281b6ae6170c8c3bcf9ed57b`.
- Tests: 112/112 passed.
- Artifacts are private and must remain private.
- Standard screenshot names begin `standard-iphone13--`.
- Compact screenshot names begin `compact-iphone13mini--`.
- Separate manifests are present for both device sets.
- Build #135's compact launch/termination failure did not reproduce on #136.
