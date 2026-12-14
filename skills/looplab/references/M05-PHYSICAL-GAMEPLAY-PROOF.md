# M05 physical gameplay proof — Build 303

Status: **READY FOR PRODUCT-OWNER PHYSICAL TEST; NOT YET ACCEPTED.**
Date: 2026-12-14.

This packet closes the remaining M05 gap with one controlled iPhone test. Automated evidence is already green; this document is for physical listening and genuine SmartSpectra causality only.

## Exact source and package

- Tested app-source commit: `dc1bd4a10358dc9651b3fe1b416eefc1add7af6c`.
- CircleCI validation run: `d66a7e4e-e89b-4386-8a8f-200249d77e80`.
- Automated result: LoopLabCore 21/21; iPhone 13 171 unit + 39 UI; iPhone 13 mini 171 unit + 39 UI; **441/441, zero failures**.
- CircleCI device-package run: `97f4959b-f5d8-4c5b-8786-6f71b68b357c`.
- Device-package job: `9564cb8a-dc88-46c1-bc17-2a3b8c706b58`.
- Package commit: `0a6d0f9e1bda2f1be5fc8128ad1a9a9a54d84990` (build-number pipeline configuration only; app source unchanged).
- Build: **303**.
- Bundle: `com.looplab.ios`.
- Version: `0.1.0 (303)`.
- Minimum iOS: 17.0.
- Configuration: Release, ARM64, unsigned.
- IPA: `https://livepersona.app/downloads/LoopLab-iOS-Build303-unsigned.ipa`.
- SHA-256: `6bbf0dc7245b1167c82cc79c1796b6fcacfddf6a9859e5ebc94a8b28d0ba6e6b`.
- Manifest credential state: `smartspectra_credential=not-embedded`.

The public IPA was downloaded back from LivePersona and matched the CI/VPS SHA-256 byte-for-byte.

## Local SmartSpectra provisioning

Public provisioner:
`https://livepersona.app/downloads/LoopLab-provision-smartspectra.py`

Provisioner SHA-256:
`fea7ac33bd26bd3c7c7d07dd1436eb8c956ebb2b0b33c5fdd9c665ac8aa6b1f2`

The public provisioner is byte-for-byte identical to `tools/provision_smartspectra_ipa.py`. It was structurally tested against Build 172 with a dummy credential; the rewritten IPA remained a valid ZIP archive and the credential field was present. The dummy test IPA was deleted after validation.

On the private computer that has the real SmartSpectra API key:

```powershell
python LoopLab-provision-smartspectra.py LoopLab-iOS-Build303-unsigned.ipa
```

The script prompts for the key without echoing it and creates:
`LoopLab-iOS-Build303-unsigned-SmartSpectra-local.ipa`

Re-sign/install that local output with Sideloadly or the normal private sideload tool. Never upload the credentialed IPA to LivePersona, GitHub, CircleCI artifacts or chat.

## Phase A — touch-only musical proof

This phase does not require SmartSpectra credentials. Re-sign/install Build 303 and choose **Play without camera**.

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

This phase requires the privately provisioned IPA.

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
- Whether the tested IPA was touch-only Build 303 or the private credentialed Build 303 derivative.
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
