# Loop Lab — M07.2 Save and persistent library flow

Status: **GREEN in automated iOS CI + normal-size screenshot review.** Exact accepted head: **a7640569f1f8d85bc859ff4086ae4c10941385ad**. CircleCI run: **0b39357e-e934-4143-91fc-1ceb96e9c041**.
Date: 2026-12-12.

## Objective

Turn the accepted transient **Your Loop** result into a real local-library item without expanding into replay, editing, remix, export or sharing.

The user must be able to finish a real jam, save the exact Composition that played, see truthful save progress/failure/success, return Home, and immediately see the saved loop from the same repository.

## Preflight references

Required Loop Lab references rechecked before implementation:
- UI-DESIGN-STANDARD.md;
- IMPECCABLE-NATIVE-IOS-REFERENCE.md;
- TWXSTARS-UIUX-RULES.md;
- UI-UX-QUALITY-GATE.md;
- MILESTONE-07.md;
- FINISH-RESULT-FLOW.md;
- LOCAL-PERSISTENCE-V1.md;
- SCREEN-01-HOME.md;
- SCREEN-05-YOUR-LOOP.md;
- M06-SCREEN-BY-SCREEN-PLAN.md;
- FACEBOOK-INSPIRED-VISUAL-DIRECTION.md.

TWXstars references rechecked:
- docs/flutter-functional-ux-phase4.md — only current request generations may publish state; failures expose caller-owned retry;
- docs/flutter-explore-filter-recovery-phase8.md — stale completions must not overwrite current intent and useful cached/current state remains visible;
- docs/flutter-ui-phase2.md — loading/empty/error/retry are distinct, labelled states and accessible targets remain usable at large text sizes.

No TWXstars Flutter styling or components are copied.

## Ownership

### AppCoordinator
Owns the Save mutation because it already owns the finished-result route and the shared local-library repository.

It:
1. validates that the requested result is still the top route;
2. asks JamResultStore to enter Saving only from Not saved or Failed;
3. creates one SavedLoopRecord from the exact FinishedJamSnapshot;
4. writes through LoopLibraryRepository.save;
5. marks the current result Saved only after the repository write succeeds;
6. refreshes the existing HomeViewModel from the same repository;
7. marks failure without discarding the result when the write fails.

### JamResultStore
Owns result-local save presentation state:
- notSaved;
- saving;
- saved(loopID);
- failed.

Saving cannot be entered twice concurrently. Saved cannot be saved again. Discard is blocked while the exact result is Saving.

### LocalLoopLibraryRepository
Remains the durable owner accepted in M07.1. Normal Debug and Release launches use Application Support/LoopLab/Library/library-v1.json.

XCUITest repositories are used only when the app is launched with an explicit LOOPLAB_UI_TEST_MODE fixture. A normal Debug launch must never silently use the empty/read-only test repository.

### HomeViewModel
Remains the single Home-library presentation model. A successful Save calls its explicit refresh path. It preserves the existing request-generation protection and last-good-content behavior.

## Saved record identity

The finished result ID becomes the saved loop ID for this first save slice.

This makes retry/upsert deterministic and prevents duplicate records for the same finished result.

Default title:
- Afro Groove -> **Afro Groove Loop**.

The title is app-owned metadata for this first slice; rename/editing remains later M07 work.

Saved fields remain:
- stable UUID;
- title;
- selected SoundKit;
- exact deterministic Composition;
- original jam creation timestamp;
- save timestamp.

No camera frame, image, raw pulse sample, raw breathing sample or physiological time series is added.

## UI contract — transient Your Loop

The screen keeps the accepted result hierarchy:
1. Here’s your loop;
2. selected kit;
3. save state;
4. real Duration / Bars / Tempo / Meter;
5. real opening-bar Drums / Bass / Keys pattern;
6. one prominent bottom action.

Save-state presentation:

### Not saved
- status: **Not saved yet**;
- message: **Save this loop to keep it in your library.**
- primary action: **Save to Library** with native bookmark SF Symbol;
- secondary plain action: **Not now**.

### Saving
- status: **Saving…**;
- message: **Keeping the exact loop you just made.**
- primary surface shows a native progress indicator and Saving label;
- leaving/discard is unavailable while the mutation is in flight;
- no fake percentage or timer.

### Saved
- status: **Saved to your library**;
- message: **You’ll find it on Home.**
- native checkmark-circle symbol supports, but does not replace, the text state;
- the only primary action becomes **Done**.

### Failed
- status: **Couldn’t save**;
- message: **Your loop is still here. Try again.**
- primary action: **Try again**;
- secondary action: **Not now**;
- the exact transient result remains intact.

## Impeccable / visual rules

- Keep one filled blue primary action at a time.
- Use SF Symbols only; no custom decorative save artwork.
- No success confetti, gradients, glow, glass, nested cards or generic dashboard badges.
- Status uses a compact symbol/progress treatment and open spacing, not a bordered status card.
- Use semantic Dynamic Type styles and the shared Loop Lab blue/white tokens.
- Button labels are centered and visually compact while retaining a minimum 44 x 44 pt hit target.
- The Save control uses the established restrained rounded-rectangle language.
- Do not add a save sound. Save completion is a state transition, not a musical event; additional haptics/sound require physical-device review before adoption.

## Truth boundary

This slice does **not** expose:
- replay;
- edit;
- remix;
- share;
- export;
- generated cover art;
- waveform;
- cloud sync;
- account state;
- fake save success.

Saved-loop detail remains the existing metadata-only route until deterministic replay is implemented in a later M07 slice.

## Acceptance

Unit:
- successful Save writes one SavedLoopRecord containing the exact finished Composition;
- saved loop ID equals the result ID;
- retry after a failed write saves exactly one record;
- duplicate Save after success is rejected;
- Done cannot discard a result while Saving;
- Home refreshes from the same repository after success;
- XCUITest fixture detection is explicit rather than the default Debug repository.

UI:
- Not saved -> Save to Library -> Saved to your library -> Done -> Home saved row;
- failed write remains on Your Loop and exposes Try again;
- retry succeeds without changing the result;
- replay/edit/remix/share remain absent;
- Save, retry, Done and Not now meet minimum hit targets;
- standard + compact light/dark/AX3 accessibility gates remain green;
- screenshots are captured for unsaved, saved and save-error states.

Production acceptance:
- CircleCI exact-head run passes LoopLabCore plus complete iPhone 13 and iPhone 13 mini suites;
- both xcresult bundles upload;
- physical-device persistence/relaunch inspection remains a later manual gate and is not inferred from simulator CI.

## Acceptance evidence

- LoopLabCore: **14/14**.
- iPhone 13: **111/111 app unit + 28/28 UI**.
- iPhone 13 mini: **111/111 app unit + 28/28 UI**.
- Total: **292/292, 0 failures**.
- Save success -> persistent Home row passed on both devices.
- Save failure -> retry -> success passed on both devices.
- Your Loop AX3 light/dark audits passed on both devices.
- Both xcresult bundles uploaded successfully.
- Normal-size screenshots for Not saved, Saved and Failed were inspected on both standard and compact devices; spacing, iconography, button hierarchy and visual restraint passed the Impeccable/TWXstars review.
- No save-completion sound or haptic was added; that remains intentionally deferred to physical-device quality review.
- Physical-device persistence across app relaunch remains a separate manual gate.
