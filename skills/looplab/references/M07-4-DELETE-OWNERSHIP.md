# Loop Lab — M07.4 local delete and library ownership

Status: **GREEN in automated iOS CI + normal-size destructive-state screenshot review.** Exact accepted head: **fa6b8ebbea16422c91947797707056ec51f51900**. CircleCI run: **2c6f52a1-ab2c-4a10-8484-d3643d1dd68d**.
Date: 2026-12-13.

## Objective

Give the user truthful ownership over locally saved loops by adding:
- delete one saved loop from its persisted Your Loop detail;
- delete all saved loops from Home;
- explicit destructive confirmation before either irreversible mutation;
- durable repository mutation before the UI claims success.

This slice does not add editing, remix, export, share, cloud sync or trash/recovery.

## Preflight

Rechecked before implementation:
- MILESTONE-07.md;
- LOCAL-PERSISTENCE-V1.md;
- M07-2-SAVE-LIBRARY.md;
- M07-3-DETERMINISTIC-REPLAY.md;
- SCREEN-01-HOME.md;
- SCREEN-05-YOUR-LOOP.md;
- UI-DESIGN-STANDARD.md;
- IMPECCABLE-NATIVE-IOS-REFERENCE.md;
- TWXSTARS-UIUX-RULES.md;
- UI-UX-QUALITY-GATE.md.

Current Apple SwiftUI/HIG guidance was also checked:
- irreversible data deletion uses a destructive ButtonRole;
- confirmationDialog is appropriate for explicit confirmation/cancel around destructive actions;
- destructive actions must not be styled as the normal primary action.

## Persistence ownership

LoopLibraryRepository gains:
- deleteLoop(id:);
- deleteAllLoops().

Read-only/default repositories reject both mutations instead of pretending success.

LocalLoopLibraryRepository delegates both operations to the isolated disk-store actor.

### Delete one

The store:
1. loads and validates the current V1 envelope;
2. removes only records matching the requested UUID;
3. writes the resulting envelope atomically.

Deleting an unknown UUID is idempotent and preserves all existing records.

### Delete all

The store writes a valid empty V1 envelope atomically.

There are currently no separate audio/media files or cloud objects attached to SavedLoopRecord, so library-v1.json is the only durable loop artifact in this slice.

## Coordinator ownership

### deleteSavedLoop

Allowed only when the matching savedLoop route is currently on top.

Before durable deletion:
- stop active replay for that same loop if necessary.

On repository failure:
- stay on the same saved-loop route;
- keep the record intact;
- return failure to the view;
- do not claim deletion.

On success:
- refresh the existing HomeViewModel from the same repository;
- remove the saved-loop route if it is still current;
- return Home to the refreshed library.

### deleteAllSavedLoops

Allowed only while Home is the active route stack.

On repository failure:
- keep current Home rows visible;
- return failure to Home.

On success:
- refresh Home from the same repository;
- the library becomes the truthful empty state.

## Home UI

When the library contains one or more loops:
- show one native ellipsis-circle Library options control in the Your loops heading;
- 44 x 44 minimum target;
- no permanent red Clear button in the main hierarchy.

Tapping Library options opens a native confirmation dialog:
- title: **Delete all loops?**
- destructive action: **Delete all loops**
- cancel action: **Cancel**
- message: **This removes every saved loop from this device. This can’t be undone.**

While deleting:
- replace the options control with a small native ProgressView;
- do not show fake percentages.

If deletion fails:
- keep all rows visible;
- show **Your loops couldn’t be deleted. Try again.**
- Library options remains available for retry.

After success:
- remove the options control because there is no library to clear;
- show the existing honest empty state.

## Saved Your Loop UI

The destructive action appears after the informational sections, not as the main playback action.

Use:
- native trash SF Symbol;
- ButtonRole.destructive;
- plain destructive styling;
- 44 pt minimum target;
- label **Delete Loop**.

Tapping it opens a native confirmation dialog:
- title: **Delete this loop?**
- destructive action: **Delete this loop**
- cancel action: **Cancel**
- message: **This removes the saved loop from this device. This can’t be undone.**

The blue playback action remains the only filled primary action.

If deletion fails:
- stay on the exact saved-loop detail;
- show **This loop couldn’t be deleted. Try again.**
- playback may be restarted explicitly after the failed deletion.

If deletion succeeds:
- return Home after repository success and Home refresh.

## Impeccable / visual rules

- No custom destructive modal.
- No oversized red filled button.
- No swipe-to-delete in this slice; explicit confirmation is easier to discover and audit across Dynamic Type.
- No trash icon on every Home row.
- No decorative warning card.
- No duplicated border boxes.
- Use native SF Symbols and native destructive role.
- Preserve open white/blue visual hierarchy.
- Delete must never compete visually with Play loop or New Jam.
- Confirmation copy must state permanence without alarmist language.

## Privacy and truth boundary

Deletion is local-only.
No account or server deletion is implied.
No cloud backup deletion is implied.
No hidden archive/trash is created.
No raw camera or physiological data is involved because M07 persistence does not store them.

## Acceptance

Repository:
- delete-one removes only the requested record across repository instances;
- deleting unknown UUID is idempotent;
- delete-all survives repository reopen as an honest empty library;
- read-only repositories reject delete-one/delete-all.

Coordinator:
- delete-one succeeds only for the current saved-loop route;
- success refreshes Home and returns Home;
- failure preserves route and record;
- delete-all is rejected away from Home;
- successful delete-all refreshes Home empty.

Fixtures:
- populated fixture supports deterministic delete-one/delete-all;
- delete-fail-once preserves the record on first failure and succeeds on retry.

UI:
- Home Library options has >=44 pt hit target;
- clear-all confirmation exposes destructive + cancel actions;
- Cancel preserves rows;
- confirm removes rows and exposes honest empty state;
- delete-one can be requested while replay is Playing;
- confirmed delete-one stops replay, removes the exact record and returns Home;
- delete failure stays on saved detail and exposes retryable error;
- retry can succeed;
- edit/remix/share/export remain absent;
- standard/compact AX3 light/dark gates remain green.

Production acceptance:
- exact-head CircleCI passes LoopLabCore plus full iPhone 13 and iPhone 13 mini suites;
- both xcresult bundles upload;
- normal-size destructive-action and confirmation screenshots receive visual review;
- physical-device review remains a later manual gate.
