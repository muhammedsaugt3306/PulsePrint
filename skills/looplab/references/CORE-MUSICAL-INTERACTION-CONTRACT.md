# Loop Lab — Core Musical Interaction Contract

Status: **PRODUCT CONTRACT FROZEN; authored Drums/Keys states are automated-CI green; physical listening remains open**
Date: 2026-12-14

## 1. What the user is playing

The user is not performing individual notes on three separate instruments.

Loop Lab is a body-driven musical conductor/remixer. The app starts one coherent authored multi-track groove and the player's live body signals reshape that groove while it is playing.

One jam contains three synchronized musical lanes:

- Drums / percussion
- Bass
- Keys / melody

All three lanes can play together. They share one transport, one tempo, one meter, and one harmonic context.

## 2. What Light / Steady / Full means

Light, Steady, and Full are NOT three simultaneous drums.

They are three authored percussion-pattern states for the same drum lane:

- Light — fewer hits and more space
- Steady — the normal groove
- Full — denser authored percussion and a stronger drive

Exactly one drum-pattern state is audible at a time.

A drum pattern can itself contain multiple percussion voices such as kick, clap and hats. Those voices are part of one percussion arrangement, not three competing drum tracks.

## 3. Starting a jam

Flow:

1. New Jam
2. Choose Afro Groove
3. Choose a starting feel
   - Chill
   - Bounce
   - Drive
4. Optional camera sensing setup
5. Live Jam begins

The starting feel chooses a coherent authored starting composition. It may change:
- overall BPM
- tonal centre
- initial phrase character
- authored event patterns

It must NOT give individual instruments unrelated tempos or keys.

Drums, Bass and Keys must remain musically synchronized.

## 4. What happens when Live Jam starts

The full groove starts as a mix of Drums + Bass + Keys.

The user immediately hears a piece of music, not isolated test tones and not a single one-bar loop repeating unchanged.

The authored composition should develop across multiple bars with:
- phrase variation
- fills / turnarounds
- bass movement
- melody / chord variation

The base loop must already sound intentional even if no camera signal is available.

## 5. Live signal-to-music rules

All signal changes are quantized and bounded so the music stays coherent.

### Pulse → Drums

Fresh, stable pulse selects one of three authored drum-pattern states:
- lower range → Light
- middle range → Steady
- upper range → Full

The switch happens at a musical boundary, normally the next bar.

The app does NOT randomly generate percussion hits from every BPM value.

The visible Drums lane and the audible drum pattern must change together.

### Breathing → Keys

Breathing should reshape an authored Keys state, not merely display a number.

Three authored states:
- Soft — sparse / reduced keys
- Open — normal chord/melody phrase
- Lifted — fuller phrase or added top-line movement

A small smooth gain change may accompany the transition, but gain alone is not sufficient proof.

The transition must preserve the current key and harmony.

### Expression event → Accent / Spark (optional, only if reliable)

A stable supported expression event may trigger a bounded musical event such as:
- a short percussion fill
- a melodic lift
- a one-bar accent

It must be quantized and must never break the groove.

Do not present this as diagnosis, mood detection or a claim about the user's true emotion.

## 6. Touch fallback

Touch controls mirror the same authored states:
- Light / Steady / Full drums
- Keys state where appropriate
- Mute / Solo

Touch mode is not a separate fake experience. It uses the same real music engine and the same authored musical vocabulary.

## 7. Musical coherence rules

Every state change must satisfy all of these:

1. One shared transport.
2. One tempo per jam.
3. One meter per jam.
4. Bass and Keys stay in the same harmonic system.
5. Pattern changes occur at musical boundaries.
6. No signal directly invents arbitrary notes.
7. All signal outcomes come from authored, tested musical states.
8. The final saved composition reflects the actual state the user created.
9. The sound must remain enjoyable when signals are missing, stale or unstable.

## 8. What makes this a game

The game feedback loop is:

BODY SIGNAL
→ visible input
→ named musical move
→ lane visibly changes
→ user hears the change
→ loop develops
→ user can deliberately influence the next result

The player should be able to understand, without reading a paragraph:
- what the camera sees
- what musical lane it controls
- what changed
- what they can try next

Example:

Pulse 79 BPM
→ Drums
→ STEADY

Then if pulse reaches the authored upper band:

Pulse 104 BPM
→ Drums
→ FULL

At the next bar the Drums lane visibly becomes denser and the percussion audibly changes.

## 9. Non-negotiable product rule

If the UI says a signal changed the music, the user must be able to hear and/or clearly perceive that change.

A status string such as "Pulse shifted Drums" is not sufficient if the underlying audio remains effectively the same.

This contract takes precedence over previous gain-only or text-only signal feedback.


## 10. M05.2 implementation checkpoint — 2026-12-14

The authored Keys contract is implemented in `AfroGrooveComposer`, `LiveJamAudioController` and `LoopAudioEngine`: Soft/Open/Lifted produce distinct deterministic Keys events; breathing-driven changes are applied on a bar boundary; touch selects the same states; Drums/Bass events remain unchanged; Mute/Solo remains authoritative. Exact cross-device CI head `eae121da5329063f204aa206737be9661900ea18` passed CircleCI run `775af0cc-7599-48e7-9186-91ee5a877b80` with 441/441 total Core + standard/compact unit/UI executions and zero failures. This does not waive physical-iPhone listening or genuine SmartSpectra signal proof.
