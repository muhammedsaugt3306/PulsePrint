# Loop Lab — M10 winning submission plan

Status: **Active contest-readiness strategy.**
Date: 2026-12-14.
Deadline: **2026-12-27 11:59 PM PST**.
Primary category: **Best Game or Interactive Experience**.
Secondary category: **Best Accessibility or Wellbeing Use**, only through everyday mindful/creative play and only without medical, diagnostic or treatment claims.

## Winning thesis

Loop Lab should be judged as a **body-driven musical game/instrument** rather than a vitals dashboard.

The user's live pulse, breathing and optional stable expression commands must materially change the authored music. The result must be audible, visible and worth keeping: a finished loop that can be replayed, remixed, saved and exported.

The SmartSpectra signal is not decoration. If the camera/signal were removed, the sensing-mode experience would be meaningfully different.

The complete judge-facing causal chain is:

**camera → genuine SmartSpectra signal → validated fresh pulse/breath → musical decision → visible lane reaction → audible authored arrangement change → finished loop → replay/remix/share.**

Every step must be production-worthy, not merely demonstrable: native SwiftUI interaction, immediate pressed states, restrained haptics, audio-clock-driven motion, strong button placement, clear lifecycle recovery and no webview/form-stack feel.

## Official judging fit

### Use of underlying technology
Prove the full chain:
1. explicit camera consent;
2. one app-owned SmartSpectra session;
3. real pulse/breathing/expression values from the physical iPhone;
4. freshness/stability/confidence gates;
5. deterministic signal interpretation;
6. quantized musical decision;
7. audible composition/audio change;
8. truthful on-screen confirmation after the change is accepted.

Synthetic fixtures are test-only and may never appear in contest proof.

### Usability and UX
The user should never need to understand SDK callbacks.

Required:
- privacy explanation before camera activation;
- useful positioning/readiness guidance;
- base groove continues during signal warm-up;
- unstable/stale values are never presented as success;
- touch-only fallback remains available;
- camera stops on pause/finish/route exit/background according to the documented lifecycle;
- Dynamic Type, VoiceOver, contrast and 44 pt hit targets remain production gates;
- saved/replay/remix/export flows never restart the camera.

### Originality and creativity
The differentiator is not “camera reads vitals.” It is:
- a coherent authored groove becomes responsive to the person;
- pulse changes groove density/variation without turning heart rate into song tempo;
- breathing shapes the sustained musical layer;
- optional LIFT/SPARK commands add authored musical events;
- the session produces a durable creative artifact rather than a disposable measurement.

## Lessons from the first-round winners

The strongest prior winners shared four properties:
- the live signal controlled an essential outcome;
- the product was honest when sensing was unstable;
- fallbacks and edge cases were designed, not ignored;
- privacy/consent were visible product decisions.

Loop Lab must beat the “interesting demo” bar by making the signal-musical causality obvious and the result genuinely desirable.

## Judge-proof Live Jam surface

Normal Live Jam remains an instrument, not a medical dashboard, but sensing mode needs compact verifiable proof.

Add a restrained **Live inputs** row only when real sensing mode is active.

Examples after stable accepted data:
- **Pulse 76 BPM → Drums**
- **Breath 13/min → Keys**
- **LIFT ready** or **SPARK ready** only when the expression-command owner is genuinely armed.

Rules:
- numeric pulse/breath values come only from fresh stable SDK samples;
- never show confidence percentages;
- never interpret values as healthy, stressed, calm, anxious, fit or abnormal;
- if a signal is not ready, show **Finding pulse** / **Finding breath**, not zero or a placeholder;
- when the musical layer applies a change, show one concise applied-effect message such as **Pulse lifted the drum pattern** or **Breathing opened the keys**;
- the track lane receiving the change may use restrained real-state emphasis;
- no fake waveform, random meter animation, synthetic scan line or health dashboard.

This surface exists for both user understanding and contest verification.

## Demo video storyboard

Target: 60–90 seconds, recorded from a physical iPhone with an external view or picture-in-picture that makes the live-user/camera context obvious.

1. **0–5 s — Hook**
   “Your body becomes part of the instrument.”
   Show the finished Live Jam screen immediately.

2. **5–15 s — Consent and readiness**
   Show the camera-purpose copy and iOS permission.
   Briefly show positioning/real readiness.
   State that raw camera video is not saved by Loop Lab and SDK telemetry is disabled.

3. **15–40 s — Real signal changes music**
   Show real Pulse and Breath values appearing.
   Demonstrate at least two clearly different audible/visible musical consequences.
   Keep the screen recording continuous enough that the signal cannot look pre-baked.

4. **40–52 s — Optional expression command**
   Only if physical-device evidence is strong.
   Show one real LIFT or SPARK event and the matching musical result.
   Otherwise omit it rather than weaken credibility.

5. **52–65 s — Resilience**
   Briefly show a low-quality/positioning state or touch-only fallback while music remains coherent.
   This demonstrates honest sensing rather than a perfect-path prototype.

6. **65–78 s — Keep the result**
   Finish the jam, show Your Loop, then replay or Remix.
   Export/share may appear briefly if M07.6 is accepted.

7. **78–90 s — Technical proof**
   Flash the public repo structure / README judge map and end on the three judging ideas:
   real signals, polished interaction, original musical result.

## Public repository judge map

The README must expose a short “Judge verification” section near the top with links to:
- SmartSpectraSensingService.swift — configuration, lifecycle, requested metrics and telemetry setting;
- the M05 signal interpreter / mapping owner;
- the audio/composition application path;
- LiveJamView.swift — compact real-signal proof UI;
- privacy/consent documentation;
- physical-device evidence and known limitations;
- setup instructions that do not expose private credentials.

A judge should not have to search the entire repository to prove SDK usage.

## Production authentication gate

The private API-key provisioner is a development tool, not the public submission architecture. The product owner requires one centrally managed Presage identity and no per-user key entry. Use documented Presage OAuth as the preferred shared-app path; do not implement a custom broker unless Presage confirms an SDK-supported short-lived token exchange. See [SMARTSPECTRA-AUTH-ARCHITECTURE.md](SMARTSPECTRA-AUTH-ARCHITECTURE.md).

Implementation now includes the OAuth resolver, strict plist validation, a local-only `LoopLabApp/PresageService-Info.plist` bundle-copy path, and the App Attest entitlement (development by default). These are code-path preparations, not proof of a registered or authenticated app.

Before the judge-facing release candidate:
- register `com.looplab.ios` with Presage using the actual Apple Team ID;
- enable Presage sandbox only for locally signed pre-release OAuth testing;
- download the exact app-specific `PresageService-Info.plist` and place it locally at `LoopLabApp/PresageService-Info.plist`; never commit it;
- sign a local physical-device build with the App Attest development entitlement and verify `DCAppAttestService.shared.isSupported`;
- make OAuth the release authentication path and verify that no reusable SmartSpectra API key is present in the public IPA, repository, CI artifacts or demo materials;
- physically verify OAuth authentication, camera startup, real pulse/breath delivery, background/foreground recovery and bounded failure messaging;
- for distribution, use the production App Attest environment/TestFlight or App Store signing; keep API-key mode available only as a private development fallback until OAuth physical proof passes.

Authentication success is not a sensing-success claim. The UI must continue to separate API/network connection from camera validation and biometric warm-up.

## Consent and data handling position

Public disclosure: [../../../CONSENT-DATA-HANDLING.md](../../../CONSENT-DATA-HANDLING.md).

Loop Lab's intended shipped policy:
- camera starts only after explicit user intent/consent for a sensing-mode Jam;
- camera stops when the sensing session ends and is never silently restarted in saved-loop flows;
- Loop Lab does not persist raw camera frames or raw physiological histories;
- saved records contain musical composition/result data, not a biometric profile;
- SmartSpectra telemetry is explicitly disabled in app configuration;
- Presage authentication/service traffic remains disclosed;
- native export creates a temporary WAV owned by the app and cleans it after the share sheet closes;
- local saved loops can be deleted;
- no diagnosis, treatment, medical decision-making or emotion/mental-state claims.

Final submission copy must be verified line-by-line against the accepted release candidate.

## Category strategy

Enter:
1. **Best Game or Interactive Experience** — strongest fit and primary narrative.
2. **Best Accessibility or Wellbeing Use** — secondary fit only as consent-first, mindful creative play/body awareness with touch alternatives and accessible interaction.

Do not distort the product into a health app to chase the second category.

## Execution priority from 2026-12-14

1. Finish the already-started M07.6 acceptance candidate, then freeze new nonessential result features.
2. **M03 becomes highest priority:** physical-iPhone consent/camera lifecycle + genuine pulse/breathing/expression proof.
3. **M05 immediately follows:** real signal-to-music mapping + judge-proof Live inputs surface.
4. Physical listening and simultaneous-vs-phased sensing experiments.
5. M08 privacy/lifecycle/accessibility hardening focused on the actual contest path.
6. M10 public-repo cleanup, demo recording and DEV submission.
7. Defer anything that does not improve underlying-tech proof, UX, originality, reliability or submission credibility.

## Calendar

- **Dec 14–15:** settle the supported centralized-auth route and prepare a private owner-device build without changing the public key-free artifact.
- **Dec 16–17:** M03 physical iPhone consent, SmartSpectra authentication, real pulse/breathing acquisition and sanitized proof.
- **Dec 18–19:** M05 prove a genuine signal causes a repeatable audible + visible change; record a short continuous demo and prepare an honest public progress post.
- **Dec 20:** publish an intermediate progress post only for behaviour actually demonstrated; do not claim unproven live sensing is complete.
- **Dec 21–22:** physical audio/signal tuning, interruptions, thermal/battery and fallbacks.
- **Dec 23–24:** M08 contest-path hardening, accessibility and privacy verification.
- **Dec 25:** release-candidate freeze; secret/license/setup audit.
- **Dec 26:** record demo; prepare DEV post and repository judge map.
- **Dec 27:** final verification and submission with buffer before 11:59 PM PST.

## Submission blockers

Do not call the entry ready unless all are true:
- real physical iPhone SmartSpectra signal captured;
- at least one signal causes repeatable audible + visible change;
- demo shows the real signal and consequence;
- public repo clearly proves integration;
- consent/data handling section matches code;
- telemetry state is disclosed;
- no secret/API key is public;
- judge-facing authentication uses the accepted production OAuth/App Attest path, or any remaining authentication limitation is explicitly disclosed rather than hidden;
- no prohibited medical/diagnostic claims;
- category selection is included;
- setup instructions are reproducible;
- final user approval is recorded before publishing.
