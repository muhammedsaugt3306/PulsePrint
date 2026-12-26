# M08 — Production feel and control placement map


## 2026-12-15 product-owner-approved Facebook-style Live Jam reference

The product owner approved a specific blue-and-white Live Jam mockup and requested implementation in its exact arrangement. The two phone panels represent the **top and lower scroll positions of one Live Jam page**. The page now uses a persistent Loop Lab brand header and four real top-level destinations (Live Jam, Create, My Loops, Explore), a prominent bounded camera-preview hero, tempo/bar row, Pulse/Breath cards, latest musical move, three instrument lanes, lower Live Changes/Instrument Mix/Quick Jam Controls/Your Body Your Music sections, and a fixed Restart/Pause/Finish dock.

This supersedes the earlier no-tab-row working constraint for these four actual product destinations. It does not authorise social-feed features or copied Facebook assets/trade dress. Each destination must be real; Explore is limited to available Afro Groove content and the Control Guide until more kits exist. An active jam cannot be silently discarded or keep sensing invisibly when the user changes tabs.

The camera preview is visible by default in sensing-mode Live Jam after explicit consent, with a user-controlled hide/show option. Use only SmartSpectra 3.5.0's SDK-owned imageOutput; do not start a second camera session, save frames or show a fake preview. Touch-only mode shows an honest camera-off hero. The complete screen/state/acceptance contract is in [LIVE-JAM-FACEBOOK-REFERENCE-SPEC.md](LIVE-JAM-FACEBOOK-REFERENCE-SPEC.md).

Status: **Active production-hardening contract.**
Date: 2026-12-14.

## Purpose

Loop Lab must feel like a native iOS music game/instrument, not a webview, dashboard or stack of forms. This map defines the interaction hierarchy for the contest path so every control has a reason, an owner and a stable place.

The causal path remains:

**camera → genuine SmartSpectra signal → validated fresh pulse/breath → musical decision → visible lane reaction → audible authored arrangement change → finished loop → replay/remix/share**

A screen can be technically correct and still fail M08 if its controls feel generic, float without ownership, double-fire, hide behind fixed chrome, or require the user to read setup prose while performing.

## Global control rules

- Native SwiftUI controls and SF Symbols only unless a demonstrated requirement needs otherwise.
- Minimum 44 pt touch target; the visible label and the tappable region must agree.
- One primary action per decision point. Secondary actions must not visually compete with it.
- Press feedback must be immediate even when the musical result is quantized to the next bar.
- Haptics are restrained, optional and owned once. Never vibrate for every SmartSpectra sample.
- Respect Reduce Motion and Dynamic Type.
- Fixed controls must never obstruct scroll content.
- State-dependent actions must expose selected/disabled/loading/error semantics truthfully.
- A control belongs beside the object it changes. Do not collect unrelated controls into a generic button wall.
- Do not preserve tutorial/setup copy once the user is already performing unless the text is an active recovery instruction.
- Destructive actions require explicit intent and must never resemble the primary creative action.
- Real audio-clock and sensing state drive visual feedback; decorative fake meters/scan lines are prohibited.

## Screen 01 — Home

Primary: **New Jam**
- Placement: dominant creation action near the main empty/library context.
- Feedback: native press feedback; light impact may be used only if physical-device tuning confirms it adds value.
- Ownership: navigation/session creation only.

Secondary:
- Saved-loop rows: full-row native buttons; open the exact loop.
- Settings & Privacy: top-level utility, visually quieter than New Jam.
- Learn the controls: secondary education route, never blocking creation.

Do not:
- turn Home into a feed;
- add social/navigation patterns copied from TWXstars;
- place multiple equal-weight creation buttons.

## Screen 02 — Sound Kit

Primary: **Continue**
- Fixed/reliably reachable after the user has selected a kit.
- Disabled until a valid kit is selected.

Selection:
- Afro Groove owns Chill / Bounce / Drive.
- Drums / Bass / Keys preview actions stay attached to the selected kit and preview one component at a time.
- Selection feedback must use the same authored session state later used by Live Jam.

Do not:
- expose voices/providers or unrelated options before they are relevant;
- make preview buttons compete visually with Continue.

## Screen 03 — Camera Setup / Readiness

Primary in sensing path: **Enable camera sensing / Continue when truly ready**
- Consent precedes camera start.
- Production Continue is enabled only for an actual running capture with validation code OK.

Alternative: **Play without camera**
- Visible and honest, but secondary to the sensing path.
- Uses the same music engine and authored musical states.

Recovery:
- positioning guidance appears only for the active validation problem;
- retry is bounded and explicit;
- API/network connection and biometric warm-up remain separate states.

Do not:
- show “Ready” because the SDK session merely started;
- silently restart camera;
- bury the touch fallback.

## Screen 04 — Live Jam

This is the primary performance surface.

Header:
- Live Jam title + Finish.
- Kit/profile, bar position, Audio state and Camera state form one compact session header.
- Status must not dominate the music.

Sensing proof:
- LIVE INPUTS appears only in sensing mode.
- Pulse maps visibly to Drums; Breath maps visibly to Keys.
- Values appear only when fresh/stable/validated.
- Latest applied musical move appears only after accepted/scheduled application.

Musical center:
- Drums lane + its Light / Steady / Full selector.
- Bass lane with Mute/Solo only; no invented pattern selector.
- Keys lane + its Soft / Open / Lifted selector.
- The 16-step lane grid remains driven by the real audio transport.

Transport:
- fixed bottom Pause / Resume / Restart Groove.
- never overlaps selectors.
- immediate pressed feedback; light haptic when enabled.

Finish:
- top performance action, medium impact when enabled.
- ends the jam and moves to result ownership; it does not pretend the loop is already saved.

Haptics:
- touch-authored selections: selection feedback;
- transport/restart sensing: light impact;
- Finish: medium impact;
- signal-driven haptics remain deferred until physical tuning proves they are sparse and useful.

Do not:
- keep touch-only tutorial callouts during performance;
- separate Drums/Keys controls into unrelated lower-page sections;
- add fake waveform or decorative sensing animation;
- make heart rate equal song tempo.

## Screen 05 — Your Loop / result

Primary before persistence: **Save** when the result is unsaved.
Primary after persistence: **Play / Pause** for the saved loop.

Secondary:
- Remix;
- Export/share;
- navigation back to library.

Destructive:
- Delete uses explicit confirmation and must never share the primary action styling.

Rules:
- saved/replay/export/remix flows never restart camera sensing;
- playback state must survive share-sheet presentation correctly;
- generated WAV is temporary and cleaned after sharing.

## Remix

Primary: **Save Remix** only after an authored remix differs from the source.

Feel selectors:
- attach directly to the musical transformation they control;
- preview uses the real deterministic composition/audio path;
- preserve original loop ownership.

Do not:
- present remix as a generic settings form;
- mutate the original in place.

## Settings & Privacy

Utility screen, not part of the performance path.

Controls:
- Appearance: Light / System / Dark.
- Haptic feedback: native toggle, default on.
- privacy/camera explanations: concise and factual.

Rules:
- changing haptics never changes musical behavior;
- no secret/API credential entry is exposed here;
- settings must not silently start camera/audio.

## TWXstars transfer boundary

Approved conceptual transfers:
- centralized haptic ownership;
- press response separated from business/state ownership;
- full-cell touch regions;
- selected-state accessibility semantics;
- narrow-width/large-text regression tests;
- stale async/session protection;
- explicit resource ownership;
- rapid/double-activation protection.

Not approved:
- Flutter code or visual styling;
- social feeds/discovery mechanics;
- navigation chrome unrelated to Loop Lab;
- feature parity for its own sake;
- equal-looking controls that obscure Loop Lab's signal-to-music model.

## M08 production-feel acceptance

A release candidate is not accepted until:
- every primary action is obvious without reading explanatory prose;
- lane selectors visibly belong to the lane they change;
- all touch targets remain reachable at narrow width and AX3;
- fixed transport never covers interactive content;
- haptics can be disabled and never double-fire;
- Reduce Motion retains clear pressed state;
- real signal effects are visible and audible without becoming a health dashboard;
- background/recovery never creates duplicate audio or sensing owners;
- physical iPhone review says the flow feels responsive and native, not merely that it passes automation.

## 2026-12-15 — Owner correction: Live Jam density and voice hierarchy

The owner tested the current screen and rejected the stacked arrangement: the top signal card, full Drums/Bass/Keys control rows and full-width Pattern/Phrase selectors compete vertically. This is a direct correction to the 2026-12-14 approved mockup, based on physical use. Keep the single native Live Jam navigation title (no duplicate in-scroll title), compact live-input strip, three compact synchronized role lanes and the Pause/Finish performance actions. Solo/Mute are icon-only with clear accessibility labels. Tapping a role opens one focused editor sheet at a time. Drums shows independent Kick, Clap/Snare, Closed Hat, Open Hat and actual kit-specific percussion lanes; Pattern controls live inside that editor. Keys phrase controls live inside the Keys editor. Bass only shows real voices and real controls. No inert or future voices are displayed.

The owner also expanded the palette scope from Afro Groove only to three targets: Afro Groove, Lo-Fi Room and Night Drive. The latter two remain unavailable until fully implemented. This correction supersedes the always-visible selector placement and the older Afro-Groove-only Explore restriction above. Full specification and acceptance: `M05.5-INSTRUMENT-VOICES-AND-PALETTES.md`.
