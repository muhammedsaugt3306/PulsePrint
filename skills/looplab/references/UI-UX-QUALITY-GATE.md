# Loop Lab — mandatory UI/UX quality gate

This checklist applies to every screen, sheet, form, custom control, navigation change and interaction.

## Before implementation
- [ ] Read AGENTS.md and skills/looplab/SKILL.md.
- [ ] Read UI-DESIGN-STANDARD.md and SCREEN-ARCHITECTURE.md.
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

- Audit every meaningful viewport, not only the first screenful. Before each audit, assert that the target section heading is visible/hittable; scroll to the next section and audit again.
- When Apple's audit identifies a specific long text node, bring that exact element fully into the scroll viewport and run a dedicated audit while it is visible. A nearby heading being `isHittable` is not sufficient evidence that the flagged text is in a valid audit viewport.
- Position exact AX3 audit targets with bounded, bidirectional drags that converge on the element frame. Do not repeatedly call full-page `swipeUp()`/`swipeDown()` until a target becomes visible; large swipes can overshoot a valid viewport and create a false layout failure.
- Audit a scrollable screen using the smallest deterministic viewport sequence that proves the product contract. Do not add test-only geometry requirements that the product does not require, such as forcing a heading plus a long AX3 paragraph to fit simultaneously when the screen is intentionally scrollable.
- A previously green audit sequence may be restored when newer test instrumentation changes only viewport mechanics, introduces impossible geometry, or creates failures that were absent on the same product screen. Restoration must keep Apple's audit enabled and must not hide a real visible finding.
- When a strict accessibility audit fails on production source that is byte-for-byte identical to a previously green checkpoint (with the same shared semantic-color helper), run an exact-head reproducibility build before changing production styling again. If the failure moves or disappears without source changes, treat the audit as nondeterministic evidence and investigate test/render settling; if it reproduces on the same node, then make the smallest source correction supported by that repeated evidence.
- A contrast issue may be deferred as off-screen only when XCTest supplies a concrete element that is not hittable and the test explicitly scrolls that same section into view for a separate audit. A nil-element issue or a visible-element issue remains a failure.
- When Apple's audit cannot reliably resolve an inherited parent surface, apply the same semantic system-background surface to the scroll-content container itself (after its final width/frame/padding), matching the working screen's content hierarchy. A heading-level background may also be needed, but is not a substitute for the content surface. This must not introduce a visible card or decorative panel.
- Never lower Apple's contrast threshold, disable the audit, or ignore a visible contrast finding.


## Navigation and scroll-position accessibility

- When navigating into a scrollable destination, establish its own initial scroll anchor on appearance; do not allow a previous screen's scroll offset to carry over.
- At AX3, assert that the first heading is fully contained within the scroll viewport before running the accessibility audit.
