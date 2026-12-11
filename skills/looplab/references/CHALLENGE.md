# Presage SmartSpectra Challenge — Round Two compliance

Last checked: 2026-12-11 against the official DEV challenge page, Round Two contest-specific rules and general MLH contest rules.

## Dates
- Entry period starts: December 9, 2026 at 6:00 AM Pacific Time.
- Deadline: December 27, 2026 at 11:59 PM Pacific Time (December 28, 2026 at 8:59 AM Nigeria/WAT).
- Winners announced: January 14, 2027.
- Official challenge: https://dev.to/challenges/presage-2026-12-09
- Round Two rules: https://dev.to/page/presage-2026-12-09-contest-rules
- General rules: https://dev.to/page/official-hackathon-rules

## Eligibility and originality
- Entrant must be 18+ and an active DEV member in good standing.
- Individual entries only; no team submission.
- One entry per participant; only the first is considered.
- Project must be new for Round Two; November entries cannot be reused.
- General rules require development to begin during the current entry period.
- AI assistance is allowed.
- Open-source inspiration is allowed subject to originality and attribution requirements.
- Nigeria is not named in the currently published excluded-country list; verify all eligibility terms before submission.

## Required entry elements
1. Functional app integrating SmartSpectra SDK.
2. At least one real live Presage signal, such as pulse, breathing, HRV or expressions.
3. Public source repository and setup instructions.
4. Demo video clearly showing SDK integration and live signal(s) affecting the app.
5. DEV submission post using the official template and #presagechallenge.
6. Mandatory Consent and Data Handling disclosure: camera consent, storage, sharing, retention, deletion, SDK telemetry and optional AI service use.
7. Testing credentials/instructions if login is added.

Public hosting of the app is optional; demo video is not.

## Product fit
Loop Lab's strongest category is **Best Game or Interactive Experience**: live human signals must meaningfully change what happens on screen, and Loop Lab should make that change audible through its music. A status-only dashboard, decorative visualizations or mocked signals do not count. The Live Jam screen must show the actual musical consequence of a valid live signal; the demo video must make the SDK integration and live signal-to-effect relationship easy to verify.

Overall judging:
- use of underlying technology;
- usability and user experience;
- originality and creativity.

The contest-specific rules require an individual entry (no teams), one entry per participant, a new project whose development starts during the entry period, a public code repository with setup instructions, a demo video showing live Presage signal(s), a DEV post using the template and #presagechallenge, and a Consent and Data Handling section. AI assistance is allowed. The public hosting of the app is optional; the demo video is required.

Do not claim Accessibility/Wellbeing category without a genuine qualifying use case. One submission may be considered for overall and both categories but can win only one prize.

## Prohibited
- Diagnosis or treatment claims.
- Medical decision-making.
- Covert or non-consensual monitoring.
- Treating facial-expression classifications as proof of real emotions, personality or mental state.

## Data handling and service boundary
- No Loop Lab-owned backend planned for V1.
- Local saved loops and native sharing are the intended product model.
- Presage SDK authentication/service requests still use external Presage infrastructure.
- Telemetry is intended to be disabled before SDK readiness/measurement, but that does not disable authentication or all network requests.
- Disclose actual camera, signal, audio, metadata storage and deletion behaviour after implementation.
- Do not use optional LLM Insights or external AI music generation for V1.

## Submission readiness
Do not publish the official DEV submission until:
- the functional app works on a physical iPhone;
- at least one live Presage signal changes the music;
- public source and setup instructions are complete;
- demo video is recorded;
- privacy/consent disclosure is verified against code;
- secrets and personal data are removed.
