# Loop Lab — clean code, architecture and documentation standard

Status: Mandatory for all implementation milestones and every contributor.

## Objective

The codebase must be easy for another competent developer to understand, navigate, test, extend and maintain without needing the original author or a long chat transcript to explain it.

Prefer clear, boring, well-named code over clever abstractions. Architecture exists to make responsibilities and dependencies obvious, not to create layers for their own sake.

## Repository structure rules

- Every directory must have a clear, documented responsibility.
- Do not create vague dumping grounds such as Misc, Helpers, CommonStuff, New, Old or Temp.
- Group code by feature or domain responsibility, not by arbitrary file type alone.
- Keep platform-specific app code separate from reusable domain logic.
- Keep SmartSpectra integration, signal interpretation, composition, audio rendering, persistence and presentation as distinct responsibilities.
- Avoid circular dependencies. Lower-level domain/core modules must not import SwiftUI screens.
- Do not add empty folders or speculative modules before code needs them.
- When a folder is introduced, add a short README when its purpose or conventions are not obvious.
- The exact folder layout is to be finalised in M02 after inspecting the existing repository; the following is a conceptual guide, not permission to create every folder immediately.

## Conceptual native iOS layout

```text
LoopLab/
  App/                  # app entry, composition root, dependency wiring
  Features/
    Home/               # home and local-library entry
    JamSetup/            # kit selection, consent, readiness
    LiveJam/             # live instrument screen and presentation state
    LoopResult/          # result, arrange and remix flows
    ControlGuide/        # learning LIFT/SPARK and touch controls
    Settings/            # privacy and app settings
  Core/
    Sensing/             # SDK adapter contracts and domain signal types
    Composition/         # authored music grammar and deterministic mapping
    Audio/               # AVAudioEngine, sampler and sequencer
    Persistence/         # versioned local storage and migrations
    Export/              # local audio rendering and sharing preparation
  DesignSystem/          # approved tokens and genuinely reusable components
  Resources/             # sound assets, licences and local resources
LoopLabCore/              # platform-independent Swift package and tests
docs/
  decisions/              # architecture/product decision records
  guides/                 # onboarding, build and contributor guides
```

Use actual folder names that fit the code and keep the structure small. Do not create all suggested folders just to match this diagram.

If Android is separately approved, keep its Kotlin/Compose app under a clearly named platform root such as `android/`; share domain contracts only where they are genuinely platform-neutral. Do not force SwiftUI and Compose into one artificial UI architecture.

## File and type rules

- One primary responsibility per type and file; split files when they become difficult to scan.
- Use descriptive names that communicate purpose and domain meaning.
- Avoid giant View files, god objects, mega managers, monolithic API/service classes and generic singleton state.
- Keep SwiftUI Views focused on rendering and forwarding user intent.
- Keep domain logic deterministic and independently testable.
- Give camera/session, audio engine, sequencer and persistence clear owners.
- Inject dependencies through small protocols where substitution is useful; avoid protocol-per-type ceremony without a test or architectural need.
- Keep configuration and tuning values in named, documented configuration types rather than scattered magic numbers.
- Use typed domain values instead of passing loosely related primitive values everywhere.
- Handle errors explicitly; do not swallow errors or use silent fallback behaviour that hides broken states.
- Keep asynchronous tasks cancellable and reject stale completions with session/request identity.
- Do not publish high-frequency sensor events through broad UI state.
- Do not block the audio render thread or perform heavy work in SwiftUI View bodies.
- Avoid duplicate implementations; extract shared logic only when the shared responsibility is real and stable.

## Documentation and comments

- The root README is the front page for developers and reviewers. It must explain what Loop Lab is, what the user does, how SmartSpectra signals influence music, the architecture at a high level, current milestone/status, prerequisites, setup, tests, CI, privacy boundaries and links to detailed guides.
- Every substantial module/feature must have a README explaining its purpose, public entry points, ownership, dependencies, data flow, setup and tests.
- Public APIs and non-obvious domain rules must be documented.
- Comments explain why a decision or constraint exists, not merely repeat what the next line does.
- Add diagrams for meaningful data flows and lifecycle ownership where they materially help onboarding.
- Record important decisions in `docs/decisions/` with context, options, decision, consequences and date.
- Keep setup instructions executable and verify them from a clean checkout.
- Update docs in the same change as architecture or behaviour changes.
- Never rely on chat history as the only explanation of a feature.

## Testing and quality

- Pure domain logic gets focused unit tests.
- SDK adapters get mapping, invalid-data, stale-event and error-path tests using controlled fixtures.
- Audio scheduling and composition get deterministic tests plus physical-device listening tests.
- UI tests verify meaningful state and action paths, not only view existence.
- Add a regression test for every meaningful bug where practical.
- Run formatter/linter/static analysis and tests in CI. Select and pin tools in M02 rather than adding them randomly.
- Do not suppress warnings globally. Any suppression needs a narrow reason.
- Review diffs for readability, naming, accidental coupling, unnecessary dependencies and undocumented behaviour.
- A green build is not proof of product correctness or device performance.

## Contributor acceptance checklist

- [ ] A new developer can explain the feature after reading its README and referenced types.
- [ ] Folder and file names communicate responsibility.
- [ ] No vague or unused folder has been added.
- [ ] Dependencies flow in one clear direction.
- [ ] Files/types have focused responsibilities.
- [ ] Domain logic is testable without camera, network or UI.
- [ ] Errors, cancellation and stale work are handled.
- [ ] Tests and static checks pass.
- [ ] Public/non-obvious behaviour is documented.
- [ ] Root and relevant module documentation are updated.
