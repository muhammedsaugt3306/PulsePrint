# Milestone 10 — Presage challenge submission and public handoff

Status: **Contest-readiness planning active.** Submission only after all mandatory gates pass. Official Round Two deadline: **2026-12-27 11:59 PM PST**. Primary category: **Best Game or Interactive Experience**. Secondary category: **Best Accessibility or Wellbeing Use** only through non-medical mindful/creative play.

Detailed judge-facing plan: [M10-WINNING-SUBMISSION-PLAN.md](M10-WINNING-SUBMISSION-PLAN.md).

## Objective
Prepare a credible public entry that proves real SmartSpectra integration and communicates the original Loop Lab experience. Winning-oriented work must optimize for the published judging criteria: use of underlying technology, usability/UX, and originality/creativity.

## Required deliverables
- Functional iOS app integrating the released SmartSpectra Swift SDK.
- At least one real live Presage signal visibly and audibly affecting the music.
- Public source repository with build/setup instructions.
- Demo video showing the real app, actual live SDK data and its effect on music.
- DEV submission post using the official challenge template and #presagechallenge.
- Mandatory Consent and Data Handling disclosure that matches actual code.
- Attribution/licensing for sound assets and other third-party materials.
- Secret scan and removal of private credentials, user data and diagnostic payloads.
- Judge-facing authentication that does not embed a reusable SmartSpectra API key; target Presage OAuth + App Attest after exact Bundle ID/Team ID registration and physical-device validation.

## Demo requirements
- Show the camera consent/positioning step.
- Show a real physical iPhone and real SmartSpectra data.
- Demonstrate the base groove and a real signal-driven change.
- Demonstrate LIFT/SPARK only if those controls passed real-device validation.
- Explain the mapping simply and honestly.
- Do not use synthetic fixtures, pre-recorded fake signal traces or edited visuals as proof of live integration.

## Privacy disclosure
Document camera access and when it starts/stops; whether frames are processed locally or sent to Presage; what signal data is used and whether it is stored; local composition/audio/artwork storage; native share/export behaviour; retention and deletion; SDK telemetry configuration; Presage authentication/service traffic; and any optional third-party services.

## Submission gate
The challenge is not the product. Do not publish an entry simply because the deadline is close. If a mandatory technical or privacy requirement is not met, disclose the limitation and do not claim compliance.

The challenge reference records the published dates and official links; re-check current rules and deadline before submission.

## Acceptance criteria
- [ ] Functional physical-device app.
- [ ] Real live signal changes music.
- [ ] Public repository and reproducible setup.
- [ ] Honest proof in demo video.
- [ ] Consent and Data Handling statement verified against source.
- [ ] Third-party licences and attribution complete.
- [ ] Secret scan passes.
- [ ] Judge-facing package contains no reusable SmartSpectra API key and the selected OAuth/App Attest path has physical-device proof.
- [ ] DEV post uses official template and tag.
- [ ] User approves the final entry before publication.
