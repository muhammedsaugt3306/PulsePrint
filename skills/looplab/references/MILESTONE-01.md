# Milestone 01 — Core music grammar and signal interpreter

Status: **Complete — pure Swift core prototype and automated test gate passed.**  
Completed: 2026-12-10.

## Objective
Create a deterministic, platform-independent musical core that defines how valid SmartSpectra-derived inputs can influence a coherent authored composition. This package must be testable before camera capture, audio rendering or SwiftUI are introduced.

## Delivered
A platform-independent Swift package exists at LoopLabCore/.

Implemented:
- timestamped signal sample model with stable/confidence/freshness validation;
- bounded pulse-to-groove-density mapping;
- normalized breathing control abstraction for a sustained musical layer;
- expression-command gate for app-defined LIFT and SPARK actions;
- monotonic timestamp ordering, confidence checks, cooldown, duplicate suppression and neutral re-arm;
- deterministic Afro Groove composition model;
- percussion, bass and keys tracks;
- authored 4/4 eight-bar pattern grammar and provisional A-minor-centred progression;
- seeded selection among authored alternatives, not arbitrary random notes;
- LIFT melodic variation and SPARK percussion fill;
- keys filter-openness automation events.

## Verification
- GitHub Actions workflow: .github/workflows/looplab-core.yml.
- Swift 6.2.1 on Ubuntu 24.04.
- Run 48440278253: **14 tests executed, 0 failures**.
- Evidence: https://github.com/muhammedsaugt3306/PulsePrint/actions/runs/48440278253.

The first run failed before compilation because ubuntu-latest resolved to Ubuntu 26.04, which the Swift setup action did not support. The workflow was pinned to Ubuntu 24.04 and the follow-up run passed.

## Acceptance criteria
- [x] Pure Swift package created.
- [x] Signal sample confidence, stability, timestamp and freshness gates implemented.
- [x] Pulse influence maps to bounded groove-density choices.
- [x] Breathing control is normalized into an app-owned musical parameter.
- [x] LIFT/SPARK expression-command gate has stable/confidence/timestamp/cooldown/re-arm protection.
- [x] Composition is deterministic for a given seed and input.
- [x] Musical notes and patterns come from authored, constrained alternatives.
- [x] Three instrument roles are represented.
- [x] GitHub Actions runs the test suite successfully.
- [x] All 14 tests pass with zero failures.

## Explicit limitations
This milestone proves only the platform-independent core logic. It does NOT prove:
- an iOS/Xcode app builds;
- SmartSpectra camera capture or real Presage measurements work;
- facial expressions coexist with breathing/pulse capture;
- AVAudioEngine plays sound;
- the prototype patterns sound good on an iPhone;
- export, persistence or UI behaviour works.

Those are separately gated in M02–M09. Synthetic fixtures are test-only and are never live Presage evidence.

## Handoff
Proceed to [Milestone 02 — Native iOS foundation and app architecture](MILESTONE-02.md). Do not skip its build and lifecycle acceptance criteria.
