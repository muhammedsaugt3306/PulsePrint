# Milestone 07 — Finished loop, local library, editing and sharing

Status: **M07.0 implemented but final CI acceptance is blocked by the Bitrise workspace resource cap.** Exact current Finish/result candidate: a5162cae2b93db925fcb8c1b5ad596ad19449314. M07.1 versioned storage may proceed only as non-UI infrastructure; Save/replay/edit/export/share remain disabled until their owners pass CI.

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

This is the next bounded slice after the M07.0 transient result gate is accepted.

- Add SavedLoopRecord as the durable app-domain record containing the exact deterministic Composition and minimal metadata.
- Add a V1 persistence DTO/envelope rather than treating the live audio-domain model as a permanent file schema.
- Add a local repository backed by Application Support and an isolated disk-store actor.
- Keep existing UI fixtures/read-only repositories source-compatible through default write/full-record protocol implementations.
- Prove exact round-trip across repository instances, stable summary derivation, atomic upsert, schema rejection, corrupt-file truthfulness and the raw-camera/raw-physiology privacy boundary.
- Do not expose Save in UI or switch the normal app repository until this infrastructure gate is green.

Detailed contract: LOCAL-PERSISTENCE-V1.md.

Current candidate commit: **810b9e0c6ca003e713b85baf5a285fd7f998d7a8**. Portable Swift 6.2.4 harness validation passed 10/10 persistence tests and a second warnings-as-errors run. Bitrise still rejects new iOS builds because the workspace has reached its plan resource limit, so this is not yet an accepted iOS milestone.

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
