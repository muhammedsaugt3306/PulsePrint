# PulsePrint output direction — decision brief

Status: **Recommendation for user approval. Not yet a locked product decision.**  
Research checked: 2026-12-10.

## The actual product question

PulsePrint must not be a camera scanner, vitals dashboard, AI wallpaper generator or decorative visualizer. SmartSpectra is the sensing input; the product must deliver a real creative experience and an artifact a person wants to replay, keep, remix or share.

The strongest proposed product promise is:

> **Make a short piece of music using your body's natural rhythm — no instrument or music-production skills needed.**

PulsePrint becomes a small, playful music instrument/game. A short, consensual camera session supplies live pulse and breathing signals. The app turns those signals into a musically structured loop locally on the iPhone. The user chooses the sound palette and makes a few simple arrangement choices. The result is an original audio loop plus a designed cover card, ready to replay, remix and share.

This is a creative toy / micro-instrument, not a wellness monitor. It makes no claims about mood, stress, personality, diagnosis or health.

## Three directions compared

### A. Loop Lab — body-made music loop (recommended)

**User promise:** Make a short original beat from your own live rhythm.

Experience:
1. Choose one of a few authored sound kits (for example: Wood & Wire, Glass Circuit, Tape Room). These are instrument palettes, not mood or health labels.
2. Start a short live take. The app shows a compact music-making interface, not a medical scan screen.
3. Use valid pulse waveform/rate and breathing waveform samples to shape the composition.
4. After capture, make one or two simple arrangement choices or add a hand-tapped accent. Do not require touch during measurement.
5. Listen to the finished loop, save it, remix it with another kit, or share it.

**Result:** An original 15–25-second musical loop, a clean cover card, a replay button and a shareable audio/video export. Example (illustrative only, not real SDK output): “Take 014 — Glass Circuit”: a warm low rhythmic layer, a breath-shaped sustained pad, a bright pluck motif and two user-placed accents.

**Why it can work:** The result is audible and immediately understandable. People do not need to interpret an abstract image or know what a vital sign means. They can use the loop as a short creative sound, social intro, ringtone candidate or personal musical souvenir. Different sessions, kits and arrangement choices give a reason to return.

**Main risk:** Audio must sound genuinely good. A technically correct but unpleasant random loop will not create repeat use. We need a small authored sound library, musical constraints (key/scale, tempo bounds, rhythm quantization), and listening tests.

### B. Drift — a slow, signal-shaped mini-game / sound postcard

**User promise:** Create a short journey through a changing sound world.

Experience: the user chooses a scene (for example, a paper boat crossing a river); breathing changes the flow and pulse waveform adds rhythmic events. The user makes a few choices at checkpoints.

**Result:** A short replayable journey with a route/map and a 15–25-second ambient sound postcard.

**Why it can work:** More game-like and atmospheric than a pure visualizer. A memorable scene could be shareable.

**Why it is not first choice:** SmartSpectra's pulse rate is a 12-second average and breathing rate/waveform confidence needs about 30 seconds. That is not a reliable low-latency control surface for a reflex arcade game. The game would need to be slow and turn-based, and the output may feel like a novelty scene rather than something users want to keep.

### C. Living Print — collectible signal artwork

**User promise:** Make a unique visual print from a live session.

**Result:** A designed still/animated poster with replay and gallery.

**Why it can work:** Clear visual output and straightforward export.

**Why it is not first choice:** It risks looking like a generic AI-generated abstract image. The value can collapse into “I scanned and got a pretty blob,” with little user agency or reason to return. This should not be the core product. A restrained cover card can accompany the music loop, but the artwork should not be the product itself.

## Decision recommendation

Proceed with **Loop Lab** as the V1 direction, subject to user approval and a real sound-quality prototype.

It is the best match for:
- a semi-game / interactive experience;
- a result people can immediately play and share;
- a repeatable creative loop;
- a product that makes sense without the contest;
- an SDK integration that can be demonstrated clearly.

Do not start a fast-twitch rhythm game. The SDK's measurement windows make that an avoidable reliability problem. Make the game about shaping a composition, not reacting to millisecond-perfect sensor events.

## Grounded signal-to-music mapping

SmartSpectra's current documentation lists:
- pulse rate: a 12-second average with confidence;
- relative arterial-pressure waveform: waveform shape over time, in arbitrary units; it is not blood pressure;
- breathing rate: a 30-second average with confidence;
- upper/chest and lower/abdominal breathing waveforms, with confidence derived from the breathing model;
- blink detection as a binary face event.

Proposed mapping to test:
- **Pulse waveform:** rhythmic accents / texture and timing variation. Treat it as a relative waveform input, not literal audio of a heartbeat and not a blood-pressure reading.
- **Pulse rate:** slow, bounded adjustment of a musical parameter (such as density or a tempo band), not one exact musical beat per detected pulse.
- **Breathing waveform:** slow phrase swell, filter movement or sustained-layer dynamics, only after confidence is valid.
- **User taps:** explicit, reliable arrangement/one-shot choices after measurement. Do not force users to tap or move during capture.
- **Blink:** optional experiment only. Do not make the core loop depend on intentional double-blinks until physical-device tests prove they are reliable and controllable.
- **Facial-expression classifications:** not needed for V1 and must not be interpreted as emotion, personality or mental state.

Never convert a missing/low-confidence signal into fabricated values. A missing new rate sample is not automatically a lost session; retain the latest valid sample according to an explicit freshness policy.

## Proposed first playable loop

1. **Choose a kit:** select from three carefully authored instrument palettes; preview each.
2. **Make a take:** position the phone once, consent, then let the short capture run. Target duration is provisional (roughly 35–45 seconds to allow the breathing window); validate on the device. During capture, show the musical arrangement taking shape rather than a scanning progress dashboard.
3. **Shape it:** after capture, choose a small number of accents or a variation. Keep the editing interaction simple enough for a non-musician.
4. **Play it:** listen to the finished loop immediately.
5. **Keep or share:** save locally, export audio and a designed cover/video card, or remix using a different kit.

No medical score, no “stress level”, no emotion label, no leaderboard ranking of physiology, and no forced breathing exercise.

## Output quality gate

Before calling the renderer good:
- create at least 10 outputs from different real device sessions;
- listen on phone speakers and headphones;
- ask at least five people who did not build the app to choose which loops they would replay or share;
- compare the result against a manually authored reference loop;
- confirm different sessions sound recognisably different but still musical;
- confirm the user's arrangement choices make an audible difference;
- reject any output that sounds random, harsh, repetitive or unfinished.

Do not claim users want this until these tests support it.

## UI direction

The app should feel like a small, well-made groovebox / sampler, not a medical dashboard or AI concept mockup:
- restrained, native iOS layout;
- tactile pads, a compact step/arrangement grid and a clear playhead;
- a few excellent sound choices, not a large settings panel;
- strong typography and purposeful spacing;
- simple neutral surfaces with one deliberate accent;
- no gratuitous neon, glassmorphism, floating cards or decorative particles;
- show the creative result, not raw vitals, in the main experience.

Possible primary surfaces:
1. Home / My Loops.
2. Sound Kit selection.
3. Make a Take (brief consent/positioning is a state in the flow, not necessarily a separate destination).
4. Arrange / Shape.
5. Your Loop (play, save, remix, share).

A technical Signal Inspector can remain a developer/judge surface, separate from normal navigation.

## APIs and implementation boundary

**No external music-generation API is required or recommended for V1.**

Use Apple's native AVFAudio / AVAudioEngine for audio generation, scheduling, mixing, sampler playback and effects. Use authored original sounds or properly licensed local samples. Generate the cover card with native SwiftUI/Core Graphics. Export using native iOS file/share mechanisms.

Required external service:
- Presage SmartSpectra Developer account and iOS SDK credentials/configuration.

Development can begin with the Presage API-key quickstart, but a key compiled into an IPA can be extracted. Keep the development build private and the key out of Git/logs. Evaluate Presage OAuth and App Attest before public production distribution. No PulsePrint-owned backend is required for local-only creation, saved loops and native sharing.

Do not add Suno/Udio/ElevenLabs/OpenAI/LLM Insights or a cloud music API for V1. That would add cost, nondeterminism, licensing and privacy disclosure without being necessary for the core experience.

## Infrastructure note (checked 2026-12-10)

The existing Termalin host is already serving LivePersona and other applications and has a critical root-disk alert at approximately 96% usage. Do not deploy a new PulsePrint service there until storage and isolation are reviewed.

The `promptologoy.com` zone is already routed through the Cloudflare Tunnel. If a backend is genuinely needed later, use a new isolated hostname such as `pulseprint-api.promptologoy.com`, a separate container/process and separate database/schema. Do not reuse the existing LivePersona API hostnames or ports. The current V1 does not need this backend.

An admin dashboard is deferred. It is not needed to validate the creative experience or submit the contest entry. If later required, keep it on a separately protected admin hostname or a private internal site; do not expose it publicly by default.

## Official references

- SmartSpectra capabilities and signal timing: https://smartspectra.presagetech.com/docs/
- SmartSpectra Swift Quick Start: https://smartspectra.presagetech.com/docs/swift/
- SmartSpectra payload schema: https://smartspectra.presagetech.com/docs/data-types/
- Presage Developer Portal: https://physiology.presagetech.com/auth/register
- Apple AVAudioEngine: https://developer.apple.com/documentation/avfaudio/audio-engine
- Apple Developer account and device testing: https://developer.apple.com/help/account/basics/about-your-developer-account/
