# Loop Lab — user-led visual reference protocol

Status: Mandatory. Final visual identity is intentionally not selected yet.

## Principle

Do not invent Loop Lab's meaning of "traditional", "special", tactile, editorial or musical from generic AI design patterns. The user has an interface they genuinely admire and will provide its name, URL, screenshots or screen recording when visual design begins.

The supplied reference is the starting evidence for visual direction. It is not permission to clone the reference, copy protected assets, reproduce its exact screens or imitate its brand identity.

## Required process before visual design

1. Ask the user to share the interface they admire (app/site name, URL, screenshots or a short screen recording).
2. Inspect the actual reference, not a vague description or a generated approximation.
3. Record the specific qualities the user likes: information hierarchy, navigation, typography, spacing, surfaces/materials, colour, motion, tactile feedback, density, rhythm and interaction details.
4. Ask the user to confirm the interpretation before committing to a visual direction.
5. Separate transferable design principles from distinctive brand assets or proprietary layouts.
6. Translate the approved principles into a Loop Lab design brief, tokens and grayscale screen structures.
7. Prototype one representative native SwiftUI screen and test the real interaction on iPhone.
8. Review with the user and refine before applying the system across other screens.

## Do not

- Pick a colour palette, typeface, texture or visual metaphor simply because it looks fashionable or "AI-like".
- assume that traditional means rustic, African-print decoration, wood textures, retro hardware, vintage typography or any other specific motif unless the user confirms it.
- assume that special means neon, gradients, glassmorphism, floating particles, glowing orbs or decorative waveforms.
- copy the reference app's logo, illustrations, icons, proprietary assets, exact layouts or trade dress.
- make a full suite of glossy mockups before the reference is understood.
- call a static mockup a completed UI.

## Loop Lab-specific test

The visual system must support the actual musical activity: listening, understanding the current pattern, playing touch controls, seeing genuine state changes and saving/replaying a composition. It must not turn the app into a vitals dashboard or generic admin panel.

## Required design decision record

Before M06 visual implementation, record:
- reference(s) supplied and date reviewed;
- qualities the user explicitly approved;
- qualities explicitly rejected;
- what is borrowed as a general principle versus what is original to Loop Lab;
- approved typography, colour, material, spacing and motion decisions;
- one representative screen approved by the user;
- accessibility and real-device validation results.

Until the user provides and approves the reference, keep the UI at functional wireframe / grayscale structure level. Do not pretend the final aesthetic is known.


## Additional user-approved quality constraints — 2026-12-11

The user explicitly requests a more restrained interface: fewer unnecessary hairline borders/dividers, smaller and more deliberate typography, appropriately proportioned buttons/elements, and carefully aligned button labels, symbols and supporting text. The result must feel naturally designed for iOS rather than like a generic AI template.

Treat these as approved layout and craft constraints during the grayscale shell and M06 design. They do not select the final palette, typeface, texture, icon style or visual metaphor. Preserve Dynamic Type and the 44 × 44 pt minimum hit area even when the visible control is visually compact. See [IMPECCABLE-NATIVE-IOS-REFERENCE.md](IMPECCABLE-NATIVE-IOS-REFERENCE.md).
