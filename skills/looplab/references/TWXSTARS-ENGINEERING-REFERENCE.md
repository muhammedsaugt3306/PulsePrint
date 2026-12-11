# TWXstars mobile engineering reference

Audit date: 2026-12-09  
Reference repository: [rahmon-tech/twxstars](https://github.com/rahmon-tech/twxstars) (private)  
Flutter app root: `TwXstars/`  
Latest inspected main commit: `b4e6ba74`

This is a transfer of engineering lessons and tested product behavior, not a source-code port. Loop Lab is native Swift/SwiftUI; Flutter widgets, providers and plugins are not copied into it.

## What was inspected

- Flutter app README, dependency manifest, app bootstrap and theme.
- Home shell and `home_tab_navigation.dart`, For You feed, media cards, image cache, search, photo/reel viewers, video preloader and controller cache.
- Feed/network/video services, cache and lifecycle helpers.
- iOS AppDelegate, Info.plist, Podfile, Xcode project settings.
- Codemagic iOS workflows.
- UI/functional tests including `for_you_navigation_test.dart` and `viewer_discovery_states_test.dart`, and the phased UI/UX, performance and release notes under `docs/`.

The Flutter app contains the actual product UI in Dart. The iOS `AppDelegate.swift` is only the standard Flutter plugin registration bridge; it is not a separate native iOS UI implementation.

## Proven patterns worth carrying into Loop Lab

### 1. Cache-first and continuity-first experience

References:
- `TwXstars/lib/screens/for_you_screen.dart`
- `TwXstars/lib/services/feed_cache.dart`
- `TwXstars/lib/screens/influencer_home_screen.dart`
- `test/functional/for_you_navigation_test.dart`

Transferable lessons:
- Show useful existing state immediately when it is safe to do so; refresh quietly in the background.
- Do not replace a working screen with a spinner during every background request.
- Preserve a user's place and current state when moving between areas or returning from an interruption.
- Make explicit refresh a user action, not an accidental side effect of every resume/tab return.
- Keep first-load, background-refresh, empty, offline and error states distinct.

Loop Lab application:
- Reopening the app should show the local print collection immediately.
- A saved print should open without network access.
- An interrupted camera session should be handled explicitly; do not silently restart the camera.
- SmartSpectra authentication/network state must be shown separately from the local creative workspace.

### 2. Stale work must not overwrite current work

References:
- `TwXstars/lib/screens/for_you_screen.dart`
- `TwXstars/lib/screens/search_screen.dart`
- `docs/flutter-functional-ux-phase4.md`
- `docs/flutter-explore-filter-recovery-phase8.md`

Transferable lessons:
- Use request/session generation identifiers so a late response from an old query, filter or session cannot update the current screen.
- Invalidate old work immediately when the user's intent changes, including when a field is cleared.
- Debounce high-frequency user input, but do not confuse debounce with cancellation or stale-result protection.
- Test races with controlled futures, not only happy-path screenshots.

**Source-review caveat (current TWXstars main `b4e6ba74`):** `search_screen.dart` uses a per-edit `_searchGeneration` that increments on every edit, including clears, and rejects late success/error results unless the generation still matches. `for_you_screen.dart` uses `mounted` and loading-state guards plus a refresh snapshot, but does not implement the same per-request generation token. Do not treat its feed loader as a complete stale-response reference or port it wholesale; use the stronger generation/cancellation contract for Loop Lab.

Loop Lab application:
- Every capture session gets a unique session ID/generation.
- Stopped, cancelled, backgrounded or superseded sessions cannot deliver stale metric events into a new print.
- Renderer events must be rejected once their session is no longer active.
- Camera/SDK start and stop must be idempotent and guarded against double taps.

### 3. Resource ownership and lifecycle are product features

References:
- `TwXstars/lib/services/video_controller_cache.dart`
- `TwXstars/lib/screens/reel_viewer_screen.dart`
- `TwXstars/lib/main.dart`
- `TwXstars/lib/utils/memory_limit_observer.dart`

Transferable lessons:
- Expensive native resources need one clear owner.
- Pause resources when a screen is covered or the app leaves the foreground.
- Dispose listeners, timers, subscriptions and controllers deterministically.
- Bound concurrency rather than allowing an unbounded number of heavy native instances.
- Prefetch only when the user's interaction makes the next resource likely to be needed.

Loop Lab application:
- One service owns the SmartSpectra camera/session for the entire app.
- Do not create camera sessions from individual SwiftUI views.
- Stop sensing on cancellation and when the app is no longer active; release the camera before navigation to unrelated screens.
- Do not do camera start/stop, frame processing, file I/O or heavy artwork generation on the main actor.
- Do not build a background-camera feature for V1.
- Preserve the useful principle of a resource budget, but do not copy the three-video-decoder limit literally.

### 4. Smoothness comes from preparing work before the user needs it

References:
- `TwXstars/lib/services/video_preloader.dart`
- `TwXstars/lib/services/video_controller_cache.dart`
- `TwXstars/lib/widgets/smart_image.dart`
- `TwXstars/lib/services/api_service.dart`

Transferable lessons:
- Preload likely-next content only when justified by user intent.
- Use display-sized image decoding rather than decoding every image at source resolution.
- Use bounded caches with an explicit eviction policy.
- Move expensive JSON parsing away from the UI thread.
- Use request timeouts and bounded retry/backoff; do not let the UI wait forever.
- Use placeholders and clear failure states instead of blank regions.

Loop Lab application:
- Precompute the artwork's static geometry and palettes before the live session.
- Keep signal-to-visual mapping lightweight and incremental.
- Render a final still at export resolution off the UI path where possible.
- Keep the live canvas responsive even if a background export or local save is running.
- Avoid unnecessary image/video/network dependencies; Loop Lab has no media feed.

### 5. UI continuity and accessibility are measurable contracts

References:
- `TwXstars/lib/widgets/custom_bottom_nav_bar.dart`
- `TwXstars/lib/widgets/media_card.dart`
- `TwXstars/lib/widgets/viewer_overlay.dart`
- `docs/flutter-ui-phase1.md`
- `docs/flutter-ui-phase2.md`
- `docs/flutter-ui-phase3.md`
- `docs/flutter-for-you-profile-phase5.md`
- `docs/flutter-feed-auth-phase6.md`
- `docs/flutter-explore-phase7.md`
- `docs/flutter-explore-filter-recovery-phase8.md`

Transferable lessons:
- Preserve working action callbacks and gesture ownership when changing presentation.
- Keep tap targets comfortably sized even when the visible control is visually compact.
- Support safe areas, keyboard appearance, text scaling and narrow widths rather than relying on one mockup size.
- Use semantic labels/hints for controls; don't add nested gesture handlers that compete with the parent.
- Make empty, offline, unavailable and loading states readable and actionable.
- Avoid layout jumps when labels or selected options change.
- Keep navigation state alive where continuity matters.

Loop Lab application:
- Native iOS controls and navigation should feel familiar, not custom for its own sake.
- The creative canvas can be custom; surrounding controls should use restrained native conventions.
- Test VoiceOver, Dynamic Type, Reduce Motion, safe areas, portrait sizes and dark/light appearance.
- Do not rely on colour alone to communicate camera readiness or signal availability.

## Test strategy to adopt

References:
- `TwXstars/test/support/ui_fixture.dart`
- `TwXstars/test/functional/for_you_navigation_test.dart`
- `TwXstars/test/ui/for_you_media_cards_test.dart`
- `codemagic.yaml`

Useful practices:
- Inject loaders/builders so tests exercise real screen logic without network/cache/provider calls.
- Use controlled futures to reproduce stale responses and races.
- Keep UI tests deterministic and independent of remote fonts/assets.
- Test actual state preservation, not merely that a widget exists.
- Run static analysis and focused tests before producing the iOS artifact.
- Treat a successful compile as a build gate, not proof of device smoothness.

Loop Lab test layers:
1. Unit tests for signal normalization, session IDs, blink/double-blink recognition and mapping.
2. Deterministic renderer tests using recorded synthetic fixtures (not fake live SDK claims).
3. SwiftUI tests for all states with fake SignalProvider and local artwork store.
4. Physical-device SmartSpectra tests for real camera/SDK values and interruptions.
5. Profiling on the actual iPhone for frame pacing, thermal behavior, memory and battery.
6. End-to-end tests for create → result → replay → save → gallery → reopen.

## iOS-specific findings in TWXstars

- `TwXstars/ios/Runner/AppDelegate.swift` is the standard Flutter plugin registration.
- `Info.plist` has Photos read/add descriptions but no camera usage description; TWXstars is not a camera-sensing reference.
- The Flutter app's UI/business logic is Dart, not SwiftUI.
- `Podfile` declares iOS 14.0, while the checked-in Xcode project build settings declare iOS 18.0; the README says iOS 13+. These are inconsistent and must not be copied.
- The iOS folder's recent history is much quieter than the Dart app history; most product work is Flutter-side.
- Codemagic has separate iOS development and paid TestFlight workflows. The development workflow is an unsigned/no-codesign path; the TestFlight workflow uses signing assets and App Store Connect.
- CI uses Flutter stable and Xcode 16.4 in the inspected configuration.
- `pubspec.lock` is ignored by the repo's root `.gitignore`, so dependency resolution is not fully pinned by the checked-in Flutter app manifest. Loop Lab must pin its Swift package version and commit `Package.resolved`.

## Patterns NOT to copy blindly

- Do not copy the large, monolithic `ApiService` into Loop Lab. Use small, single-purpose services/protocols.
- Do not copy app-wide singleton state for every feature. Give the camera/session a clear owner and inject dependencies.
- Do not copy forced navigation-stack pruning from `MemoryLimitObserver`; normal SwiftUI navigation and deterministic resource cleanup are preferable.
- Do not copy video decoder counts, feed pagination thresholds, 8,000-pixel prefetch margins, retry intervals or image cache sizes as Loop Lab constants. Those values belong to a different media workload and must be profiled for this app.
- Do not copy ads, Firebase Analytics, push notifications, subscription/paywall, account/auth, media feed, background audio/video, or server handshake features.
- Do not copy the old Flutter visual language literally. Reuse its attention to layout contracts, touch/accessibility, continuity and testing—not its component styling.
- Do not treat comments, source code or CI configuration as proof of current device performance. Re-run the relevant tests and profile the actual Loop Lab build.

## Loop Lab-specific engineering rules derived from this audit

1. Keep the camera/SmartSpectra service outside SwiftUI view bodies.
2. Use one serial/actor-owned capture lifecycle and one active session at a time.
3. Keep high-frequency measurements out of broad app-wide observable state; publish only the reduced state needed by the visible experience.
4. Do CPU-heavy rendering and image encoding away from the main actor.
5. Use bounded in-memory buffers and explicit cleanup.
6. Save only user-requested artifacts. Do not save camera frames or raw physiological streams by default.
7. Store the finished artwork and small metadata locally; decide separately whether replay needs a compact visual-event recording.
8. Make cancellation, camera interruption, permission denial, low signal quality, SDK/network/auth errors and save failures first-class UX states.
9. Every bug fix gets a regression test where practical.
10. Performance claims require Instruments/device evidence, not visual impression.

## Reference links

- [TWXstars Flutter app README](https://github.com/rahmon-tech/twxstars/blob/main/TwXstars/README.md)
- [App bootstrap](https://github.com/rahmon-tech/twxstars/blob/main/TwXstars/lib/main.dart)
- [Home shell](https://github.com/rahmon-tech/twxstars/blob/main/TwXstars/lib/screens/influencer_home_screen.dart)
- [For You feed/cache](https://github.com/rahmon-tech/twxstars/blob/main/TwXstars/lib/screens/for_you_screen.dart)
- [Search generation/debounce](https://github.com/rahmon-tech/twxstars/blob/main/TwXstars/lib/screens/search_screen.dart)
- [Video resource cache](https://github.com/rahmon-tech/twxstars/blob/main/TwXstars/lib/services/video_controller_cache.dart)
- [Image cache/resolution](https://github.com/rahmon-tech/twxstars/blob/main/TwXstars/lib/widgets/smart_image.dart)
- [iOS project settings](https://github.com/rahmon-tech/twxstars/tree/main/TwXstars/ios)
- [Codemagic workflows](https://github.com/rahmon-tech/twxstars/blob/main/codemagic.yaml)
- [UI phase 1](https://github.com/rahmon-tech/twxstars/blob/main/docs/flutter-ui-phase1.md)
- [UI phase 2](https://github.com/rahmon-tech/twxstars/blob/main/docs/flutter-ui-phase2.md)
- [Phase 6 feed continuity](https://github.com/rahmon-tech/twxstars/blob/main/docs/flutter-feed-auth-phase6.md)
- [Phase 8 race/scroll recovery](https://github.com/rahmon-tech/twxstars/blob/main/docs/flutter-explore-filter-recovery-phase8.md)


## Mandatory screen-design companion

For every Loop Lab screen or UI/UX change, read references/TWXSTARS-UIUX-RULES.md and complete references/UI-UX-QUALITY-GATE.md. Inspect the relevant TWXstars phase documents and source/tests, then record the transferable lessons used. The companion document makes this review compulsory across future chats and automated runs.


## Appearance testing rule carried into Loop Lab

TWXstars' UI verification includes both light and dark appearances rather than trusting the simulator's inherited setting. Loop Lab's M02 UI-test fixture now sets `XCUIDevice.shared.appearance` before every launch (light by default) and adds explicit dark-appearance audits for Home, Your Loop, Sound Kit, Readiness and Live Jam. This makes the visual test matrix reproducible across Bitrise workers.
