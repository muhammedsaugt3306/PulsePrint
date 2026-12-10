# Loop Lab — output direction decision

Status: **Approved by the user on 2026-12-10.**

## Chosen concept: Live Jam

Loop Lab is a playful iPhone music-making game. It behaves like a small musical instrument that the user's body can play.

The user selects a sound kit, starts a Live Jam, and hears a coherent base groove immediately. Valid SmartSpectra signals influence musical parameters while optional facial-expression commands trigger named musical moves. Touch controls let the user preview sounds and refine the arrangement.

## What the user receives

- An original, playable short music loop.
- A designed cover card.
- A replayable composition.
- Simple arrangement edits.
- Local save, remix and share.

## First sound palette

Afro Groove, with three instrument roles:
1. Drums/percussion.
2. Bass.
3. Keys/melody.

Lo-Fi Room and Night Drive are future palettes, not V1 requirements.

## Why this direction

The result is audible, understandable and useful outside the app. The user does not need to interpret abstract art, understand biometrics or know music production. A successful loop can be replayed, remixed, used in social content or shared as a personal creative result.

## What it is not

- Not a medical/wellness app.
- Not a full DAW.
- Not a random music generator.
- Not a generic AI-generated song service.
- Not a camera-scanning novelty.
- Not a copy of Akai MPC hardware/software.

## Technical boundary

- Native Swift + SwiftUI.
- SmartSpectra for live camera-derived signals and facial detections.
- AVAudioEngine/AVAudioUnitSampler for local music.
- Original or properly licensed sounds.
- No external music-generation API.
- No Loop Lab-owned backend for V1.

See LIVE-JAM-INTERACTION.md and MUSIC-ENGINE.md for implementation rules.
