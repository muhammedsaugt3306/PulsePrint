# SmartSpectra Challenge — Round Two compliance

Last checked: 2026-12-10 against the official DEV challenge page and both official rules pages.

## Official entry period

- Challenge: Presage SmartSpectra SDK Challenge: Round Two.
- Starts: December 9, 2026 at 6:00 AM Pacific Time.
- Deadline: December 27, 2026 at 11:59 PM Pacific Time.
- Nigeria/WAT equivalent: December 28, 2026 at 8:59 AM.
- Winners announced: January 14, 2027.
- Current as-of date: December 10, 2026. The entry period is open.

Official pages:
- Challenge page: https://dev.to/challenges/presage-2026-12-09
- Round Two contest-specific rules: https://dev.to/page/presage-2026-12-09-contest-rules
- General contest rules: https://dev.to/page/official-hackathon-rules
- Launch announcement: https://dev.to/devteam/join-the-presage-smartspectra-sdk-challenge-round-two-3000-in-prizes-across-10-winners-196j

## Eligibility and originality — mandatory

- Entrant must be at least 18 years old.
- Entrant must be an active DEV Member in good standing, with an active email account and internet access.
- Individual entries only. No team submissions.
- One entry per participant. If more than one is submitted, only the first is considered.
- The project must be new for Round Two. A November entry cannot be reused or resubmitted.
- The General Contest Official Rules additionally require development of the entry to have started during this round's Entry Period.
- Nigeria is not named in the current General Rules' excluded-country list. Eligibility still depends on all other rules and applicable restrictions.
- AI assistance is explicitly allowed.
- Open-source code and prior ideas may be used subject to the rules: the entry must be the entrant's original work, non-trivial use of prior work must be credited, and reuse must be significant enough to make the project valid. Do not copy a pre-existing product or resubmit an earlier contest entry.

### PulsePrint provenance

The PulsePrint GitHub repository was created on December 9, 2026 at 22:20 UTC. Its first project documentation commits were made at approximately 22:37 UTC. The official contest began at 14:00 UTC that day (6:00 AM PST), so the recorded repository creation and first commits fall inside the published Entry Period.

Preserve Git history and the original project work. TWXstars is being used as an engineering-pattern reference only; do not import its product implementation or claim it as PulsePrint code. If any non-generic prior code is later reused, identify and credit it in the public submission.

## Required submission elements

A complete entry must include all of the following:

1. A published DEV submission post using the official template and the unique `#presagechallenge` tag.
2. A functional app integrating the Presage SmartSpectra SDK.
3. At least one real, live Presage signal (for PulsePrint, prefer pulse and/or breathing, with blink as an additional interaction if verified).
4. A public code repository containing setup instructions.
5. A demo video clearly showing the SmartSpectra integration and live signal(s) affecting the app.
6. A mandatory **Consent and Data Handling** section explaining camera consent and disclosing storage, sharing, retention, deletion, SDK telemetry and optional AI-service use.
7. If login is required, testing credentials and/or clear judge testing instructions.

Public hosting/distribution of the app itself is optional; the demo video is not.

The official DEV submission template sections are:
- What I Built
- Demo
- Code
- How It Responds to Human Signals
- Prize Categories
- Consent and Data Handling
- Agent Session (optional)

Optional agent-session transcripts must be made public if embedded and sanitized for secrets before publishing.

## Prohibited content

Do not include:
- diagnosis or treatment claims;
- medical decision-making;
- covert or non-consensual monitoring.

Do not frame outputs as stress, disease, personality or emotional diagnoses. Describe only the creative interaction and the documented signal inputs.

## Prize categories and judging

Judging criteria:
1. Use of underlying technology.
2. Usability and user experience.
3. Originality and creativity.

One entry may be considered for the overall award and both optional categories, but may win only one prize:
- Best Game or Interactive Experience.
- Best Accessibility or Wellbeing Use.

PulsePrint's strongest honest fit is **Best Game or Interactive Experience**, because live signals change the creative output. Do not claim the Accessibility or Wellbeing category unless the finished product provides a clear, genuine accessibility/wellbeing use case.

## Backend and service boundary

The challenge does not require a custom application backend.

Current V1 decision:
- No PulsePrint-owned login, cloud account, remote gallery or synchronization service.
- Keep saved artwork local to the iPhone.
- SmartSpectra still uses Presage's authenticated service/network for SDK authorization and operation. Disabling SDK telemetry does not make the SDK fully offline.
- API-key mode is the fastest development path but the official Swift quickstart hard-codes the key. A key embedded in an IPA can be extracted; CI secrets protect source and logs, not a distributed binary.
- Prefer Presage OAuth for a public production build. It uses a Presage app configuration plist and Apple's App Attest capability; confirm the chosen signing/account path supports App Attest on the physical test iPhone before locking this route.
- Do not add a custom backend unless a concrete requirement appears (e.g. accounts, cloud sync, multi-device library, server-side sharing, or a necessary secure credential broker).

## Current submission readiness — 2026-12-10

**Not ready to submit. Do not publish the contest DEV entry yet.**

The repository is public but currently documentation-only. It does not yet contain:
- a Swift/Xcode app target;
- a pinned SmartSpectra Swift package dependency;
- working camera/SDK integration;
- proof of a live Presage signal;
- signal-to-artwork implementation;
- an automated test suite or CircleCI workflow;
- complete setup/build instructions;
- a demo video;
- a code-verified Consent and Data Handling statement.

Because only the first entry is considered, hold the official DEV submission post until the functional app, public setup instructions, demo and privacy disclosure are ready. A planning post is not a substitute for the required entry.

## SmartSpectra promotion

The challenge page advertises code `PRESAGEDEV26` for two free Premium months, 3,000 credits per month, limited to the first 250 redemptions. Redeem by January 4, 2027 at 11:59 PM UTC. Confirm availability and the checkout total in the Presage portal before redeeming.

## Official technical references

- SmartSpectra SDK: https://presagetech.com/docs/smartspectra-sdk
- Swift quick start: https://smartspectra.presagetech.com/docs/swift/
- Swift API-key guide: https://smartspectra.presagetech.com/docs/swift/option-1-api-key/
- Swift OAuth guide: https://smartspectra.presagetech.com/docs/swift/option-2-oauth/
- SDK telemetry/privacy: https://presagetech.com/docs/smartspectra-sdk/telemetry-and-privacy
- SmartSpectra Swift package: https://github.com/Presage-Security/SmartSpectra-Swift/
- Presage Discord: linked from the official challenge page.
