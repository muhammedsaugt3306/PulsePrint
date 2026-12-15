# M05 physical gameplay proof — Build 304


## 2026-12-15 — Build 307 Live Jam gameplay rework

Physical owner feedback rejected the prior Live Jam presentation as too sequencer/debug-like: the 1–16 step counter moved too quickly, the three lane visualizations read as the same animation, audible output was not trustworthy, and the body-signal-to-music relationship was not obvious enough.

Exact app-source head ba23750fb9c49f83eac16df9a6f78c2064cad849 replaces that presentation with a signal-first performance surface:
- BODY → MUSIC is the primary sensing hierarchy;
- Pulse → Drums and Breath → Keys each show the real input state/value, current authored musical state and any truthful next-bar queued change;
- headline timing is Beat 1–4 rather than a fast Step 1–16 counter;
- Drums, Bass and Keys use distinct real-event visualizations, with Keys contour derived from actual MIDI notes;
- accepted body-driven changes produce a restrained lane/card reaction and an APPLIED move message; touch changes remain labeled as touch;
- audio startup now checks physical output route/volume and verifies the AVAudioEngine transport is actually advancing before the UI may claim Playing.

The exact head passed CircleCI run 5b7dbccd-7092-45bd-a389-1bca26c6ff03: LoopLabCore 21/21; iPhone 13 187 unit + 40 UI; iPhone 13 mini 187 unit + 40 UI = **475/475, zero failures**, with TEST SUCCEEDED on both device classes. A 44-pt pixel-rounding defect found during the first redesign regression was fixed by raising Live Jam Mute/Solo hit regions to 48 pt and rerunning the complete gate.

Unsigned ARM64 Release Build 307 was produced by package run 2e061c17-99b9-4768-8ae5-22266884e184. Public key-free IPA: https://livepersona.app/downloads/LoopLab-iOS-Build307-unsigned.ipa. SHA-256: 6e2ec563b88b9a17774be48f6d2112adfee55d37fedd784b3f3b843872c0b622. Inspection confirms AppIcon assets are present, the reusable SmartSpectra API-key field is empty and no Presage OAuth plist is bundled.

Build 307 remains a **physical gameplay/audio/sensing candidate**, not physical acceptance. The owner must verify audible groove output and the real camera → signal → queued musical move → visible/audible applied change on iPhone.

Status: **READY FOR PRODUCT-OWNER PHYSICAL TEST; NOT YET ACCEPTED.**
Date: 2026-12-14.

This packet closes the remaining M05 gap with one controlled iPhone test. Automated evidence is already green; this document is for physical listening and genuine SmartSpectra causality only.

## 2026-12-15 superseding candidate — Build 306

Build 306 supersedes Build 304 for the next owner-device physical pass. Exact app-source head 9105ecde4cf37d77f741aba3b7064bc2d8a92959 passed b3fd4739-0bde-4faa-9162-eb440ddf3498 with **475/475, zero failures**. Public key-free IPA: https://livepersona.app/downloads/LoopLab-iOS-Build306-unsigned.ipa, SHA-256 6af9c2744d5f6359b538befbf360ec916107b2a809d047972dec8753d2664fce.

The physical acceptance rules below remain unchanged. For live sensing, create a **private local** credentialed derivative from Build 306; never publish that derivative. Automated state text or camera connection alone is not proof—the owner must see a fresh real value and hear/see the corresponding authored musical change.


## Exact source and package

- Tested app-source commit: `875989d061dcec9eeb67513ac7e81df7c9ef2c11`.
- CircleCI validation run: `3806f3b6-3306-433d-b3fa-49f50ad14e75`.
- Automated result: LoopLabCore 21/21; iPhone 13 184 unit + 39 UI; iPhone 13 mini 184 unit + 39 UI; **467/467, zero failures**.
- CircleCI device-package run: `a994722d-edcf-42a2-a7d3-82015d25f3b4`.
- Device-package job: `9f20f57d-46e0-4478-ba69-75d40a24fcb6`.
- Build: **304**.
- Bundle: `com.looplab.ios`.
- Version: `0.1.0 (304)`.
- Minimum iOS: 17.0.
- Configuration: Release, ARM64, unsigned.
- IPA: https://livepersona.app/downloads/LoopLab-iOS-Build304-unsigned.ipa.
- SHA-256: `739118f9a4087096e4c92fd70bce4ef444ffdc3e18b431884fd62c2f80984b1e`.
- Manifest: `smartspectra_credential=not-embedded`; `presage_oauth_configuration=not-embedded`; `app_attest_environment=development`.
- Independent inspection confirmed an empty API-key field, no OAuth plist, no provisioning profile and no code signature. The public re-download matched the CI artifact byte-for-byte.

Build 304 is the current public package for touch-only/audio and visual review. It is not an OAuth-enabled sensing package. For Phase B, use a separate private locally signed OAuth/App Attest build from the same source commit after Presage registration; do not add the OAuth plist to this public IPA or upload it publicly.

## Legacy private API-key development fallback (not production proof)

The provisioner below is retained only for controlled development fallback. Do not use an API-key IPA as judge-facing OAuth/App Attest evidence. Production sensing proof must use the registered Presage OAuth configuration and App Attest.

Public provisioner:
`https://livepersona.app/downloads/LoopLab-provision-smartspectra.py`

Provisioner SHA-256:
`fea7ac33bd26bd3c7c7d07dd1436eb8c956ebb2b0b33c5fdd9c665ac8aa6b1f2`

The public provisioner is byte-for-byte identical to `tools/provision_smartspectra_ipa.py`. It was structurally tested against Build 172 with a dummy credential; the rewritten IPA remained a valid ZIP archive and the credential field was present. The dummy test IPA was deleted after validation.

Only if OAuth registration is not yet available and a private development fallback is explicitly needed, use a private computer that has the real SmartSpectra API key:

```powershell
python LoopLab-provision-smartspectra.py LoopLab-iOS-Build304-unsigned.ipa
```

The script prompts for the key without echoing it and creates:
`LoopLab-iOS-Build304-unsigned-SmartSpectra-local.ipa`

Re-sign/install that local output with Sideloadly or the normal private sideload tool. Never upload the credentialed IPA to LivePersona, GitHub, CircleCI artifacts or chat.

## Phase A — touch-only musical proof

This phase does not require SmartSpectra credentials. Re-sign/install public Build 304 and choose **Play without camera**.

### Drums

1. Start Afro Groove → Bounce.
2. Let the complete Drums + Bass + Keys groove play for at least two bars.
3. Tap **Light**. Listen through one full bar.
4. Tap **Steady**. Listen through one full bar.
5. Tap **Full**. Listen through one full bar.

Pass only if:
- Light, Steady and Full are clearly different percussion arrangements, not merely volume changes;
- exactly one Drums arrangement is active at a time;
- Bass and Keys stay synchronized;
- no click, doubled percussion, silence gap or transport jump occurs.

### Keys

1. Tap **Soft**. Listen through one full bar.
2. Tap **Open**. Listen through one full bar.
3. Tap **Lifted**. Listen through one full bar.
4. Repeat the sequence once while watching the Keys lane.

Pass only if:
- Soft is clearly sparser/more open than Open;
- Open sounds like the normal phrase;
- Lifted is clearly fuller/higher in contour;
- Drums and Bass do not change when only the Keys phrase changes;
- the visible Keys state and audible phrase agree;
- no click, doubled phrase, silence gap or timing drift occurs.

### Mute/Solo authority

1. Mute Keys, then switch Soft/Open/Lifted.
2. Confirm Keys stays muted even though the selected phrase changes.
3. Unmute Keys and confirm the selected phrase is the one heard.
4. Solo Drums, change Keys state, then leave Solo.
5. Confirm the selected Keys state appears correctly when the normal mix returns.

Pass only if sensing/touch arrangement state never overrides Mute/Solo.

## Phase B — genuine SmartSpectra causal proof

This phase requires a **private locally signed OAuth/App Attest build**, not public Build 304 and not an API-key derivative used as submission evidence. Build it from exact source commit `875989d061dcec9eeb67513ac7e81df7c9ef2c11` on a Mac with Xcode after Presage registers Bundle ID `com.looplab.ios` and the actual Apple Team ID, then downloads `PresageService-Info.plist`. Place the plist at `LoopLabApp/PresageService-Info.plist` in the private workspace (never Git), use the XcodeGen app target's App Attest entitlement with `APP_ATTEST_ENVIRONMENT=development` for the Presage sandbox, and sign with the matching Apple Developer team/profile. On the physical iPhone confirm `DCAppAttestService.shared.isSupported` is true before testing authentication and live signals.

### Camera startup and readiness

1. Start a new jam and choose a starting feel.
2. Enable camera sensing deliberately.
3. Verify the native camera permission flow is truthful.
4. Position face + upper chest until the app reaches actual valid readiness.
5. Continue to Live Jam.

Pass only if:
- camera does not start before explicit consent;
- the app does not call “Ready” merely because the SDK session is running;
- network/API connection state is separate from biometric warm-up;
- touch controls and music remain responsive while signals are warming up.

### Pulse → Drums

Observe a fresh pulse value in Live Inputs and wait for a real signal-driven state change.

Pass only if:
- the displayed pulse is a fresh real SDK value, not a fixture or zero placeholder;
- the change is one of Light/Steady/Full;
- the audible Drums pattern changes on the next bar boundary;
- the visible Drums state changes with the audible result;
- the song tempo itself does not jump to the heart-rate value.

### Breathing rate → Keys

Observe a fresh breathing-rate value in Live Inputs and wait for a real signal-driven state change.

Pass only if:
- the displayed value is fresh real SDK data;
- the change is one of Soft/Open/Lifted;
- the authored Keys phrase changes on the next bar boundary;
- Drums/Bass stay coherent and unchanged by the Keys-only transition;
- the UI message appears only after the change is accepted/applied or scheduled.

Do not force breathing or manipulate pulse for the demo. Natural changes are enough; if the signal does not naturally cross a state boundary during the test, record that fact rather than fabricating proof.

## Phase C — loss, retry and lifecycle

Test each scenario at least once:

1. Briefly move out of valid framing.
2. Restore valid framing.
3. Background the app, then return.
4. Cause or simulate an audio interruption if practical.
5. Disable/re-enable the relevant permission path if practical.
6. Finish the jam, save/replay it, and verify the camera does not restart.

Pass only if:
- the groove remains coherent during brief signal loss;
- stale/invalid samples do not trigger new musical claims;
- camera capture does not silently restart after backgrounding;
- retry/restart is explicit and bounded;
- saved-loop replay/remix/export never starts camera sensing;
- no duplicate SmartSpectra session, doubled audio engine or stale old-session event appears.

## Phase D — listening quality

Repeat touch-only Light/Steady/Full and Soft/Open/Lifted using:
- iPhone speaker;
- headphones or another stable audio route.

Listen for:
- loop-seam clicks;
- abrupt level jumps;
- doubled notes/hits at transitions;
- silence gaps;
- muddy mix or one lane masking the others;
- harsh synth/percussion timbre;
- noticeable drift after several loops.

Let Live Jam run long enough to observe heat/battery behavior. Do not call performance accepted from a short simulator run.

## Evidence to record

For the product-owner test, record only what was actually observed:

- iPhone model + iOS version.
- Whether the tested IPA was touch-only public Build 304 or the private OAuth/App Attest build from source commit `875989d`.
- Drums: Light / Steady / Full audible distinction — PASS/FAIL + one sentence.
- Keys: Soft / Open / Lifted audible distinction — PASS/FAIL + one sentence.
- Pulse → Drums real-signal causality — PASS/FAIL/NOT OBSERVED.
- Breath → Keys real-signal causality — PASS/FAIL/NOT OBSERVED.
- Mute/Solo authority — PASS/FAIL.
- Background/restart behavior — PASS/FAIL.
- Speaker/headphone transition quality — PASS/FAIL.
- Any click/gap/double-note/loop-seam defect — exact observation.
- Any visual/UI defect that makes the game difficult to understand — screenshot or concise description.

## Acceptance rule

M05 can be marked physically accepted only when the actual iPhone evidence shows that the user can both **see and hear** the causal loop:

**body signal → accepted input → named musical move → visible lane state → audible authored arrangement change**.

Automated tests, status text, fixture values or a camera-connected indicator alone do not satisfy this gate.
