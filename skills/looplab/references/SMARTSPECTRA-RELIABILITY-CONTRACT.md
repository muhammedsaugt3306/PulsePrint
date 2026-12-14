# Loop Lab — SmartSpectra Reliability Contract

Status: PRODUCT + ENGINEERING DECISION
Date: 2026-12-14

## Why this is mandatory

SmartSpectra measurement authenticates online. Loop Lab therefore has to distinguish:

1. camera permission / framing problems;
2. online SDK authentication or startup problems;
3. genuine biometric warm-up time;
4. a running session that later loses the SDK/service connection.

The UI must never collapse those into one endless "Finding pulse…" state.

## Connection state contract

### A. Before user consent

- Camera is off.
- No SmartSpectra session starts automatically.
- No background retry is allowed.

### B. User taps Enable camera sensing

Loop Lab begins a bounded startup sequence.

Production policy:
- maximum start attempts: **3**;
- each reset + camera bind + SDK start attempt: **7 seconds maximum**;
- retry delay after attempt 1: **450 ms**;
- retry delay after attempt 2: **1.2 s**.

The UI must show the current attempt, for example:
- Connecting 1/3
- Retrying 2/3
- Retrying 3/3

Touch-only play remains available while the connection is being established.

### C. Retry classification

Retry automatically only when the SDK reports a transient/retryable startup problem:

- startup timeout;
- network error;
- server error;
- retryable processing failure;
- retryable unknown startup failure.

Do not automatically retry:

- missing API credential;
- authentication failure;
- configuration failure;
- exhausted credits;
- unauthorized metric;
- unavailable camera input;
- invalid SDK state;
- malformed frame/timestamp conditions;
- any SDK failure explicitly marked non-retryable.

Those failures should surface immediately with an understandable recovery action.

## Bounded stop/reset

Stopping sensing must also be bounded.

Loop Lab gives the SDK approximately **2 seconds** to return to idle before failing the stop/recovery operation.

If SDK teardown does not settle:
- do not spin forever;
- do not start a second camera session on top of the first;
- keep the music playable with touch controls;
- expose Retry sensing after the current attempt has ended;
- never report that sensing is live when SDK state is unresolved.

## Signal warm-up is not a network failure

A connected/running SmartSpectra session may need time before pulse and breathing-rate estimates become usable.

Therefore:

- valid framing unlocks the sensing jam;
- pulse/breath are not required before music starts;
- missing rates do not stop the groove;
- the user can keep using touch controls;
- after about **8 seconds**, the UI may indicate that signals are warming up;
- after about **20 seconds**, replace generic "Finding…" with a clearer slow-warm-up message;
- do not restart SmartSpectra merely because pulse or breathing is still warming up.

A missing biometric estimate and a failed service connection are separate states.

## Runtime disconnect behavior

If an already-running SmartSpectra session fails:

- stop making signal-driven music claims immediately;
- preserve the local audio groove;
- preserve touch Light / Steady / Full controls;
- show that sensing needs attention;
- offer explicit Retry sensing;
- do not silently restart the camera after the app returns from background.

Automatic retries are for the explicit foreground startup attempt. Background return still requires explicit user intent.

## Camera/framing behavior

Framing validation is local session readiness, not proof that pulse/breath estimates exist.

Examples:
- no face → "Move your face into view"
- chest missing → "Include your upper chest"
- excessive movement → "Keep steadier"
- validation OK → camera setup may continue

The setup screen must not show an indefinite connection spinner for a framing problem.

## Consistency guarantees

At all times Loop Lab must satisfy:

1. At most one app-owned SmartSpectra camera session.
2. One visible connection state that matches the SDK state.
3. No fake pulse, breath or expression values.
4. No stale sample used after the freshness window.
5. No signal-driven audio change unless the sample is fresh, stable and validated.
6. Audio continues independently if sensing is unavailable.
7. Touch controls remain responsive through API/network failure.
8. Stop/retry cannot wait forever.
9. Backgrounding stops sensing and cancels the active ownership path.
10. Returning foreground never silently restarts camera sensing.

## Acceptance scenarios

Before M03/M05 physical acceptance, test:

- normal online startup succeeds on attempt 1;
- temporarily unavailable network visibly retries and then recovers;
- all 3 startup attempts fail and UI reaches a finite recovery state;
- bad/expired credential fails without repeated retries;
- exhausted credits fail without repeated retries;
- valid camera framing with slow pulse still allows Live Jam;
- pulse appears later and begins controlling Drums without restarting;
- breathing appears later and begins controlling Keys without restarting;
- runtime service failure leaves music and touch controls usable;
- explicit Retry re-establishes one clean session;
- background during connect/start cancels ownership and does not auto-restart;
- repeated start/stop/retry cycles never create duplicate callbacks or camera ownership.

## Product rule

The user should never have to wonder whether Loop Lab is:

- connecting,
- retrying,
- positioned incorrectly,
- warming up a biometric signal,
- live,
- or failed.

Those states must be visually and behaviorally distinct.
