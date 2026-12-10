# Milestone 03 — SmartSpectra live integration and signal proof

Status: Planned; requires M02 app foundation and a physical iPhone.

## Objective
Prove that the real SmartSpectra Swift SDK can start a consented front-camera session and deliver valid, timestamped physiological and facial data to Loop Lab.

## Scope
- Pin a released SmartSpectra Swift package version and commit Package.resolved.
- Verify every API signature against the documentation for that exact version.
- Configure camera permission copy and iOS usage description before showing the system prompt.
- Configure only the metric bundles needed for V1: breathing, cardio/pulse and facial expressions. Do not request HRV, EDA, blink, talking or landmarks without a tested product reason.
- Implement an SDK adapter that converts SDK/protobuf values into LoopLabCore app-owned domain events.
- Preserve timestamp, stable state and confidence; validate freshness and reject out-of-order/old-session events.
- Read and surface the SDK's actual validationStatus, processingStatus and errors.
- Prove pulse, breathing and facial expression samples separately on the physical iPhone.
- Test signal warm-up and the SDK's variable measurement cadence; an empty new-rate array is not automatically a stopped session.
- Test camera denial, no face, multiple faces, poor light, framing, network/authentication errors and SDK startup failure.
- Keep telemetry disabled before readiness/measurement if that remains the approved privacy decision; accurately disclose Presage authentication/service traffic that still occurs.
- Do not record or persist raw camera frames.

## Required evidence
- Exact SDK version and Package.resolved.
- Physical iPhone model and iOS version.
- Sanitized logs with timestamps, confidence/stable flags and SDK validation state.
- A short on-device recording of the app showing real SDK state; no fabricated/synthetic signal may be described as live proof.
- A clear record of which metrics were requested and which were actually delivered.

## Acceptance criteria
- [ ] Real SmartSpectra session starts and stops cleanly on the iPhone.
- [ ] At least one valid real pulse sample is observed.
- [ ] Valid breathing data is observed and its signal quality is understood.
- [ ] Real facial expression scores and stable flag are observed.
- [ ] Old-session, stale and out-of-order events are rejected.
- [ ] Camera permission and SDK error states have clear recovery paths.
- [ ] No raw camera recording is stored by Loop Lab.
- [ ] Telemetry/authentication/service behaviour is accurately documented.
- [ ] Repeated start/stop does not leak or duplicate camera sessions.

## Out of scope
Music playback and musical effects are M04/M05. Do not infer a medical value or actual emotion from any SDK output.
