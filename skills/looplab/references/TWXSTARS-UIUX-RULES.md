# TWXstars-derived UI/UX rules for Loop Lab

Status: Mandatory design and implementation reference.  
Source project: https://github.com/rahmon-tech/twxstars  
This is a transfer of tested engineering and UX principles, not a visual or source-code copy. Loop Lab is native Swift/SwiftUI; TWXstars is Flutter.

## Mandatory rule — read before every screen task

Before creating, redesigning or materially changing any Loop Lab screen, component, navigation flow, form, sheet, loading state or interaction:
1. Read repository AGENTS.md.
2. Read skills/looplab/SKILL.md.
3. Read UI-DESIGN-STANDARD.md and SCREEN-ARCHITECTURE.md.
4. Read TWXSTARS-ENGINEERING-REFERENCE.md and this document.
5. Inspect the current Loop Lab screen code, state owner, routes and tests.
6. Inspect the relevant TWXstars source files, phased UI/UX notes and tests listed below.
7. Check the relevant Apple Human Interface Guidelines and SwiftUI documentation.
8. Write down the user goal, state transitions, preserved behaviour and acceptance tests before coding.

This preflight is compulsory even if the change appears visually small. Do not rely on memory of a previous screen or a prior chat.

## TWXstars source material to consult

- App shell/navigation: https://github.com/rahmon-tech/twxstars/blob/main/TwXstars/lib/screens/influencer_home_screen.dart
- Feed continuity and cache: https://github.com/rahmon-tech/twxstars/blob/main/TwXstars/lib/screens/for_you_screen.dart
- Search debounce and stale requests: https://github.com/rahmon-tech/twxstars/blob/main/TwXstars/lib/screens/search_screen.dart
- Video resource ownership: https://github.com/rahmon-tech/twxstars/blob/main/TwXstars/lib/services/video_controller_cache.dart
- Image sizing/cache: https://github.com/rahmon-tech/twxstars/blob/main/TwXstars/lib/widgets/smart_image.dart
- UI phase 1: https://github.com/rahmon-tech/twxstars/blob/main/docs/flutter-ui-phase1.md
- UI phase 2: https://github.com/rahmon-tech/twxstars/blob/main/docs/flutter-ui-phase2.md
- UI phase 3: https://github.com/rahmon-tech/twxstars/blob/main/docs/flutter-ui-phase3.md
- Functional UX phase 4: https://github.com/rahmon-tech/twxstars/blob/main/docs/flutter-functional-ux-phase4.md
- Performance/cache cleanup: https://github.com/rahmon-tech/twxstars/blob/main/docs/cache-cleanup-and-performance.md
- Focused widget tests: https://github.com/rahmon-tech/twxstars/tree/main/TwXstars/test/ui
- Functional tests: https://github.com/rahmon-tech/twxstars/tree/main/TwXstars/test/functional

Read the specific relevant source and test, not just the document title. For a navigation screen, inspect its route/state tests. For a custom control, inspect its gesture/accessibility tests. For performance or media, inspect cache/resource lifecycle notes.

## Transferable rules

### 1. Preserve behaviour while improving presentation
- A visual redesign must not silently change callbacks, gestures, routes, selection state, refresh policy, playback state or business rules.
- Record the existing behaviour before changing layout.
- Keep presentation changes separate from service/model changes wherever practical.
- Any necessary behaviour change requires its own rationale and tests.
- A compile or screenshot is not proof that interactions still work.

### 2. Continuity-first states
- Distinguish first load, background refresh, empty, offline, unavailable and error states.
- Do not replace useful existing content with a spinner during quiet refresh.
- Preserve the user's position and context when returning from a child screen or interruption.
- Explicit refresh should be a user action unless there is a clear product reason.
- For Loop Lab, opening the local library or a saved loop must work without starting the camera or contacting Presage.

### 3. Stale asynchronous work must not overwrite current intent
- Use session/request generation identifiers.
- Cancel or invalidate old work when the user changes route, query, kit, jam or selection.
- Ignore late SDK, save, export and render completions from an obsolete session.
- Debounce frequent input where useful, but debounce is not a substitute for cancellation and stale-result protection.
- Test race conditions with controlled asynchronous test doubles.

### 4. Resource ownership and lifecycle are UX
- Expensive native resources have one explicit owner.
- Camera/SmartSpectra lifecycle must not be owned by a SwiftUI View.
- Audio engine/sequencer lifecycle must have one owner.
- Release camera on finish/cancel and on the agreed background transition; never silently resume camera.
- Dispose observers, tasks, subscriptions and timers deterministically.
- Bound buffers, caches, preloading and concurrent exports.
- Prefetch only when a user's next action makes the work likely to be needed.

### 5. Responsiveness and performance
- Keep View bodies cheap and stable.
- Keep high-frequency sensor samples out of broad observable state.
- Coalesce UI updates to meaningful changes.
- Do not do audio scheduling, camera processing, image encoding or heavy file work on the main actor.
- Load/prepare audio assets before playback.
- Bound caches and buffers and define eviction/cleanup policies.
- Measure CPU, memory, battery, thermal and frame pacing on a physical iPhone; never claim performance from source review alone.

### 6. Accessibility and interaction contracts
- Preserve gesture ownership; avoid nested gesture recognizers that compete.
- Make custom pads, tracks and transport controls discoverable to VoiceOver.
- Support Dynamic Type, safe areas, contrast and Reduce Motion.
- Use comfortable touch targets even when the visual control is compact.
- Do not communicate readiness or errors by colour alone.
- Every empty/error/loading state needs useful, concise guidance and a recovery action where possible.
- Test actual state changes and action paths, not just widget/view existence.

### 7. Deterministic testing
- Inject services and state providers so UI tests do not need a network or physical sensor.
- Use deterministic fixtures for layout and state tests; keep them clearly marked as test data.
- Use controlled async tasks to reproduce race conditions.
- Test navigation continuity, cancellation, stale completion, permission denial, offline states and repeated activation.
- Keep tests independent of remote fonts, images and APIs.
- Run focused tests and full relevant suite before calling a UI milestone complete.

## Native SwiftUI translation

Do not port Flutter widget/provider patterns literally. Apply the principles using:
- small SwiftUI views with explicit, narrow state dependencies;
- a single main-actor presentation model per appropriate screen/flow, not a global observable dumping ground;
- actors or dedicated services for non-UI state and asynchronous work;
- protocols and injected dependencies for SmartSpectra, audio, persistence and export;
- task cancellation and session-generation guards for obsolete work;
- stable identity and coalesced observable state where they reduce unnecessary updates;
- native NavigationStack, sheets, alerts, share sheet and system controls where appropriate;
- XCTest for core behaviour and UI tests for state/interaction contracts.

Use current Apple documentation and the pinned iOS deployment target to confirm APIs. Do not introduce architecture ceremony without a demonstrated need.

## Screen review record (required)
For every screen PR/commit, record:
- screen and user goal;
- references inspected (including relevant TWXstars source/docs/tests);
- behaviour/callbacks/routes preserved;
- states covered (loading, empty, offline, error, permission, interruption);
- accessibility checks;
- performance/resource ownership considerations;
- automated tests run and result;
- physical-device screenshots or observations;
- remaining defects.

## Rejection conditions
Reject a screen change if it looks like a generic AI-generated template; copies TWXstars styling instead of translating its engineering lessons; removes or changes a working action without approval; has fake loading/signal states or decorative data; loses state or accepts stale async updates; blocks the main actor or causes audio-thread work; has no accessibility semantics; is only reviewed in a static mockup; or claims device performance without device evidence.
