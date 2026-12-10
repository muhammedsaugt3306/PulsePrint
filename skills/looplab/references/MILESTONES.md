# Loop Lab — milestone plan

Status: Milestone 01 started.  
Last reviewed: 2026-12-10.

## Milestone 0 — Product direction
**Status: Complete (decision level).**
- Loop Lab name and music-making product direction accepted.
- Live Jam mode selected over Compose & Reveal.
- First kit: Afro Groove.
- Instrument roles: percussion, bass, keys/melody.
- Body signals influence musical parameters; facial-expression commands and touch provide deliberate play.
- No external music-generation API or Loop Lab-owned backend for V1.

## Milestone 01 — Live Jam feasibility and interaction contract
**Status: Started; no code/device proof claimed.**
See MILESTONE-01.md.
- Define precise signal semantics and expression-command behaviour.
- Prove SmartSpectra live capture on a physical iPhone.
- Build a coherent one-kit audio prototype.
- Connect real signals to audible changes.
- Test simultaneous body/facial inputs and fallback phases.
- Add automated tests and CI.

## Milestone 02 — Native app shell and UI design
- Lock screen count and navigation.
- Review real references and grayscale wireframes.
- Build native SwiftUI screens.
- Establish typography, spacing, colours, controls, motion and accessibility.
- Review on multiple iPhone sizes and real devices.
- Add design and UI regression checks where practical.

## Milestone 03 — Full music engine and creative controls
- Complete authored sound kit and three instrument roles.
- Refine groove variations, melody vocabulary, chord progression and fills.
- Save exact composition events/seed and replay deterministically.
- Add user editing, remix, export and local library.

## Milestone 04 — Reliability and hardening
- Camera/audio lifecycle, interruptions, backgrounding and route changes.
- Network/auth/credit errors and signal confidence handling.
- Performance, memory, battery, thermal and long-session tests.
- Accessibility, VoiceOver, Dynamic Type and Reduce Motion.
- Privacy audit and data deletion verification.

## Milestone 05 — Contest submission readiness
- Public setup/build instructions.
- Public demo video showing real SDK signal changing the music.
- Code-verified Consent and Data Handling disclosure.
- Public repository, attribution/licences and secret scan.
- Final DEV post using official template and required tag.
- Publish only when every mandatory item is ready.

## Repeated hardening loop

For each milestone:
1. Define scope and acceptance criteria.
2. Implement the smallest vertical slice.
3. Build and test.
4. Test on a physical iPhone when hardware/SDK behaviour matters.
5. Review UX and sound quality with the user.
6. Fix defects and edge cases.
7. Re-run tests and compare against acceptance criteria.
8. Update this skill and the relevant references.
9. Only then start the next milestone.

Never move forward by assuming an unverified behaviour works.
