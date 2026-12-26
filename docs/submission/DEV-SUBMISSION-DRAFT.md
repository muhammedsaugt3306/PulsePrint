# Loop Lab — DEV Challenge Submission Draft (DO NOT PUBLISH YET)

> **STOP — Contest compliance gate (`CHALLENGE.md`):**
> Do **not** publish this post to DEV until **every** item in the checklist at the bottom is complete, especially:
> 1. Physical iPhone running the exact signed M05.6 build (`8de8fde`) with real Presage OAuth/App Attest (or private local proof).
> 2. Recorded **60–90 s demo video** clearly showing real camera consent, live SmartSpectra signals, and audible musical changes (no synthetic fixtures!).
> 3. `codex/m05.6-abdomen-expression-20261221` merged to `main` (or public link pointing directly to the exact reviewed branch/commit) so judges see all five signal paths.
> 4. User reviews and approves the final post.
>
> **Deadline:** **December 27, 2026 at 11:59 PM PST** (**December 28, 2026 at 8:59 AM Nigeria/WAT**).
> **Official tag:** `#presagechallenge` (one entry per participant; individual entry only).

---

*This is a submission for the [Presage SmartSpectra SDK Challenge: Round Two](https://dev.to/challenges/presage-2026-12-09).*

**Tags:** `presagechallenge`, `ios`, `swift`, `swiftui`

## Prize Categories
- **Best Game or Interactive Experience** (primary)
- **Best Accessibility or Wellbeing Use** *(optional — check before publishing! Only keep if framed strictly as non-medical mindful/creative play with no health, stress, diagnostic, or treatment claims.)*

## What I Built
**Loop Lab** is a standalone native iOS music-making game where your body plays the instrument alongside touch controls.

When you open a Live Jam, an authored Afro Groove composition starts playing immediately in local `AVFAudio` — you never sit in silence waiting for sensors. After explicit camera consent and SmartSpectra readiness checks, five live human-signal channels shape the music within a coherent authored musical grammar (no random notes pretending to be biometric-driven, and no health dashboard):

| SmartSpectra Input | Validation / Gating | Musical Consequence |
|---|---|---|
| **Pulse rate** | Freshness, confidence, stability & SDK validation | Selects authored **Drums** density (`Light` / `Steady` / `Full`) on bar boundaries |
| **Breathing rate** | Freshness, confidence, stability & SDK validation | Selects authored **Keys** phrase (`Soft` / `Open` / `Lifted`) on bar boundaries |
| **Upper-chest breathing trace** | Freshness, stability & dynamic-range validation, normalized & smoothed (unitless) | Modulates **Keys** filter/tone continuously |
| **Abdominal breathing trace** | Quality-gated waveform interpretation | Drives bounded **Bass** expression, velocity, duration and selected syncopation |
| **Facial-expression classifications** | Stable flag + confidence + cooldown/re-arming gate | Triggers temporary one-bar **`LIFT`** (stable Happy) and **`SPARK`** (stable Surprise) events, then returns to live Pulse/Breath state |

In addition, accepted body-signal history produces a **deterministic session fingerprint** (`BodySessionMusicProfiler`) so two different users or sessions generate different authored arrangements — without wall-clock randomness or storing raw biometrics.

User touch controls (**Mute**, **Solo**, pattern selection, editor, Pause/Resume, Finish, Save, Replay, Deterministic Remix, local WAV Export & Share) always remain authoritative.

## Demo Video
**[REQUIRED — INSERT YOUTUBE / LOOM / HOSTED LINK BEFORE PUBLISHING]**

*Must show a real physical iPhone with explicit camera consent, live SmartSpectra signal updates, audible changes across instruments (ideally two distinct sessions), and optional `LIFT`/`SPARK` commands. Synthetic test fixtures are never used as demo evidence.*

## Public Code Repository & Setup Instructions
- **Repository:** https://github.com/muhammedsaugt3306/PulsePrint *(Note: repo retains original `PulsePrint` name; product is **Loop Lab**.)*
- **Public status / product page:** https://kurtstechservices.xyz/loop/ *(static info & health surface only — `secret_broker: false`, `camera_frames_received: false`, `biometric_history_persisted: false`)*
- **Active M05.6 branch (green CI):** `codex/m05.6-abdomen-expression-20261221` (verified app-source commit `8de8fde548ab8cb29cad75a430382b15d677c664`)

### Key Files for Judges
- Consent & camera permission: [`CameraPermissionService.swift`](https://github.com/muhammedsaugt3306/PulsePrint/blob/codex/m05.6-abdomen-expression-20261221/LoopLabApp/Sources/Core/Sensing/CameraPermissionService.swift), [`ReadinessPlaceholderView.swift`](https://github.com/muhammedsaugt3306/PulsePrint/blob/codex/m05.6-abdomen-expression-20261221/LoopLabApp/Sources/App/ReadinessPlaceholderView.swift)
- SmartSpectra configuration & SDK adapter: [`SmartSpectraSensingService.swift`](https://github.com/muhammedsaugt3306/PulsePrint/blob/codex/m05.6-abdomen-expression-20261221/LoopLabApp/Sources/Core/Sensing/SmartSpectraSensingService.swift)
- Auth & secret boundary: [`SmartSpectraRuntimeConfiguration.swift`](https://github.com/muhammedsaugt3306/PulsePrint/blob/codex/m05.6-abdomen-expression-20261221/LoopLabApp/Sources/Core/Sensing/SmartSpectraRuntimeConfiguration.swift)
- Deterministic body-session fingerprint: [`BodySessionMusicProfiler.swift`](https://github.com/muhammedsaugt3306/PulsePrint/blob/codex/m05.6-abdomen-expression-20261221/LoopLabApp/Sources/Core/Audio/BodySessionMusicProfiler.swift)
- Signal-to-music engine: [`LiveJamAudioController.swift`](https://github.com/muhammedsaugt3306/PulsePrint/blob/codex/m05.6-abdomen-expression-20261221/LoopLabApp/Sources/Core/Audio/LiveJamAudioController.swift)
- Live Jam UI & signal strip: [`LiveJamView.swift`](https://github.com/muhammedsaugt3306/PulsePrint/blob/codex/m05.6-abdomen-expression-20261221/LoopLabApp/Sources/Features/LiveJam/LiveJamView.swift), [`LiveJamSignalStrip.swift`](https://github.com/muhammedsaugt3306/PulsePrint/blob/codex/m05.6-abdomen-expression-20261221/LoopLabApp/Sources/Features/LiveJam/LiveJamSignalStrip.swift)

### Local Build & Test Setup
```bash
# 1. Pure Swift music grammar & signal-mapping tests
cd LoopLabCore && swift test

# 2. Generate the iOS project (macOS + Xcode 17+/iOS 17+ target + XcodeGen)
cd ../LoopLabApp
xcodegen generate --spec project.yml
open LoopLab.xcodeproj
```
- **Authentication / Credentials:** No login screen is required for touch-only review. For live sensing on a physical iPhone, place a private Presage `PresageService-Info.plist` (OAuth + App Attest for Bundle ID `com.looplab.ios` + your Apple Team ID) at `LoopLabApp/PresageService-Info.plist` locally, or set `LOOPLAB_SMARTSPECTRA_API_KEY` in the Xcode scheme for private development. **No reusable API key or OAuth plist is committed to Git or bundled into public CI IPAs.**
- **Automated CI evidence:** CircleCI Pipeline #520 on `8de8fde548ab8cb29cad75a430382b15d677c664` — `looplab-core` (#284) passed; `looplab-ios` (#285) passed **534/534** (iPhone 13: **267/267**, iPhone 13 mini: **267/267**, 0 failures, 0 build errors).

## Consent and Data Handling
Full code-verified disclosure: [`CONSENT-DATA-HANDLING.md`](https://github.com/muhammedsaugt3306/PulsePrint/blob/codex/m05.6-abdomen-expression-20261221/CONSENT-DATA-HANDLING.md).

- **Explicit camera consent:** Loop Lab never opens the camera on launch. Readiness explains camera purpose before requesting iOS permission. Users must tap **Enable camera sensing**, and **Play without camera** remains available. Sensing stops when leaving Live Jam or backgrounding and never silently restarts.
- **No raw camera video persisted:** `sdk.config.imageOutputEnabled = false` is set before every start in `SmartSpectraSensingService.swift`. Presage documents on-device processing of camera frames. Loop Lab does not record, save or transmit raw frames.
- **SDK telemetry disabled:** `sdk.config.enableTelemetry = false` is explicitly set before every start.
- **External SDK network traffic:** Disabling telemetry does not mean zero network traffic. SmartSpectra authentication and service requests (OAuth / App Attest or SDK-required calls) use external Presage infrastructure.
- **Transient signal retention & deletion:** Pulse, breathing, chest/abdomen traces and expression classifications live only in bounded in-memory buffers during the active session and are cleared on exit/background. `FinishedJamSnapshot` and `SavedLoopRecord` store **no raw biometric values** — only the selected kit, authored `Composition` (which may include a non-reversible deterministic `seed` derived from session inputs), title, mode and timestamps. Users can delete individual saved loops or clear the entire local library inside the app.
- **Export & sharing:** Exporting renders a temporary local WAV file and opens the native iOS share sheet only on explicit user action; temporary files are cleaned up on completion/cancellation.
- **No Loop Lab backend / no external AI / no analytics:** Loop Lab V1 has no backend receiving camera frames or biometric history, no custom SmartSpectra master-key broker, no external music-generation API, no LLM Insights, no third-party analytics and no ads.
- **No medical or emotion claims:** Loop Lab is a creative musical instrument — not a medical, diagnostic, treatment or emotion-detection app. Facial-expression classifications (`Happy` → `LIFT`, `Surprise` → `SPARK`) are used strictly as optional game commands, never as claims about a person's real emotional state.

## What I Learned & Challenges
- Separating audio transport truth (`AVAudioPlayerNode` sample time) from SwiftUI view rendering and sensor callbacks so grooves stay tight even during camera warm-up or reconnects.
- Protecting musical coherence with freshness/stability/dynamic-range validation, hysteresis, background cancellation and deterministic `BodySessionMusicProfiler` fingerprints instead of mapping raw SDK samples directly to sound.
- Maintaining strict Apple AX3 accessibility audits across both standard (iPhone 13) and compact (iPhone 13 mini) simulators — resolving a 4.32:1 `interactiveBlue` contrast regression and footer overlap in `LiveJamSignalStrip` (bringing label contrast to **18.82:1** light / **17.01:1** dark).

## AI Assistance & Attribution
- Built individually by `muhammedsaugt3306` during the Round Two entry period (starting December 9, 2026) with AI coding assistance (disclosed in accordance with Round Two rules).
- Powered by the [Presage SmartSpectra Swift SDK](https://github.com/Presage-Security/SmartSpectra) (pinned in `LoopLabApp/Package.resolved`), native SwiftUI and Apple `AVFAudio`.
- No Akai MPC brand assets, UI or proprietary sounds are used.

---

## Pre-Publish Checklist (`CHALLENGE.md` / `MILESTONE-10.md`)
- [x] Secret scan clean (no API keys, `.p12`, `.mobileprovision`, `.pem`, `.env`, or `PresageService-Info.plist` in Git)
- [x] Automated Core + dual-simulator iOS regression green (`8de8fde`, Pipeline #520: **534/534**)
- [x] `CONSENT-DATA-HANDLING.md` verified against actual M05.6 source code
- [x] Public setup instructions & key file links complete
- [ ] Exact-head M05.6 Release ARM64 IPA built (`looplab-device-package`)
- [ ] `codex/m05.6-abdomen-expression-20261221` merged to `main` (or public link updated)
- [ ] VPS `/srv/looplab` health endpoint updated from `76f6bf68` to `8de8fde`
- [ ] Signed physical iPhone install using private Presage OAuth/App Attest
- [ ] Real five-channel + two-session differentiation + recovery/lifecycle test passed on physical iPhone
- [ ] 60–90 s physical-iPhone demo video recorded and uploaded
- [ ] Optional: remove or verify `Best Accessibility or Wellbeing Use` framing
- [ ] User approves final text before publishing on DEV
