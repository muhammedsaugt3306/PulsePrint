# Loop Lab — milestone plan

Status: Milestone 01 in progress.  
Last reviewed: 2026-12-10.

## Milestone 0 — Product direction
**Complete at decision level.**
- Loop Lab music-making game approved.
- Live Jam selected.
- Afro Groove first.
- Percussion, bass, keys/melody roles.
- Live body signals influence musical parameters; optional expression commands and touch provide deliberate play.
- Local composition; no external music-generation API or Loop Lab backend in V1.

## Milestone 01 — Live Jam feasibility and interaction contract
**In progress.**
- [x] Product and interaction contract documented.
- [x] UI craft standard documented.
- [x] Pure Swift core package created.
- [x] 11 unit tests pass on Swift 6.2.1/Linux.
- [ ] iOS app target builds.
- [ ] SmartSpectra real-device proof.
- [ ] AVAudioEngine playback.
- [ ] Real signal-to-audio path.
- [ ] Expression/body signal coexistence tests.
- [ ] CircleCI build/test and physical-device hardening.

See MILESTONE-01.md.

## Milestone 02 — Native app shell and UI design
- Lock screen count and navigation.
- Review user-provided app references and grayscale wireframes.
- Build native SwiftUI screens.
- Establish typography, spacing, colours, controls, motion and accessibility.
- Review on multiple iPhone sizes and real devices.
- Add UI regression checks where practical.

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
8. Update this skill and relevant references.
9. Only then start the next milestone.

Never move forward by assuming an unverified behaviour works.
