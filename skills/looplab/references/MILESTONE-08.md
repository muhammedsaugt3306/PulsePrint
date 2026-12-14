# Milestone 08 — Reliability, privacy, accessibility and performance hardening

Status: **Active.** Hardening is repeated after every earlier milestone and is now also being used to close production-feel, security/privacy and physical-device gates before the contest release candidate.

Production interaction contract: [M08-PRODUCTION-FEEL-CONTROL-MAP.md](M08-PRODUCTION-FEEL-CONTROL-MAP.md).

## M08.1 — tactile controls and Live Jam performance surface — automated gate GREEN (2026-12-14)

- Exact app-source head: `dc1bd4a10358dc9651b3fe1b416eefc1add7af6c`.
- CircleCI validation run: `d66a7e4e-e89b-4386-8a8f-200249d77e80`; workflow `c105b172-02e0-41b6-8532-c6ed46784177`.
- LoopLabCore: **21/21**.
- iPhone 13: **171 app unit + 39 UI**.
- iPhone 13 mini: **171 app unit + 39 UI**.
- Total: **441/441, zero failures**; both simulator exits were 0 and both Xcode runs ended `TEST SUCCEEDED`.
- Tactile Drums/Keys state changes, Mute/Solo, transport and Finish use restrained native press/haptic feedback with one haptic owner and a Settings & Privacy preference.
- Live Jam is consolidated into one performance surface: compact kit/bar/Audio/Camera header; sensing proof stays secondary; Drums and Keys selectors are attached to their lanes; touch-only tutorial copy is removed after performance begins; fixed transport stays outside the scroll area.
- Regression tests explicitly enforce lane ownership, selector reachability above the fixed transport and touch-only removal of the sensing/setup heading.
- First exact-head run exposed AX3 clipping in the compact header. The correction uses an explicit vertical layout for accessibility Dynamic Type sizes; the light/dark audits remain intact and pass on both device classes.
- Production authentication hardening also makes CircleCI and Bitrise CI packaging force the reusable SmartSpectra API key empty and reject any credentialed CI IPA. Production target remains Presage OAuth + App Attest; this slice does not claim physical OAuth proof.
- Public unsigned Release ARM64 Build 303 is available for physical touch-only/audio checks: [LoopLab-iOS-Build303-unsigned.ipa](https://livepersona.app/downloads/LoopLab-iOS-Build303-unsigned.ipa), SHA-256 `6bbf0dc7245b1167c82cc79c1796b6fcacfddf6a9859e5ebc94a8b28d0ba6e6b`. The package is key-free and cannot prove live SmartSpectra sensing.
- **Still open:** physical iPhone visual/product-owner approval, actual VoiceOver speech, haptic feel, audio route/interruption matrix, long-session thermal/battery profiling, SmartSpectra OAuth/App Attest physical authentication, privacy/network audit and verified deletion.

## M08.2 — OAuth/App Attest configuration path — automated gate GREEN; physical acceptance OPEN (2026-12-14)

- Exact app-source head: `875989d061dcec9eeb67513ac7e81df7c9ef2c11`.
- CircleCI validation run: `3806f3b6-3306-433d-b3fa-49f50ad14e75`; workflow `looplab-ios-validation` — **SUCCEEDED**.
- LoopLabCore: **21/21**.
- iPhone 13: **184 app unit + 39 UI**.
- iPhone 13 mini: **184 app unit + 39 UI**.
- Total: **467/467, zero failures**. Both Xcode runs ended `TEST SUCCEEDED`; standard and compact exits were 0.
- Sound Kit light/dark Apple accessibility audits, selection continuity, three instrument-preview actions, Dynamic Type and touch-target checks passed on both simulator sizes. Live Jam, Readiness and Your Loop AX3 regressions also passed.
- Runtime auth selection loads Presage OAuth from a private local `PresageService-Info.plist`; OAuth takes precedence over API-key mode. `IS_OAUTH_ENABLED`, nonblank `CLIENT_ID`/`SUB`, and optional exact `BUNDLE_ID` are validated. Invalid static config fails closed as non-retryable `configurationFailed`.
- `AppCoordinator` validates authentication before requesting camera permission, so an unconfigured/invalid sensing build does not prompt for camera access unnecessarily.
- XcodeGen bundles `LoopLabApp/PresageService-Info.plist` only when it exists in the private local workspace; `.gitignore` excludes it. The app target declares the App Attest environment entitlement, default `development` for local Presage sandbox signing.
- CircleCI/Bitrise public device-package jobs force the reusable API key empty and reject both a non-empty key and `PresageService-Info.plist`; public CI artifacts remain key/config-free.
- Exact-head device-package run: `a994722d-edcf-42a2-a7d3-82015d25f3b4`; job `9f20f57d-46e0-4478-ba69-75d40a24fcb6`.
- Release ARM64 IPA: **Build 304**, `LoopLab-iOS-Build304-unsigned.ipa`; bundle `com.looplab.ios`; minimum iOS 17.0; version 0.1.0 (304); intentionally unsigned.
- SHA-256: `739118f9a4087096e4c92fd70bce4ef444ffdc3e18b431884fd62c2f80984b1e`.
- Manifest: `smartspectra_credential=not-embedded`, `presage_oauth_configuration=not-embedded`, `app_attest_environment=development`. Independent inspection confirmed ARM64, valid IPA archive, empty API-key field, no OAuth plist, no provisioning profile and no code signature. Public re-download matched the CI artifact byte-for-byte.
- Public IPA: [https://livepersona.app/downloads/LoopLab-iOS-Build304-unsigned.ipa](https://livepersona.app/downloads/LoopLab-iOS-Build304-unsigned.ipa).
- Build 304 is for re-signed touch-only/audio and visual physical review. It cannot authenticate to Presage or prove live SmartSpectra sensing because the OAuth plist is deliberately absent and the IPA is unsigned.
- **External blockers:** Presage OAuth registration for Bundle ID `com.looplab.ios` plus the actual 10-character Apple Team ID; download of the app-specific OAuth plist; local signing with the App Attest capability; and physical-iPhone proof of App Attest support, successful OAuth, camera start, genuine pulse/breathing/expression samples and bounded recovery. No live OAuth success is claimed yet.


## Objective
Make the product reliable under realistic iPhone conditions and ensure the privacy and accessibility promises match the shipped code.

## Camera / SmartSpectra
- Permission denial/revocation, app background/foreground, interruptions and camera unavailable.
- Repeated start/stop/cancel and double taps.
- One active session; session-generation isolation; late callback rejection.
- Stale/low-confidence samples, SDK errors, auth/network loss and recovery.
- No silent camera restart after backgrounding or reopening a saved loop.
- No raw frame recording or unnecessary physiological history.

## Audio
- Phone calls, Siri/system interruptions, audio route changes, Bluetooth disconnect, headphone removal, engine reset and app lifecycle.
- No clicks, stuck notes, duplicate sequencers, drift or audible gaps after recoverable interruptions.
- Stop/finish/cancel during playback and during export.
- Verify playback continues or pauses according to explicit product policy.

## Device resources
- Profile CPU, memory, battery and thermal state on real iPhones.
- Bound sample buffers, composition event queues, caches and background tasks.
- Avoid work in SwiftUI View bodies and audio render callbacks.
- Test long sessions, repeated jams, low storage and memory pressure.
- Define performance budgets from measured baseline rather than inventing targets.

## Privacy and security
- Audit every field stored locally and every network request.
- Verify SmartSpectra telemetry setting, authentication/service traffic and any diagnostics.
- Ensure no API keys, OAuth credentials or signing secrets are committed.
- Explain camera purpose, capture timing, what is stored, sharing and deletion.
- Verify local delete actions actually delete all relevant user data.
- No medical, diagnosis, treatment, psychological or actual-emotion claims.

## Interaction feel and haptics
- Treat perceived responsiveness as a production requirement: taps must visibly react immediately even when the musical effect lands on the next quantized boundary.
- Use one deliberate haptic owner per action so gesture wrappers and parent callbacks cannot double-fire feedback.
- Use restrained selection feedback for authored pattern/phrase and Mute/Solo changes; stronger impacts are reserved for major lifecycle transitions.
- Never vibrate for every SmartSpectra sample. Any signal-driven haptic must correspond to a real accepted/applied musical state change and must be tuned on a physical iPhone.
- Haptics must be optional. The native Settings & Privacy screen owns the user preference; turning them off must not change musical behavior or accessibility semantics.
- Respect Reduce Motion; pressed states must remain visible without requiring scale animation.
- Verify full touch regions, narrow-device layout, large Dynamic Type, accidental-scroll rejection and fixed-footer obstruction.
- Preserve audio/sensing ownership and stale-session protection while adding presentation feedback.
- Treat Live Jam as one performance surface: status belongs in the compact session header, sensing evidence stays compact, and lane-specific selectors must sit with the lane they actually control.
- Do not keep setup/tutorial callouts visible once the user is already performing unless they are required for an active recovery state.
- Do not invent equal-looking controls for every lane. Visual symmetry is secondary to truthful musical/signal ownership.

## Accessibility
- VoiceOver labels, values and hints for pads, tracks, transport, commands and custom controls.
- Dynamic Type and large text without clipped controls.
- Reduce Motion and no flashing/high-distraction animation.
- Sufficient contrast; never use colour as the only status signal.
- Practical touch targets and safe-area handling.
- Clear alternatives to facial expression commands.

## Regression and recovery
- Add regression tests for every discovered bug where practical.
- Use controlled asynchronous tests for stale events and race conditions.
- Verify state after interruptions, cancellation, failed save/export and app relaunch.
- Test on physical devices; Simulator is not proof of camera/sensor reliability.

## Acceptance criteria
- [ ] Camera lifecycle and audio lifecycle pass the interruption matrix.
- [ ] No stale event can affect a later session.
- [ ] Long-session CPU/memory/battery/thermal evidence is recorded.
- [ ] No critical VoiceOver, Dynamic Type, contrast, touch-target, pressed-state, haptic or navigation defects remain.
- [ ] Privacy disclosure matches implementation and network audit.
- [ ] Data deletion is verified.
- [ ] No secrets or raw personal/sensor data leak into logs or Git.
- [ ] All unit/UI/integration tests pass and release build is reproducible.
