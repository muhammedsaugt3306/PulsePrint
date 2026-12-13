# Loop Lab — M07.5 deterministic groove remix

Status: **GREEN in automated iOS CI + normal-size screenshot review.** Exact accepted head: **ba9653b9413cfdb71fbd3d2352e9d58f83b8680f**. CircleCI run: **86c675b1-c5cf-4ee8-b423-bd489e73c86b**.
Date: 2026-12-13.

## Objective

Add the first approachable edit/remix capability without turning Loop Lab into a DAW or exposing arbitrary note editing before a safe musical owner exists.

A saved loop may create a new deterministic remix with one authored Groove Feel change:
- Lighter;
- Original;
- Fuller.

The original saved loop must remain unchanged and available.

## Required preflight

Rechecked before implementation:
- MILESTONE-07.md;
- M07-2-SAVE-LIBRARY.md;
- M07-3-DETERMINISTIC-REPLAY.md;
- M07-4-DELETE-OWNERSHIP.md;
- SCREEN-05-YOUR-LOOP.md;
- UI-DESIGN-STANDARD.md;
- IMPECCABLE-NATIVE-IOS-REFERENCE.md;
- TWXSTARS-UIUX-RULES.md;
- UI-UX-QUALITY-GATE.md;
- current AfroGrooveComposer authored vocabulary;
- current SavedLoopReplayController shared-audio lifecycle.

TWXstars engineering rules carried forward:
- only the current route/draft may publish or persist;
- failure keeps useful state visible and retryable;
- stale async work must not overwrite newer intent;
- mutation success is never claimed before the repository write succeeds.

Impeccable visual rules carried forward:
- one filled primary action;
- native SF Symbols;
- open spacing;
- semantic Dynamic Type;
- no dashboard chrome, decorative metric cards, gradient/glow/glass, fake waveform or disabled fake features.

## Music-domain ownership

### CompositionRemixer

Platform-independent LoopLabCore owner.

GrooveRemixFeel:
- lighter;
- original;
- fuller.

Original returns the exact source Composition.

Lighter:
- keeps every keys/melody event unchanged;
- keeps all automation unchanged;
- keeps kick, clap and open-hat/Spark percussion unchanged;
- thins only closed-hat support to authored steps 2, 6, 10 and 14;
- keeps one existing authored bass root anchor per bar.

Fuller:
- keeps every existing event;
- keeps every automation event unchanged;
- may add only closed-hat MIDI 42 on authored support steps 2, 3, 6, 7, 10, 11, 14 and 15 when missing;
- may add bass support at steps 6 and 14 using the existing authored root note for that bar;
- never invents melodic notes.

All transforms preserve:
- seed;
- bar count;
- tempo;
- meter;
- source melodic vocabulary;
- signal-derived automation.

The transform is deterministic and leaves the input Composition unchanged.

## Durable remix identity

SavedLoopRemixBuilder owns creation of the new saved record.

Rules:
- Original cannot be saved as a no-op remix.
- Remix ID must differ from source ID.
- Source record is never mutated or overwritten.
- New title appends " Remix" once.
- Selected kit is preserved.
- New createdAt and savedAt are assigned to the remix.
- The remixed Composition is stored as a normal SavedLoopRecord and can use the accepted replay/delete owners without special cases.

## Route ownership

AppRoute gains:
- remix(sourceLoopID, remixID).

AppCoordinator:
1. opens Remix only from the matching saved-loop route;
2. stops source replay before entering Remix;
3. creates one stable remixID for the draft route;
4. saves only from the exact matching Remix route;
5. rejects Original/no-op through SavedLoopRemixBuilder;
6. stops active preview before the durable save;
7. writes through LoopLibraryRepository.save;
8. refreshes the existing HomeViewModel after success;
9. replaces the Remix route with the newly saved loop route;
10. preserves the original saved-loop route below it so Back returns to the source.

A failed save leaves the exact Remix route and selected feel intact.

## RemixViewModel

Loads the full source SavedLoopRecord.

Owns:
- selected feel;
- source load state;
- deterministic draft Composition;
- transient preview record using the stable remixID.

Initial feel is Original.

Save is available only when the draft differs from Original.

Changing feel never writes to disk.

## Audio preview

Remix preview reuses the accepted SavedLoopReplayController and shared lazy audio owner.

The preview record contains the deterministic draft Composition and stable remixID.

Rules:
- opening Remix is audio-dormant;
- Preview remix explicitly prepares/plays the draft;
- Pause/Resume use the same prepared draft;
- selecting another feel stops current preview;
- Save stops preview before persistence;
- leaving Remix stops preview;
- background/interruption follows the accepted replay lifecycle;
- no camera, SmartSpectra or JamSession is created.

## UI contract

Saved Your Loop gains one secondary plain-blue action:
- Remix loop;
- native slider.horizontal.3 SF Symbol;
- minimum 44 pt target.

Playback remains the dominant filled action.
Delete remains visually separated at the bottom.

### Remix screen hierarchy

1. native navigation title **Remix**;
2. large heading **Remix this loop**;
3. source loop title;
4. shield/check copy **Your original stays saved.**;
5. **GROOVE FEEL**;
6. **PREVIEW**;
7. **SAVE**.

### Groove Feel

Three calm selectable rows:
- Lighter — More space between rhythm hits.
- Original — The saved groove exactly as it is.
- Fuller — Adds authored hat and bass support.

Selection uses:
- native checkmark.circle.fill;
- Loop Lab brand tint;
- no radio-card borders;
- no illustrations.

### Preview

Plain blue secondary control:
- Preview remix;
- Pause preview;
- Resume preview;
- Try preview again.

Preview is not a second filled primary CTA.

### Save

Original state:
- no Save Remix button;
- truthful copy: **Choose Lighter or Fuller to create a new remix.**

Modified state:
- one filled blue **Save Remix** action.

Saving:
- native ProgressView;
- label **Saving Remix…**;
- Back is hidden temporarily;
- feel choices and preview actions are disabled so the visible draft cannot diverge from the record being written.

Failure:
- exact draft remains selected;
- copy **This remix couldn't be saved. Try again.**
- primary label becomes **Try saving again**.

Success:
- new SavedLoopRecord is durable;
- Home refreshes;
- route becomes the newly saved Your Loop;
- Back returns to the preserved original.

## Truth boundary

M07.5 does not add:
- arbitrary note entry;
- per-step sequencer editing;
- sound replacement;
- mix sliders;
- export;
- native sharing;
- waveform;
- generated cover art.

Those require later bounded owners.

## Acceptance

LoopLabCore:
- Original is exact.
- Lighter preserves keys, automation and Spark/open-hat material.
- Fuller adds only authored hat/bass support vocabulary.
- transforms are deterministic;
- source Composition remains unchanged;
- all result events remain valid and deterministically sorted.

App unit:
- remix builder creates a new identity and preserves source;
- no-op Original is rejected;
- source-ID collision is rejected;
- title suffix does not stack;
- RemixViewModel loads exact source and derives deterministic drafts;
- missing/load-failure states are truthful/retryable;
- coordinator opens Remix only from matching source route;
- success saves second record, keeps original, refreshes Home and lands on new saved remix;
- failure keeps exact draft route;
- unchanged Original cannot persist;
- XCUITest fixture repositories preserve original and support save failure/retry.

UI:
- saved detail exposes Remix loop with minimum hit target;
- Remix starts with Original selected and no Save;
- selecting Fuller reveals Save Remix;
- Preview -> Pause -> Resume uses real audio state;
- Save Remix creates a new saved loop while original remains;
- save failure keeps selected feel and retries;
- edit/share remain absent;
- AX3 light/dark passes on exact iPhone 13 and iPhone 13 mini;
- normal-size Fuller ready, preview and save-error screenshots pass visual review.

Production acceptance:
- exact-head CircleCI passes LoopLabCore and complete standard/compact app/UI suites;
- both xcresult bundles upload;
- physical-device remix listening remains a separate audio-quality gate and is not inferred from simulator CI.

## Acceptance evidence

- LoopLabCore: **19/19**.
- iPhone 13: **140/140 app unit + 35/35 UI**.
- iPhone 13 mini: **140/140 app unit + 35/35 UI**.
- Total: **369/369, 0 failures**.
- Exact head: **ba9653b9413cfdb71fbd3d2352e9d58f83b8680f**.
- CircleCI run: **86c675b1-c5cf-4ee8-b423-bd489e73c86b**; both standard and compact xcresult bundles uploaded.
- Original-preserving deterministic remix, Fuller preview, Pause/Resume, save failure/retry, new record identity, Home refresh and source-route continuity passed.
- Remix AX3 light/dark passed on both iPhone 13 and iPhone 13 mini.
- Normal-size Fuller selection, active preview and save-error screenshots were visually reviewed on both devices. The selected row, plain secondary preview, single filled Save Remix action, spacing and typography passed the Loop Lab/Impeccable/TWXstars gate.
- Physical-device remix listening remains open.
