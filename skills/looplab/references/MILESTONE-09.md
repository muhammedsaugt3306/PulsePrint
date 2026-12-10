# Milestone 09 — Beta validation, sound quality and release candidate

Status: Planned; follows the first full implementation and M08 hardening.

## Objective
Validate that people other than the developer can understand, enjoy and reliably use Loop Lab, then produce a reproducible release candidate.

## User validation
- Recruit at least five people unfamiliar with the implementation.
- Ask them to create a loop without coaching.
- Observe whether they understand pulse/breath influence and any enabled LIFT/SPARK commands.
- Ask which loops they would replay or share and why.
- Record friction and prioritise fixes; do not lead participants toward positive feedback.

## Music quality
- Listen to at least ten loops from varied real input sessions.
- Compare base groove and signal-driven variations.
- Check loop seams, clipping, loudness, timbre balance and speaker/headphone translation.
- Remove any mapping or sound that is inaudible, confusing, chaotic or unreliable.
- Confirm the base groove is enjoyable without sensors.

## Device and regression matrix
- Test supported iPhone sizes and iOS versions available to the project.
- Test first launch, repeat launch, permissions, offline local library, camera/network failure, audio interruptions and export.
- Check memory, CPU, battery and thermal measurements against recorded budgets.
- Verify accessibility and localisation decisions for V1.
- Re-run full CI and physical-device smoke tests after every release-candidate change.

## Release candidate
- Version/build number and reproducible build instructions.
- Signing and distribution configuration handled outside Git.
- Installation and launch smoke test on the target device.
- Verify local saved loops survive app upgrade where migration is supported.
- Retain test evidence and known limitations.

## Acceptance criteria
- [ ] Five or more independent users complete a first loop.
- [ ] User feedback and fixes are recorded.
- [ ] Ten or more loops pass audio review.
- [ ] All supported-device smoke tests pass.
- [ ] CI is green and release artifact is reproducible.
- [ ] No P0/P1 defects remain.
- [ ] Known limitations and privacy disclosures are documented.

## Out of scope
Do not add new genres or cloud features during release-candidate stabilisation.
