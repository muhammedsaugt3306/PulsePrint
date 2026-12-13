# Loop Lab — Local persistence V1

Status: **M07.1 non-UI infrastructure GREEN in automated CI.** Storage implementation 810b9e0c6ca003e713b85baf5a285fd7f998d7a8 is contained unchanged in accepted head 45ad6fc93fe86cb24aada208435a202f008e1e3a. CircleCI passed the full app suite on exact iPhone 13 + iPhone 13 mini. No Save UI or production repository switch is included yet.

## Persistence validation — GREEN

Because Bitrise rejected new builds with the workspace plan resource-limit message, the persistence-only source was copied into an isolated Swift package harness on the project VPS and compiled with the official Swift 6.2 Docker image.

Evidence:
- Swift 6.2.4, x86_64 Linux.
- The harness compiles the real LoopLabCore sources plus the real SavedLoopRecord, LoopLibraryRepository, LocalLoopLibraryRepository, LoopSummary and JamSession source files.
- All **10/10 LocalLoopLibraryRepositoryTests passed**.
- A second run with `-Xswiftc -warnings-as-errors` also compiled and passed **10/10**.
- This portable evidence remains valuable for Swift 6 syntax/concurrency and persistence semantics.
- CircleCI acceptance head **45ad6fc93fe86cb24aada208435a202f008e1e3a** then passed the same production persistence source inside the complete iOS app suite: **105/105 app tests + 27/27 UI** on iPhone 13 and **105/105 app tests + 27/27 UI** on iPhone 13 mini, plus LoopLabCore 14/14.
- Both exact simulator result bundles were uploaded successfully.
Date: 2026-12-12.

## Objective

Introduce the durable local storage owner that can later back the real **Save** action without changing the transient M07.0 Finish contract.

This slice is deliberately storage-only:
- no Save button yet;
- no production repository switch yet;
- no replay/edit/share behavior yet;
- no camera or SmartSpectra lifecycle changes.

## Ownership

SavedLoopRecord is the app-domain durable loop model:
- stable loop UUID;
- user-facing title;
- selected SoundKit;
- exact deterministic Composition;
- original jam creation timestamp;
- save timestamp.

LoopSummary remains a derived Home/list representation. It is never the source from which a Composition is reconstructed.

LocalLoopLibraryRepository is the app-facing repository. Its disk I/O is delegated to a private actor so synchronous file operations do not become UI state ownership.

## Disk schema

The first file format is an explicit versioned JSON envelope:
- file: Application Support/LoopLab/Library/library-v1.json;
- envelope schemaVersion = 1;
- each loop stores a stable sound-kit identifier, not a localized display label;
- Composition is persisted through a V1 DTO rather than making the live domain type itself the long-term disk schema;
- event and automation arrays use their existing Codable value types;
- Date values use milliseconds since 1970;
- writes use atomic replacement.

The live Composition gains only a public initializer so a validated DTO can reconstruct an exact deterministic composition. Composition itself remains outside the disk-schema contract.

## Validation and failure rules

Loading V1 rejects:
- unsupported future schema versions;
- unknown SoundKit persistence identifiers;
- invalid bar/meter/tempo values;
- events outside composition bar/step bounds;
- MIDI note/velocity values outside 0...127;
- non-positive event durations;
- automation values outside finite 0...1.

Missing storage is an honest empty library. Malformed JSON surfaces a load error; it is never silently replaced with an empty library. Saving the same UUID is an upsert, not a duplicate.

## Privacy boundary

V1 stores only musical replay data and minimal metadata. It has no fields for camera frames, images, raw pulse samples, raw breathing samples or physiological time series.

Signal-derived musical decisions may be represented only through the resulting deterministic Composition/automation required for replay.

## Acceptance for M07.1

- missing file loads an empty library;
- save + new repository instance reloads the exact SavedLoopRecord;
- reloaded Composition equals the saved Composition;
- summary lookup is derived from the saved record;
- duplicate UUID save replaces rather than duplicates;
- recent loops sort newest-first;
- future schema is rejected;
- corrupt JSON fails truthfully;
- persisted JSON contains composition/events/automation but no raw camera or physiological-series fields;
- existing read-only fixtures remain source-compatible through default protocol implementations.

## Upgrade path

After this infrastructure gate is green:
1. wire LocalLoopLibraryRepository as the normal app repository while keeping deterministic XCUITest fixtures isolated;
2. add a real Save action to the transient Your Loop result;
3. on successful save, refresh Home from the same repository and show a truthful saved state;
4. then add deterministic replay from SavedLoopRecord, followed by delete/migration/edit/export/share slices.

No durable action should be surfaced before its owner passes its focused tests.
