# Loop Lab — mandatory UI/UX quality gate

This checklist applies to every screen, sheet, form, custom control, navigation change and interaction.

## Before implementation
- [ ] Read AGENTS.md and skills/looplab/SKILL.md.
- [ ] Read UI-DESIGN-STANDARD.md and SCREEN-ARCHITECTURE.md.
- [ ] Read IMPECCABLE-NATIVE-IOS-REFERENCE.md and the relevant native Impeccable playbooks.
- [ ] Read TWXSTARS-ENGINEERING-REFERENCE.md.
- [ ] Read TWXSTARS-UIUX-RULES.md.
- [ ] Inspect the current SwiftUI screen, state owner, navigation and tests.
- [ ] Inspect relevant TWXstars source, phased UI/UX documents and tests.
- [ ] Check relevant Apple HIG and SwiftUI API guidance.
- [ ] State the user goal and why each visible element exists.
- [ ] Define the screen's data/state owner and resource lifecycle.
- [ ] List existing callbacks, gestures, navigation and behaviour that must remain unchanged.
- [ ] Define loading, empty, offline, error, permission, interruption and recovery states as relevant.

## Design review
- [ ] Start with hierarchy and grayscale layout.
- [ ] Typography uses native semantic text styles and Dynamic Type; large titles are reserved for screens that genuinely need them.
- [ ] Body text remains comfortably readable; no text is shrunk merely to fit a fixed layout.
- [ ] Headings, labels, metadata and body copy have a deliberate, consistent hierarchy.
- [ ] Related content shares alignment edges; text baselines, icons and button labels are optically aligned.
- [ ] Full-width primary button labels are centred unless the control's established pattern has a clear reason for leading alignment.
- [ ] Button labels wrap cleanly at larger text sizes; peer actions have consistent sizing and alignment.
- [ ] Visual control size is restrained without reducing any tappable target below 44 × 44 pt.
- [ ] Native button styles and regular control sizing are the default; oversized controls require a task-specific reason.
- [ ] Borders and dividers are used only when they clarify a real boundary; spacing/proximity is preferred to outlining every row or card.
- [ ] No nested-card scaffolding, repeated decorative outlines or unnecessary layers of border/shadow/background.
- [ ] Icon family, symbol weight, baseline and spacing are consistent.
- [ ] Use a restrained, coherent visual language.
- [ ] No decorative data, fake waveforms, meaningless badges or gratuitous effects.
- [ ] Every control has a clear action and state.
- [ ] Use native iOS patterns where they improve familiarity.
- [ ] Check tap target size, text hierarchy, contrast, safe areas and keyboard handling.
- [ ] Do not use colour as the only status signal.

## Implementation review
- [ ] SwiftUI View bodies remain lightweight.
- [ ] High-frequency SDK data is coalesced before reaching UI.
- [ ] No camera/audio lifecycle inside a View.
- [ ] No heavy work on the main actor or audio render callback.
- [ ] Async work is cancellable and protected against stale completion.
- [ ] Existing actions, callbacks and routes are preserved or deliberately changed with tests.
- [ ] Resource owners release observers/tasks/controllers deterministically.

## Verification
- [ ] Unit/UI tests cover meaningful state and action paths.
- [ ] Tests cover stale work, cancellation and repeated activation where relevant.
- [ ] Dynamic Type, VoiceOver, Reduce Motion and contrast checked.
- [ ] UI tests set `XCUIDevice.shared.appearance` explicitly before launch; never rely on the simulator's persisted appearance.
- [ ] Every core screen's accessibility audit is run in both light and dark appearances, including AX3 where required.
- [ ] Layout checked on relevant iPhone sizes.
- [ ] Actual physical-device interaction reviewed.
- [ ] Performance measured if the change affects scrolling, animation, capture or playback.
- [ ] Review notes identify TWXstars references inspected.
- [ ] Remaining defects documented.

A screen is not complete because it compiles or resembles a mockup. It is complete when the interaction contract, accessibility, lifecycle and real-device review pass.


## Scrollable-screen accessibility audit rules

- Run one strict `performAccessibilityAudit` per screen state and appearance on a fresh launch. This follows Apple's screen-level audit model and avoids repeated whole-screen audits accumulating or re-reporting stale scroll-state nodes.
- For scrollable AX3 content, separately assert that later sections are reachable, visible/hittable when scrolled to, and not clipped by fixed chrome. Those geometry/scroll checks do not require another whole-app audit in the same launch.
- If the first strict audit reports a concrete issue in an offscreen/later section, add a dedicated fresh-launch test that scrolls directly to that section and performs one audit there. Do not suppress the issue or repeatedly audit the same app session.
- Do not add test-only geometry requirements that the product does not require, such as forcing a heading plus a long AX3 paragraph to fit simultaneously when the screen is intentionally scrollable.
- A previously green audit sequence may be restored when newer test instrumentation changes only viewport mechanics, introduces impossible geometry, or creates failures that were absent on the same product screen. Restoration must keep Apple's audit enabled and must not hide a real visible finding.
- When a strict accessibility audit fails on production source that is byte-for-byte identical to a previously green checkpoint, run an exact-head reproducibility build before changing production styling. If the failing node moves or disappears with no source/test change, treat repeated-audit/render state as the blocker rather than patching production colors.
- When Apple's audit cannot reliably resolve an inherited parent surface, apply the same semantic system-background surface to the scroll-content container itself (after its final width/frame/padding), matching the working screen's content hierarchy. A heading-level background may also be needed, but is not a substitute for the content surface. This must not introduce a visible card or decorative panel.
- Never lower Apple's contrast threshold, disable the audit, or ignore a visible contrast finding.


## Navigation and scroll-position accessibility

- When navigating into a scrollable destination, establish its own initial scroll anchor on appearance; do not allow a previous screen's scroll offset to carry over.
- At AX3, assert that the first heading is fully contained within the scroll viewport before running the accessibility audit.
