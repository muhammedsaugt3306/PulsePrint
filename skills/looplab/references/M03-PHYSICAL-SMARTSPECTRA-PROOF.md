# M03 physical iPhone SmartSpectra proof packet

Status: **Required before M03 acceptance.** This packet is for the real-device proof run only. Simulator fixtures, prerecorded traces and synthetic values are not acceptable evidence.

## 2026-12-14 physical Build 304 findings and correction

Owner-device testing found three concrete issues in the first private API-key run:
- the installed app had no branded application icon;
- after camera startup the fixed footer still showed Play without camera while Start Live Jam remained hidden until SDK validation became exactly .ok, making a genuinely connected session look disconnected;
- the user did not reach the core Live Jam experience during the first test and saw at least one startup error, so no physical SmartSpectra causality is accepted yet.

Correction on branch codex/m03-central-auth-20261214:
- add a real Loop Lab AppIcon asset catalog and configure the target to compile it;
- allow a genuinely running/active capture session to enter Live Jam while framing and pulse/breath signals continue warming up;
- keep validation/freshness gates inside Live Jam so invalid or unstable SDK data still cannot change the music;
- keep Play without camera as a fallback, not as evidence that a connected camera session failed.

A new device package must be built, privately provisioned with the owner's Presage API key, re-signed, installed and physically re-tested before this correction is accepted.

## Goal

Prove on a physical iPhone that Loop Lab starts SmartSpectra only after explicit user intent, receives genuine live signals, handles loss/backgrounding honestly, and stops/restarts camera sensing without duplicate sessions.

This is a sensing acceptance gate, not a medical test.

## Current tested source and public package — Build 304 (2026-12-14)

- Exact app-source head: 875989d061dcec9eeb67513ac7e81df7c9ef2c11.
- CircleCI regression run: 3806f3b6-3306-433d-b3fa-49f50ad14e75 — **467/467, zero failures** across LoopLabCore, iPhone 13 and iPhone 13 mini.
- CircleCI package run: a994722d-edcf-42a2-a7d3-82015d25f3b4; job 9f20f57d-46e0-4478-ba69-75d40a24fcb6.
- Public unsigned Release ARM64 Build 304: com.looplab.ios, version 0.1.0 (304), minimum iOS 17.0.
- IPA: https://livepersona.app/downloads/LoopLab-iOS-Build304-unsigned.ipa.
- SHA-256: 739118f9a4087096e4c92fd70bce4ef444ffdc3e18b431884fd62c2f80984b1e.
- Manifest: smartspectra_credential=not-embedded; presage_oauth_configuration=not-embedded; app_attest_environment=development.
- The IPA is intentionally unsigned and contains no OAuth plist, provisioning profile or code signature. Use it for touch-only/audio checks after re-signing; it cannot prove live SmartSpectra authentication or capture.

For genuine sensing proof, create a **private locally signed OAuth/App Attest build from this exact source head** after Presage registers Bundle ID com.looplab.ios and the actual Apple Team ID. Download PresageService-Info.plist, place it in the private LoopLabApp workspace only, and sign with the matching Apple Developer team/profile and App Attest capability. Never commit or publish that plist or the signed private build. The SDK's OAuth/App Attest flow must be proven on a physical iPhone; no live OAuth success is claimed from Build 304.

## Legacy private API-key development fallback (not production proof)

The API-key provisioner is retained only for controlled development fallback. Do not use an API-key IPA as judge-facing OAuth/App Attest evidence. Production sensing proof must use the registered Presage OAuth configuration and App Attest. If a private API-key fallback is explicitly needed, the verified public IPA must stay uncredentialed; use the repository tool `tools/provision_smartspectra_ipa.py`. It rewrites only the top-level Loop Lab `Info.plist`, preserves the IPA ZIP metadata and never prints the credential.

```sh
python tools/provision_smartspectra_ipa.py LoopLab-iOS-Build304-unsigned.ipa
```

The tool first checks `SMARTSPECTRA_API_KEY`; if it is not set, it asks for the key using a hidden terminal prompt. It writes a separate `*-SmartSpectra-local.ipa`. Re-sign/install that private output with Sideloadly or the normal sideload tool.

Rules:
- never commit the credentialed IPA;
- never upload the credentialed IPA to the public download server;
- never paste the key into chat, shell history or a command-line argument;
- use the hidden prompt or a local environment variable;
- keep the uncredentialed source IPA as the reproducible public artifact.

The provisioner was dry-run against the verified build-138 IPA with a dummy test value: archive integrity passed and the original executable ZIP metadata was preserved.

## Build 306 — current physical proof candidate

Use public key-free Build 306 as the source artifact for the next owner-device run:
- app-source head: 9105ecde4cf37d77f741aba3b7064bc2d8a92959;
- automated gate: b3fd4739-0bde-4faa-9162-eb440ddf3498 — **475/475, zero failures**;
- IPA: https://livepersona.app/downloads/LoopLab-iOS-Build306-unsigned.ipa;
- SHA-256: 6af9c2744d5f6359b538befbf360ec916107b2a809d047972dec8753d2664fce;
- icon assets are compiled;
- Camera Setup now exposes Start Live Jam once the real SmartSpectra session is running/capture-active, while signal validation continues inside Live Jam;
- Live Jam visibly exposes real BPM → Drums, breathing/min → Keys, camera state, framing/warm-up guidance and the latest accepted musical move;
- Control Guide is implemented and deliberately omits LIFT/SPARK until those inputs are physically accepted.

For private API-key testing, run the local provisioner against Build 306, then re-sign/install the resulting local IPA. Never upload or share the credentialed derivative.

Physical acceptance still requires observing the complete real chain on the iPhone: **camera → real SmartSpectra signal → fresh accepted pulse/breath → visible lane reaction → audible authored arrangement change → finished loop**.


## Pre-December-20 owner-device proof route

The public Build 304 remains key/config-free. For the fastest physical sensing proof before the December 20 progress-post target, the owner may create a separate private API-key-provisioned copy using the existing tools/provision_smartspectra_ipa.py flow and re-sign it with the available Personal Team workflow.

This private path is only for the owner's controlled device test. The permanent key is present in that private test app and therefore must be treated as exposed to that device: never share the IPA, never upload it, never commit it, and rotate the key if the artifact is lost or shared. This does not replace the production OAuth/App Attest target and does not qualify as secure broad distribution.

Do not ask end users to enter a key. Do not return the key from a Loop Lab endpoint. Home remains authentication-free; provider authentication begins only when the user explicitly enables camera sensing.

See [SMARTSPECTRA-AUTH-ARCHITECTURE.md](SMARTSPECTRA-AUTH-ARCHITECTURE.md).

## Before the run

Record:
- exact app commit and device-package manifest;
- IPA SHA-256;
- iPhone model and iOS version;
- SmartSpectra SDK version from the pinned package lock;
- whether the public package confirms `smartspectra_credential=not-embedded` and `presage_oauth_configuration=not-embedded`; never record or publish private OAuth values.

Never record or publish the credential value.

Use ordinary indoor lighting and a stable front-camera position. Do not artificially substitute test fixtures for live values.

## Gate A — consent and cold launch

1. Cold launch Loop Lab.
2. Confirm the camera does not start on Home.
3. Start New Jam and choose Afro Groove.
4. Reach Readiness.
5. Confirm the screen explains camera purpose before the iOS permission request.
6. Tap **Enable camera sensing**.
7. If permission is not yet granted, accept the native iOS camera prompt.
8. Confirm SmartSpectra starts only after this action.
9. Capture the visible camera/sensing status and any honest setup guidance.

Pass only if no camera session starts before explicit user intent.

## Gate B — real signal acquisition

During the same physical session:

- obtain a fresh valid pulse value;
- obtain a fresh valid breathing value;
- observe expression data/stability from the real SDK if available;
- capture the SDK validation state needed to explain any warm-up or positioning issue;
- confirm the Live Jam **LIVE INPUTS** surface shows real values only after they are fresh/stable/valid;
- confirm unavailable values show a truthful finding/recovery state rather than zero, a fixture or a fake confidence meter.

Required proof:
- one continuous on-device recording showing the person, the consented sensing session and the real UI;
- sanitized timestamped logs or screenshots sufficient to associate a live accepted sample with the session;
- no API key, token or credential in the evidence.

## Gate C — lifecycle and recovery

1. With sensing active, background the app.
2. Confirm camera sensing stops.
3. Return to Loop Lab.
4. Confirm sensing does **not** silently auto-restart.
5. Tap **Restart camera sensing**.
6. Confirm a fresh SmartSpectra session starts through the same permission/credential path.
7. Repeat start → stop → restart at least three times.
8. Confirm there is no duplicate camera session, duplicate callback stream or stale session value carried into the new session.
9. Finish/leave Live Jam and confirm sensing stops.
10. Open a saved loop/replay/remix/export route and confirm none of those routes starts camera sensing.

## Gate D — honest failure/fallback

Exercise at least:
- no-face / face moved away;
- poor framing or temporary signal loss;
- permission-denied recovery path if practical;
- missing/unavailable sensing path using a non-production fixture only as a UI test, never as live proof;
- **Play without camera**.

Pass only if the groove remains usable and the app does not claim a live signal while sensing is unavailable.

## Gate E — privacy/runtime truth

Verify against the running build:
- SmartSpectra telemetry is disabled by Loop Lab configuration;
- SmartSpectra image output is disabled;
- Loop Lab does not record/persist raw camera video or frames;
- live pulse/breath/expression estimates are transient and not written into the saved-loop record;
- saved-loop replay/remix/export works without restarting SmartSpectra;
- any Presage authentication/service traffic remains honestly disclosed.

## M03 acceptance record

M03 can be marked accepted only when all of the following are true:

- [ ] exact standard + compact automated regression is green;
- [ ] unsigned ARM64 Release device package is verified;
- [ ] public package is confirmed key/config-free; private OAuth plist remains out of Git/public artifacts;
- [ ] Presage OAuth is registered for `com.looplab.ios` and the actual Apple Team ID;
- [ ] private signed build has the App Attest capability and physical device reports App Attest support;
- [ ] OAuth authentication succeeds on the physical iPhone without exposing credentials;
- [ ] app installs/re-signs and cold-launches on a physical iPhone;
- [ ] explicit camera consent path works;
- [ ] real pulse sample observed;
- [ ] real breathing sample observed;
- [ ] real expression scores/stability observed or documented as unreliable with no fake claim;
- [ ] background stops sensing and return does not auto-restart it;
- [ ] explicit restart works;
- [ ] repeated sessions do not duplicate/leak;
- [ ] signal-loss/fallback behavior is honest;
- [ ] sanitized evidence is captured;
- [ ] no raw camera recording is stored;
- [ ] public consent/data-handling copy matches the accepted build.

## Handoff to M05

After M03 is accepted, M05 proof must use the same genuine session path. The required contest story is:

**real SmartSpectra input → validation/freshness gate → musical decision → visible lane response → audible change.**

Do not use simulator fixtures as the challenge demonstration.
