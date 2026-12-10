# Loop Lab — Product definition

Status: Product direction approved; implementation not yet complete.  
Last reviewed: 2026-12-10.

## Product promise

**Make music with your live rhythm, expressive play and simple touch controls.**

Loop Lab is a playful iPhone music-making experience for people who do not know how to produce music. The user's live physiological signals influence an authored musical arrangement; optional facial-expression commands trigger musical moves; touch controls let the user choose and refine the result.

It is a small musical instrument/game, not a full DAW, health app, camera scanner, random music generator or generic AI visualizer.

## Why it exists

The output must have value outside the app:
- a short original music loop the user wants to replay;
- a track identity/cover card;
- a simple arrangement the user can change;
- a local saved library;
- remix and share actions.

The reason to return is to make another track with a different kit, a different signal pattern and different creative choices — not to check health metrics.

## Core experience: Live Jam

1. Choose a sound palette/kit.
2. Give informed camera consent and position the iPhone.
3. Start Live Jam. A musically complete base groove starts immediately.
4. As valid SmartSpectra signals arrive, they change selected musical parameters and variations.
5. The user can learn optional expression commands (LIFT and SPARK) if on-device testing confirms reliable detection without unacceptable loss of physiological signal quality.
6. The user finishes the take and enters the arrangement/result view.
7. Replay, refine, save, remix or share the loop.

The app must make it obvious which input caused a change. Use short labels, a small control guide and clear audio/visual feedback.

## Product identity and scope

- Platform: iPhone, iOS 17+.
- Language: Swift.
- UI: SwiftUI.
- Audio: AVFAudio / AVAudioEngine.
- Sensor: Presage SmartSpectra Swift SDK.
- First sound palette: Afro Groove.
- Instrument roles: drums/percussion, bass, keys/melody.
- V1 output: an 8-bar loop prototype, initially about 20 seconds at a provisional 96 BPM, plus cover card and composition metadata.
- V1 storage: local only; no user accounts, cloud gallery or backend.

## What Loop Lab is not

- Not a medical or wellness monitor.
- Not an emotion detector. Expression classifications are only optional control inputs; they do not establish actual feelings.
- Not a full professional DAW or GarageBand replacement.
- Not a general hand-gesture controller.
- Not a cloud AI music-generation product.
- Not a random song generator.
- Not a copy of Akai MPC software or hardware UI.

## Initial sound worlds

### Afro Groove — first kit/prototype
Original hand-percussion-inspired kit, bass and plucked/keyboard melody. This is a starting palette, not an ethnic stereotype or a claim that all Afro music shares one sound. Use original recordings/synthesis and musical review.

### Lo-Fi Room — later palette
Soft drums, mellow keys and warm bass.

### Night Drive — later palette
Electronic percussion, synth bass and glassy melodic layers.

Each palette reuses the same three instrument roles but has distinct authored sound assets, patterns, voicings and mix settings.

## Target user experience

A first-time user should:
- understand the premise in one sentence;
- make a first loop without music-production knowledge;
- hear a meaningful change when a live input is valid;
- learn at least one expression command if enabled;
- replay the finished loop;
- understand what was stored and how to delete it.

## Product success tests

- A user who did not build the app can explain what their signals did.
- The loop sounds musical without sensor modulation.
- Live inputs make a noticeable and repeatable difference.
- A user can intentionally trigger LIFT/SPARK when those controls are enabled.
- A saved take replays exactly.
- A user wants to replay, keep, remix or share the result.
- The experience remains useful if the contest disappears.

## Product language

Use:
- “Live Jam”
- “Make a loop”
- “LIFT”
- “SPARK”
- “Your groove”
- “Add a variation”
- “Replay”
- “Save loop”

Avoid:
- “Your mood”
- “Your stress level”
- “Your body reveals…”
- “Your heart is telling us…”
- “Emotion score”
- “Health score”
- “Scan your body”
- “AI magic”
