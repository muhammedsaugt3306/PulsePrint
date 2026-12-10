# Screen 03 — Camera Consent / Position & Readiness

Status: **Grayscale functional implementation in progress.**  
Date: 2026-12-10.  
Milestone: M02 — Native iOS foundation.

## User goal

Understand why Loop Lab needs the front camera, know how to position face and upper chest, and see an honest readiness state before Live Jam.

## M02 truth boundary

This screen does **not** implement camera capture or SmartSpectra.

- Production camera state is **Not started**.
- Production sensing state is **Not connected**.
- Production Continue is disabled.
- There is no AVFoundation camera request, preview, scan animation, invented quality score, physiological metric or SmartSpectra initialization in M02.
- NSCameraUsageDescription is not added merely to make a shell appear functional.
- Real permission, camera ownership, SDK authentication, validation and physical-device proof are M03 work.
- A DEBUG-only XCUITest fixture may inject readiness for route testing. The UI must visibly label that state as a test fixture and explicitly state that no camera or SmartSpectra session is running.

## Layout contract

1. Native navigation title: **Camera Consent & Positioning**.
2. Page heading: **Before camera sensing starts**.
3. Plain-language explanation of why the front camera will be used.
4. Explicit statement: **Camera access has not started.**
5. Selected Sound Kit remains visible from the same JamSession.
6. Position guidance:
   - Face and upper chest in frame.
   - Keep the phone steady.
   - Use even light when possible.
7. Current status:
   - Camera access.
   - Sensing readiness.
8. Full-width safe-area-aware Continue action.
9. Content scrolls under large Dynamic Type while the primary action remains in a fixed bottom safe-area inset.

## State ownership

- JamSessionStore remains the only owner of current jam identity and selected kit.
- ReadinessStore owns only the M02 presentation readiness state; it does not own a camera or SDK.
- AppCoordinator owns navigation and accepts Continue only for the current session, while the readiness route is topmost and readiness is eligible.
- Production initializes ReadinessStore with integration-pending.
- The only ready-fixture injection path is DEBUG UITestDependencies.
- Repeated Continue cannot append duplicate Live Jam routes.
- A stale readiness route cannot advance another session.

## Production state

Camera access: **Not started**.  
Sensing readiness: **Not connected**.

The screen explains that sensing is not connected in this build. Continue is disabled. This is intentionally incomplete rather than simulated.

## DEBUG test-only state

LOOPLAB_UI_TEST_MODE=readiness-ready injects the explicit ready fixture.

The screen must display:

**UI TEST FIXTURE — readiness is injected only for navigation testing. No camera or SmartSpectra session is running.**

Continue becomes enabled only so XCUITest can prove the same-session route into the Live Jam shell. The destination remains a truthful M02 placeholder and must not show fake audio, signals or playhead activity.

## Accessibility

- System text styles and Dynamic Type.
- Semantic system colours with the same accessible secondary-text treatment already proven on Home and Sound Kit.
- Native Button for Continue with at least a 44 × 44 pt accessible region.
- Fixed bottom action must not obscure scroll content.
- Headings expose header traits.
- Apple accessibility audit must pass on standard iPhone 13 and compact iPhone 13 mini, including AX3.

## Acceptance tests

### Unit

- Production readiness cannot advance to Live Jam.
- Explicit DEBUG-ready state can advance the current session once.
- Repeated or stale route actions are rejected by route/session guards.
- Normal UI-test mode maps to integration-pending.
- readiness-ready maps only to the explicit ready fixture.

### UI

- Sound Kit Continue opens Camera Consent & Positioning with the same selected kit.
- Production screen shows camera not started, sensing not connected and disabled Continue.
- Production screen never displays the UI-test fixture notice.
- DEBUG ready fixture is visibly labeled and can navigate to the truthful Live Jam shell.
- AX3 layout keeps the bottom action measurable and content scrollable.
- Apple accessibility audit passes on standard and compact simulators.
- Screenshots are exported for production pending and AX3 states.

## Explicitly out of scope

- iOS camera permission prompt.
- AVFoundation session ownership.
- SmartSpectra authentication, validation or live measurements.
- Camera preview.
- Real ready/not-ready detection.
- Lighting/face/chest validation.
- Permission-denied Settings recovery.
- Background/interruption camera teardown.
- Live audio, signals, playhead or musical output.

Those are introduced only when their real owners exist in M03/M04.
