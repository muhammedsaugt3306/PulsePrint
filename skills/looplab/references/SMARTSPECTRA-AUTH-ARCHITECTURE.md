# Loop Lab — centralized SmartSpectra authentication architecture

Status: **Provisional architecture decision — 2026-12-14. No custom credential broker is implemented.**
Owner: Loop Lab product owner.
Target: physical-iPhone proof and a credible public progress post by **2026-12-20**.

## Product requirement

Loop Lab must use one administrator-managed Presage service identity for the app. End users must never be asked to register with Presage, paste an API key, configure an SDK credential, or complete a technical authentication flow.

The user experience must:
- open directly to Home without a Presage login, API-key form, or blocking authentication spinner;
- keep music creation and touch-only play available even when Presage is offline or unavailable;
- request camera permission and start sensing only after explicit user intent;
- perform provider authentication quietly as part of the explicit sensing-start operation;
- recover from transient network/authentication failures using the existing bounded retry policy;
- never include the permanent Presage API key in a public IPA, public repository, public CI artifact, log, or client response.

## Verified SmartSpectra v3.5.0 integration facts

The public Swift SDK documents two authentication modes:

1. **API key:** the app sets sdk.config.apiKey. This is the development fallback. A key embedded in an IPA is extractable, so it is not an acceptable shared production credential.
2. **Presage OAuth:** the SDK reads the app-specific PresageService-Info.plist. The documented configuration includes IS_OAUTH_ENABLED, CLIENT_ID, SUB, and optional BUNDLE_ID. OAuth takes precedence over an API key. Presage describes OAuth as the production-suitable option because it avoids hard-coding the API key.

The OAuth plist is app configuration, not the master API key. Presage's service performs the authentication; App Attest proves the registered iOS app/device identity. The SDK documentation requires a supported physical device and correctly provisioned App Attest capability.

The public v3.5.0 Swift configuration surface documents sdk.config.apiKey, metric selection, camera selection, and image-output configuration. It does **not** document a custom token-provider hook, custom authentication endpoint, or a supported way to direct the SDK's Presage authentication traffic through a Loop Lab endpoint.

Official references:
- https://presagetech.com/docs/smartspectra-sdk/swift
- https://presagetech.com/docs/smartspectra-sdk/swift/option-1-api-key
- https://presagetech.com/docs/smartspectra-sdk/swift/option-2-oauth
- https://presagetech.com/docs/smartspectra-sdk/swift/migration-guide
- https://presagetech.com/docs/smartspectra-sdk/mcp-server
- https://developer.apple.com/help/account/reference/supported-capabilities-ios/
- https://developer.apple.com/help/account/basics/about-your-developer-account/

## Decision

### Preferred production path: Presage OAuth

Use one Presage app registration for:
- Bundle ID: com.looplab.ios;
- the actual Apple Team ID used to sign the app;
- Presage sandbox for private development testing, where permitted;
- production registration for a properly signed distribution build.

The app receives only the app-specific OAuth configuration expected by the SDK. No user enters a key. No Loop Lab backend needs to hold or return the Presage master API key. Presage manages the provider-side authentication.

This is the closest supported implementation of the requested shared-credential experience and avoids creating a second authentication system.

### Custom Loop Lab credential broker: blocked pending Presage confirmation

The product owner requested an administrator-only backend field for a centrally stored Presage API key. Do not implement an endpoint that returns that key to the iPhone, even briefly. Returning the master key would merely move the exposure from the IPA to a network response; it would still be recoverable by a modified client.

A custom broker is acceptable only if Presage confirms a supported server-side exchange that:
1. keeps the master API key exclusively on the server;
2. issues a short-lived, scoped credential or session token;
3. has an SDK-supported way to consume that credential without setting the master API key in the app;
4. supports rotation, revocation, rate limits and abuse controls;
5. does not require Loop Lab to proxy raw camera frames.

No such token-exchange/custom-auth hook is documented for the pinned Swift SDK. Until Presage confirms one, the custom broker is not a viable implementation target.

Do not reverse-proxy private SDK endpoints, intercept TLS, imitate undocumented authentication calls, or send camera frames through Loop Lab infrastructure as a workaround. Those options are unsupported and would introduce latency, privacy and maintenance risks.

### Development path before 2026-12-20

To avoid blocking genuine physical-device proof on App Attest enrollment or a paid Apple membership, use the existing private API-key provisioner only for a controlled owner-device test:

- start from the verified, public, key-free Build 304 IPA;
- provision the key locally using tools/provision_smartspectra_ipa.py and its hidden prompt/local environment input;
- re-sign/install privately with the owner's available Personal Team workflow;
- use the private build only on the owner's test device;
- never upload, publish, share or commit the credentialed IPA;
- rotate the Presage key if the private artifact is lost or shared.

Apple's free Personal Team supports limited on-device testing with provisioning that expires after seven days. App Attest availability is membership/capability-dependent; do not assume the free Personal Team can provision the App Attest entitlement. Verify the actual signing profile and DCAppAttestService.shared.isSupported on the physical iPhone. If it cannot, the private API-key build remains a development/demo proof path, not a production distribution architecture.

## App startup and authentication UX

- Cold launch/Home: no Presage network request, no camera request, no authentication spinner, no user account.
- Sound Kit and touch-only Live Jam: fully usable without Presage authentication.
- Camera Setup: explain camera purpose and consent before the system permission prompt.
- Explicit "Enable camera sensing": after permission, the SDK performs its supported authentication and starts capture. Show concise, human-readable setup state only on this path.
- While authentication/signal warm-up is happening, keep the authored base groove available. Do not block the entire app.
- Keep network/API connection errors distinct from camera permission, framing validation and biometric warm-up.
- Use the existing bounded startup retry/backoff and fail back to touch-only play.
- Do not silently start or restart camera sensing on launch, background return, saved-loop replay, remix or export.

The existing implementation already resolves the local authentication configuration only inside AppCoordinator.startProductionSensing(), after explicit user action. Preserve this privacy-first boundary.

## Admin and backend boundary

A Loop Lab backend may later provide admin controls, app configuration, feature flags, entitlement/rate-limit policy or non-sensitive service health. It must not become a place where clients can retrieve the Presage master key.

If Presage confirms a supported server-side exchange, add a narrowly scoped secret-management service with:
- admin-only write access and MFA;
- secret-manager/environment storage, not plaintext database fields;
- audited rotation and revocation;
- per-install/per-device short-lived sessions;
- request authentication, rate limiting and abuse monitoring;
- no camera frames, raw biometric streams or persistent signal histories;
- no secrets in application logs or error payloads.

Until that provider contract exists, do not create a backend solely to store an API key that the pinned SDK cannot safely consume.

## Presage questions that must be answered before reconsidering a custom broker

1. Does SmartSpectra Swift v3.5.0 support a documented server-side API-key exchange that returns a short-lived token accepted by the iOS SDK, without exposing the master API key?
2. If not, does Presage offer a supported custom authentication endpoint/token-provider API for SDK customers?
3. Is App Attest mandatory for iOS OAuth, and can the OAuth sandbox be used with a free Personal Team? If not, what supported private-development authentication path does Presage recommend?
4. Can one OAuth app registration serve all end-user installs of com.looplab.ios, with each installation authenticated by its own App Attest identity?
5. What account-level usage, concurrent-session, rate-limit and redistribution terms apply to a single app registration used by all app users?

## Acceptance criteria

- [ ] End users are never asked for a Presage API key.
- [ ] Home cold launch performs no Presage authentication/network request and starts no camera.
- [ ] The permanent Presage key is absent from public source, public CI, public IPA and client responses.
- [ ] The selected authentication mode is supported by the pinned SDK and verified on a physical iPhone.
- [ ] Provider authentication occurs only on the explicit sensing-start path.
- [ ] Authentication/network failure never blocks touch-only music.
- [ ] Retry is bounded; background/exit stops sensing; returning does not silently restart it.
- [ ] Public privacy disclosure matches the actual provider traffic and camera lifecycle.
- [ ] Any custom broker is implemented only after Presage documents and confirms the token-exchange contract.

## Pre-December-20 execution target

- **Dec 14–15:** settle the supported authentication route; prepare a private owner-device build without changing the public key-free artifact.
- **Dec 16–17:** physical iPhone install, camera consent, real SmartSpectra startup, pulse/breathing acquisition and sanitized evidence.
- **Dec 18–19:** prove at least one genuine signal causes a repeatable visible and audible musical change; tune fallback and record a short continuous demo.
- **Dec 20:** publish a progress post only for behaviour actually demonstrated. If physical signal causality is not yet proven, publish an honest development update, not a claim that the live feature is finished.

The contest deadline remains 2026-12-27 at 11:59 PM PST. The December 20 post is an intermediate public milestone, not the final submission.
