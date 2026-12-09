# PulsePrint product and output strategy

## One-line definition

PulsePrint turns a short session of live camera-derived human signals into a unique, user-influenced visual artifact on iPhone.

## What it is not

- not a heart-rate monitor
- not a diagnostic or treatment tool
- not a stress detector
- not a face-photo filter
- not a normal selfie/photo
- not a random generative-art wallpaper generator
- not a competition-branded demo

## Why the user should care

The output must feel personal because the user's live signal timing shaped it, but it must avoid claiming to reveal hidden medical or psychological truths.

The desired feeling is:
“I made this with my body signals, I can see how I influenced it, and I want to make another one.”

## Current output hypothesis

A **PulsePrint** is a designed signal portrait, not a photograph.

V1 should produce:
- a strong full-screen visual composition,
- a deterministic identity/number for the session,
- an in-app motion replay,
- a still image export,
- and a local gallery of saved prints.

The still should remain visually meaningful when removed from the app.

## Making it fun without fake meaning

The user needs agency.

Safe interaction ideas:
- single blink begins the creative phase
- deliberate double-blink places a rare mark/stamp or changes an allowed visual mode
- natural breathing changes larger spatial movement
- pulse timing creates smaller rhythmic details

Do not encourage breath holding, hyperventilation, exercise tests, or other behavior intended to manipulate physiology.

## Repeat-use design

A second session should differ because:
- signal timing differs,
- the user can choose a small visual family/theme,
- intentional blink events differ,
- and the renderer uses the actual session history.

Possible visual families for later evaluation:
- **Orbit** — rings, arcs, orbital marks
- **Field** — flowing lines / topographic structures
- **Bloom** — organic radial growth
- **Trace** — restrained line/ink composition

These are product themes, not health categories.

## Output metadata

Prefer neutral provenance:
- PulsePrint number or short ID
- date/time (optional)
- duration
- signal sources used: Pulse · Breath · Blink

Avoid displaying sensitive or medical-looking raw values on the artwork itself.

A separate developer/judge Signal Inspector may show live values and mappings for transparency.

## Success criteria for the output

Before the renderer is considered “done,” we should create at least 10 prints from different sessions and ask:
- Are they recognisably from the same product family?
- Are they clearly different from one another?
- Can a viewer understand that they were generated from live signals?
- Is at least one worth saving/sharing?
- Does user intent visibly alter the result?
- Does the result look designed rather than random?
