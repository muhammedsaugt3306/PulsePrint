# Release and submission handoff

**Deadline: 27 December 2026, 11:59 PM Pacific / 28 December, 8:59 AM WAT.** Aim to publish hours earlier. [Official challenge](https://dev.to/challenges/presage-2026-12-09).

## Required (do not substitute with a status animation or synthetic data)

- [x] Public source repository (main) and build/setup guide.
- [x] Explicit consent, data-handling, telemetry, storage/sharing/deletion/AI disclosures.
- [x] One prepared [DEV entry](DEV-SUBMISSION-DRAFT.md), category Best Game or Interactive Experience.
- [ ] A genuine physical iPhone session showing at least one real Presage signal meaningfully controlling the music, with original audible output.
- [ ] Hosted, playable demo URL added to the DEV entry.
- [ ] Confirm the code and package linked in the post match the demonstrated build.
- [ ] Publish **one** DEV post from the official template with tag `presagechallenge`, before the deadline. Review eligibility (individual entry, 18+, new project for this round) and official rules.

A public installable app is optional for this contest; the functional app, public code, setup, demonstration and privacy explanation are mandatory. Judges can use [the setup instructions](../JUDGE-GUIDE.md) and their own valid credential for sensing. Do not publish a private credentialed IPA.

## Build gates

Library candidate: [#524](https://app.circleci.com/workflow/9e661518-7645-4808-8b49-fd0040cad7b6).
Sound candidate: [#525](https://app.circleci.com/workflow/ad29f5e6-1656-4ec0-883c-6d8fca9c922d).
Core green on both; iOS gate outstanding at preparation time.

Cumulative release candidate: [draft PR #3](https://github.com/muhammedsaugt3306/PulsePrint/pull/3) at `f99d6c9f6d1887e9dcca701835d5b7374402999c`, [CircleCI #526](https://app.circleci.com/workflow/4eeb0486-5aa8-4c82-9fbd-10144ea44baa). It preserves the selected starting feel on restart, applies a fresh snapshot after audio preparation, excludes blocked rate histories from the starting profile, and distinguishes a connected camera from useful live inputs. Draft PR has a clean merge tree with main's documentation. Final iOS and physical tests remain open.

- Both simulator sizes must be green before the candidate is promoted. Do not roll over current owner feedback into an old release claim.
- After the cumulative #526 exact-source Core and both iOS simulators pass, review draft PR #3, mark it ready and merge into main (ordinary merge; do not force-push or discard the updated docs). Record the merge SHA and confirm app/Core source still matches the green candidate. If any gate fails, fix the actual issue rather than overriding CI.
- CircleCI device packaging: choose the verified candidate or app-source-identical merged main, select Run Pipeline, set `run_validation=false`, `device_package=true`, `device_build_number=312` (or next unused higher number). The workflow publishes `LoopLab-M03-DeviceBootstrap-unsigned.ipa` and a manifest. Use CircleCI only. On the VPS, run the guarded promotion tool after the approved source passes both Core and iOS and the package job succeeds:

  `sudo python3 /srv/looplab/release-tools/promote_circleci.py --job <package-job-number> --validated-commit <full-green-source-sha>`

  It checks the CircleCI job, GitHub validation statuses, identical app/Core trees, archive/plist identity, embedded credentials, SHA-256 and monotonic build number; then atomically switches the permanent [IPA URL](https://kurtstechservices.xyz/loop/downloads/LoopLab-iOS.ipa) and [manifest](https://kurtstechservices.xyz/loop/downloads/LoopLab-iOS-manifest.txt) to the new verified build. Re-download and compare SHA-256. Keep the numbered archive for reproducibility; never give judges multiple competing download URLs. If CI fails or an older build finishes later, preserve the existing download.
- Physical owner test: listen to separate real sessions; audition touch Drums/Bass/Keys and test camera invalidation, restart, Mute/Solo, Finish, save/replay/export. Fix any serious blocking defect. If no new candidate is approved in time, record actual working behavior on Build 311 only if it genuinely meets the contest live-signal requirement, and describe only that demonstrated behavior. Do not imply the unvalidated refinements were demonstrated.

## Video storyboard (60–90 seconds)

1. **0–10 s:** Home → New Jam → select the actual kit/starting feel. Name and identify Loop Lab.
2. **10–25 s:** consent → enable camera → real input becomes available. Show the screen and stable physical framing; use a second phone to capture the iPhone if screen recording does not capture native audio.
3. **25–50 s:** keep the music audible. Show a valid signal changing a real instrument (pulse/drums, breathing/keys or abdomen/bass where supported by the demonstrated build). Show actual signal and applied pattern, not a scripted animation. Breathe normally; no pulse manipulation.
4. **50–65 s:** briefly demonstrate touch control and Mute/Solo; compare a distinctly different real session if both are available.
5. **65–90 s:** Finish, save and replay a named loop. Show the musical result and optionally export. End with the product/repository link.

Do not record API keys, account details, private files or another person's camera session without consent. Verify video playback and audible music in an incognito/public viewer before submitting.

## If the next chat is unavailable

Open this document and the DEV draft on GitHub. Check the two workflow links above. Use the judge guide to provision the appropriate private IPA. Record and upload the real demo, update the DEV draft links to the exact demonstrated build, then publish on DEV before the deadline. Do not publish placeholders for mandatory demo evidence. If the mandatory signal proof is unavailable, the entry is incomplete; do not fabricate it.
