# Milestone 08 — Reliability, privacy, accessibility and performance hardening

Status: **Active.** Hardening is repeated after every earlier milestone and is now also being used to close production-feel, security/privacy and physical-device gates before the contest release candidate.

Production interaction contract: [M08-PRODUCTION-FEEL-CONTROL-MAP.md](M08-PRODUCTION-FEEL-CONTROL-MAP.md).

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
