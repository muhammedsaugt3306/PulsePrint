# M04 physical-iPhone listening and lifecycle checklist

Status: **Required manual gate. Simulator CI cannot close these items.**
Date: 2026-12-12.

Use the first verified Release IPA built from the green M04.4 source commit. Do not use a Debug IPA for this gate.

## A. Install and identity

- Install/resign the unsigned Release IPA through the normal sideload path.
- Confirm the app launches repeatedly without a crash.
- Confirm the build/version displayed by the package manifest matches the tested release candidate.
- Confirm the flow is New Jam → Afro Groove → Readiness.
- Do not enable or claim SmartSpectra sensing during this audio-only gate.

## B. Sound Kit auditions

Listen on the iPhone speaker first, then wired/Bluetooth headphones if available.

For each Preview action:

- Drums / percussion is audible and recognisably rhythmic.
- Bass is audible, not distorted and musically compatible with the groove.
- Keys / melody is audible and not painfully bright/harsh.
- Only one preview plays at a time.
- Tapping Stop/cancelling ends it promptly.
- Switching to another instrument does not leave the prior preview underneath.
- Leaving Sound Kit stops preview.
- Backgrounding Sound Kit stops preview.
- No preview auto-resumes after an interruption.

Record any issue as: instrument, output route, what was heard, and whether it reproduces.

## C. Full eight-bar groove

Choose **Play without camera**.

Verify:

- Camera state says **Off — touch only**.
- The real groove starts; no sensor values appear.
- Percussion, bass and keys are all audible.
- The displayed bar advances from 1 through 8 using the real audio clock.
- Let at least three complete loop iterations play.
- Listen specifically across bar 8 → bar 1 for a click, silence gap, doubled attack, timing jump or cut note tail.
- Check whether the groove feels coherent enough to replay without any live sensing.

The screen bar number is a diagnostic projection only. Audible timing is the acceptance criterion.

## D. Pause / Resume

During bars 2–6:

- Tap Pause groove.
- Audio must stop promptly.
- Wait several seconds; no hidden playback should continue.
- Tap Resume groove.
- Audio should continue from the prepared loop rather than starting an overlapping second engine.
- Repeat pause/resume at least five times.
- Back out of Live Jam; audio must stop.
- Re-enter touch-only Live Jam; exactly one groove should play.

## E. Background / foreground

While Playing:

- Send Loop Lab to background.
- No music should continue in the background for this V1 behavior.
- Return to the app.
- The UI must remain Paused or Interrupted; it must never silently claim Playing.
- Playback resumes only after an explicit Resume/Restart.

Also try leaving the app immediately while the screen still says **Starting groove**. Returning must not reveal that audio started by itself in the background.

## F. Audio interruptions and routes

Test where practical:

- invoke Siri while playing;
- receive/answer/decline a phone or FaceTime-style interruption;
- unplug wired headphones while playing;
- disconnect Bluetooth audio while playing;
- repeat route removal while already Paused.

Expected:

- playback becomes Interrupted/needs explicit restart;
- no automatic surprise resume;
- no sudden speaker blast after headphone removal;
- Restart creates one clean groove, not overlapping players.

## G. Sound quality

On speaker and headphones, listen for:

- clipping/distortion;
- harsh treble;
- muddy bass;
- weak or buried instrument;
- clicks at note starts/ends;
- loop seam/gap;
- rhythm that feels mechanically random;
- melody/bass clashes;
- excessive loudness changes between tracks.

Do not approve the first procedural timbres merely because they are technically audible.

## H. Extended playback

Run the touch-only groove for at least 10–20 minutes with occasional pause/resume and app switching.

Observe:

- phone heat;
- obvious battery drain;
- UI lag;
- audio glitching;
- progressive timing drift;
- memory/crash behavior.

M08 will formalize performance/thermal measurements, but serious problems discovered here block M04 acceptance.

## Acceptance record

For each run record:

- IPA build number;
- iPhone model + iOS version;
- speaker/headphone/Bluetooth route;
- Sound Kit previews: pass/fail;
- three-track full groove: pass/fail;
- bar 8 → 1 seam: pass/fail;
- Pause/Resume: pass/fail;
- background behavior: pass/fail;
- interruption/headphone removal: pass/fail/not tested;
- sound-quality notes;
- thermal/long-run notes.

M04 cannot be marked complete until physical listening evidence exists. A green simulator build proves code/regression behavior, not sound quality.
