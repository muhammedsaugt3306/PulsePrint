# Milestone 07 — Finished loop, local library, editing and sharing

Status: **M07.0 through M07.6 are GREEN in automated CI.** M07.6 exact head `497b11855fa5790685a3c3ab20a08398adbd41d5` passed CircleCI run `e3c57c2b-8f4f-4d93-b692-526444595af1`: standard iPhone 13 150 app unit + 38 UI, compact iPhone 13 mini 150 app unit + 38 UI, all zero failures; LoopLabCore passed. Physical-device export playback/destination compatibility and any fresh manual screenshot review remain separate evidence gates.

## Objective
Make each Jam produce something the user can keep, replay, refine and share outside Loop Lab.

## M07.0 bridge — Finish into a truthful transient result

Before durable persistence, Live Jam may gain one narrow completion slice after M04.6 is green:
- Finish validates the exact current session/route and captures the actual active Composition before playback stops.
- The New Jam stack is replaced by a lightweight transient result route so Back cannot reveal/restart the finished Live Jam.
- The result shows only composition-derived facts and clearly states that it is **not saved yet**.
- No Save, Replay, Remix, Edit, Share or Export action is enabled until its real owner exists.
- The transient model stores no raw camera frames or raw physiological time series.

This bridge is intentionally designed so M07 persistence can later save the exact same composition rather than reconstructing a summary.

## M07.1 — versioned local persistence infrastructure

**Accepted infrastructure gate.** This slice followed the accepted M07.0 transient result bridge.

- Add SavedLoopRecord as the durable app-domain record containing the exact deterministic Composition and minimal metadata.
- Add a V1 persistence DTO/envelope rather than treating the live audio-domain model as a permanent file schema.
- Add a local repository backed by Application Support and an isolated disk-store actor.
- Keep existing UI fixtures/read-only repositories source-compatible through default write/full-record protocol implementations.
- Prove exact round-trip across repository instances, stable summary derivation, atomic upsert, schema rejection, corrupt-file truthfulness and the raw-camera/raw-physiology privacy boundary.
- Do not expose Save in UI or switch the normal app repository until this infrastructure gate is green.

Detailed contract: LOCAL-PERSISTENCE-V1.md.

Storage implementation commit: **810b9e0c6ca003e713b85baf5a285fd7f998d7a8**. Portable Swift 6.2.4 harness validation passed 10/10 persistence tests and a second warnings-as-errors run. The same storage code then passed inside the full iOS app suite on tested head **45ad6fc93fe86cb24aada208435a202f008e1e3a**: 105/105 app-unit tests on iPhone 13 and 105/105 on iPhone 13 mini, with the full 27/27 UI suite also green on each device. M07.1 infrastructure is accepted.

## M07.2 — real Save + persistent Home library

Accepted automated slice. Detailed contract: [M07-2-SAVE-LIBRARY.md](M07-2-SAVE-LIBRARY.md).

- Normal Debug and Release launches use LocalLoopLibraryRepository.applicationSupport(); deterministic repositories remain XCUITest-only and require an explicit fixture launch mode.
- Your Loop exposes one real Save mutation with Not saved, Saving, Saved and Failed/Retry states.
- The finished result UUID is reused as the saved loop UUID so retry/upsert cannot duplicate the same result.
- The saved record preserves the exact finished Composition, selected kit and original jam creation timestamp; the first default title is **Afro Groove Loop**.
- Save success is shown only after LoopLibraryRepository.save returns successfully.
- A successful Save refreshes the existing HomeViewModel from the same repository so Done returns to the new real saved row.
- Failed Save keeps the exact transient result available and exposes Retry.
- Done/discard is blocked while Saving.
- Replay, edit, remix, share, export, waveform and generated cover art remain unavailable.

Accepted: exact head **a7640569f1f8d85bc859ff4086ae4c10941385ad** passed Core 14/14 + iPhone 13 111 app/28 UI + iPhone 13 mini 111 app/28 UI = **292/292, 0 failures**. Both xcresult bundles uploaded. Normal-size unsaved/saved/error screenshots were visually reviewed on both device classes and accepted. Physical-device persistence/relaunch inspection remains open.

## M07.3 — deterministic saved-loop replay

Accepted automated slice. Detailed contract: [M07-3-DETERMINISTIC-REPLAY.md](M07-3-DETERMINISTIC-REPLAY.md).

- SavedLoopViewModel resolves the full SavedLoopRecord rather than summary-only metadata.
- SavedLoopReplayController prepares record.composition unchanged through the shared lazy audio owner.
- Opening the route remains audio-dormant; Play loop is the first operation allowed to create/start the engine.
- Playback states are Ready, Preparing, Playing, Paused, Interrupted and Failed with one truthful Play/Pause/Resume/Retry action.
- Back stops saved replay; background pauses active replay; audio interruption exposes a recoverable stopped state.
- Saved replay creates no JamSession and starts no camera/SmartSpectra work.
- The saved screen now shows real Duration, Created, Bars, Tempo and Meter; it no longer claims arrangement/playback are unavailable.
- Editing, remix, sharing, export and waveform remain unavailable.

Accepted: exact head **71e1323513e4c8827a76e0f748a7a3ebdf446374** passed Core 14/14 + iPhone 13 117 app/28 UI + iPhone 13 mini 117 app/28 UI = **304/304, 0 failures**. Both xcresult bundles uploaded. Play -> Pause -> Resume -> Back -> reopen passed on both devices; Your Loop AX3 light/dark passed on both; normal-size Ready/Playing screenshots were visually reviewed and accepted. Physical-device listening remains open.

## M07.4 — local delete and ownership controls

Accepted automated slice. Detailed contract: [M07-4-DELETE-OWNERSHIP.md](M07-4-DELETE-OWNERSHIP.md).

- LoopLibraryRepository owns delete-one/delete-all mutations; read-only repositories reject both.
- LocalLoopLibraryRepository removes records through the isolated disk store and atomically rewrites the V1 envelope.
- Saved-loop delete is valid only for the current saved-loop route and stops active replay before durable mutation.
- Successful delete-one refreshes Home then returns Home; failure preserves the exact route and record.
- Delete-all is valid only from Home and refreshes the same HomeViewModel after durable success.
- Home exposes one 44 pt Library options control only while loops exist; saved detail exposes one plain destructive Delete Loop action after informational content.
- Native confirmationDialog + destructive ButtonRole are used for irreversible confirmation/cancel; there is no custom warning modal or oversized red primary button.
- Failed delete keeps data visible and exposes retryable copy.
- Editing, remix, export and sharing remain unavailable.

Accepted: exact head **fa6b8ebbea16422c91947797707056ec51f51900** passed Core 14/14 + iPhone 13 127 app/31 UI + iPhone 13 mini 127 app/31 UI = **330/330, 0 failures**. Both xcresult bundles uploaded. Delete-one/delete-all persistence, route ownership, failure retry and AX3 passed; normal-size confirmation/failure screenshots were visually accepted on both device classes.

## M07.5 — deterministic Groove Feel remix

Accepted automated slice. Detailed contract: [M07-5-DETERMINISTIC-REMIX.md](M07-5-DETERMINISTIC-REMIX.md).

- LoopLabCore owns deterministic Lighter / Original / Fuller Groove Feel transforms.
- Keys/melody, signal automation, tempo and meter are preserved; Fuller adds only authored closed-hat/bass-root support and Lighter removes only supportive density.
- Original is exact and cannot be saved as a fake no-op remix.
- Remix uses a new stable UUID and never overwrites the source SavedLoopRecord.
- Saved Your Loop exposes one secondary Remix loop action; Remix uses three calm feel rows, real shared-audio preview and one filled Save Remix action after a real change.
- Selecting a new feel stops preview; leaving stops preview; saving stops preview and temporarily locks Back/selection/preview so the visible draft cannot diverge from the record being written.
- Save failure preserves the exact selected draft and exposes retry; success refreshes Home and replaces the Remix route with the new saved remix while preserving the source below it.
- Camera, SmartSpectra and JamSession remain dormant throughout Remix.
- Arbitrary step/note editing, sound swaps, export, waveform and share remain unavailable.

Accepted: exact head **ba9653b9413cfdb71fbd3d2352e9d58f83b8680f** passed Core 19/19 + iPhone 13 140 app/35 UI + iPhone 13 mini 140 app/35 UI = **369/369, 0 failures**. CircleCI run 86c675b1-c5cf-4ee8-b423-bd489e73c86b uploaded both xcresult bundles. Deterministic transforms, source preservation, preview Pause/Resume, Save Remix, failure retry, route continuity and AX3 light/dark passed. Normal-size Fuller, preview and save-error screenshots were visually accepted on both device classes. Physical-device remix listening remains open.

## M07.6 — local WAV export and native sharing

Accepted automated slice. Detailed contract: [M07-6-AUDIO-EXPORT-SHARE.md](M07-6-AUDIO-EXPORT-SHARE.md).

- Export only from the full SavedLoopRecord and its exact saved Composition.
- Reuse CompositionAudioRenderer, mix its three mono tracks to stereo and write 44.1 kHz / 16-bit PCM WAV through AVAudioFile in bounded chunks.
- Perform rendering/file I/O off the main actor; use a cancellable generation so stale output cannot be shared.
- Keep the WAV in an app-owned temporary export directory, not the durable library or cloud.
- Present the native iOS share sheet; clean the temporary file after completion or cancellation.
- Your Loop adds one plain-blue secondary Export audio action, concise preparing/error/retry states, and no decorative waveform or extra primary CTA.
- Export does not start AVAudioEngine, camera, SmartSpectra or JamSession.

Automated acceptance passed at exact head `497b118`: audio-file metadata/content tests, export-model cancellation/retry/cleanup tests, full standard + compact CircleCI regression, native share-sheet UI tests, and Your Loop AX3 light/dark all passed. The prior 43.99999999999994 pt export hit-target measurement was corrected to a deliberate 46 pt minimum before the clean rerun. Fresh manual screenshot inspection is not claimed from the embedded xcresult attachments. Physical iPhone playback and destination-app compatibility remain separate checks.

## Result experience
- Present the finished loop with a useful track/kit identity.
- Create a designed cover card from original local visual elements; do not rely on a network image or claim that decorative artwork is the music itself.
- Show a concise explanation of the arrangement and meaningful signal-driven changes.
- Provide replay, save, remix and share actions.

## Local persistence
- Save the deterministic composition: kit/version, tempo, meter, progression/pattern identifiers, event/automation data, user edits, signal-derived musical decisions and seed.
- Persist only the minimum metadata required to replay the loop.
- Do not persist raw camera frames or raw physiological time series by default.
- Use a versioned local storage format with migration tests.
- Provide delete-one and delete-all controls and clear confirmation.
- A saved loop must open without camera permission, SmartSpectra startup or network access.

## Editing and remix
- Support a small, approachable set of edits: change a pattern, add/remove selected sequencer steps, swap a sound within a track and adjust a few mix controls.
- Preserve the original when creating a remix.
- Keep all notes scale/chord safe unless the user explicitly enters an advanced mode (not required for V1).
- Save edits as a deterministic new composition.

## Audio export and sharing
- Render/export the finished loop locally using a format selected after quality and compatibility testing.
- Use the native iOS share sheet.
- Make the cover card available with the composition where practical.
- Handle low storage, export cancellation, share cancellation and file-write errors.
- Do not upload content to a Loop Lab server in V1.

## Acceptance criteria
- [ ] A completed Jam can be saved locally.
- [ ] Saved loops replay identically after app relaunch.
- [ ] Library opens while offline and without camera access.
- [ ] User edits and remixes are deterministic and preserve the original.
- [ ] Audio export is playable in common external players.
- [ ] Native sharing works and cancellation is harmless.
- [ ] Delete controls remove the correct local artifacts.
- [ ] Storage versioning and migration tests pass.
- [ ] No unnecessary raw sensor/camera data is stored.

## Out of scope
Accounts, cloud sync, public feed, social network, collaboration and remote storage.
