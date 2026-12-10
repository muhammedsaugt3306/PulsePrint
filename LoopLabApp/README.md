# LoopLabApp

Native iOS application layer for Loop Lab. This target owns SwiftUI presentation, app composition and navigation. Reusable musical/domain rules remain in the platform-independent `LoopLabCore` package.

## Structure

- `App/`: application entry point and dependency composition.
- `Navigation/`: typed routes and the single navigation/jam-start coordinator.
- `Features/Home/`: Home / My Loops presentation and its narrow presentation model.
- `Features/Destinations/`: honest route placeholders for screens not yet implemented.
- `Data/`: app-facing adapters for local persistence contracts as they are implemented.

## State and resource ownership

- `AppDependencies` is the composition root.
- `AppCoordinator` owns the navigation path and delegates session creation to the actor-isolated `JamSessionStore` in LoopLabCore.
- `HomeViewModel` owns only Home's local library presentation state.
- `LoopLibraryRepository` is the local metadata source. The M02 production adapter is intentionally empty until M07 persistence is implemented.
- No camera or audio session is started by Home or by opening a saved-loop route.

## UI test fixtures

The `--ui-testing` launch mode and its in-memory repositories are compiled only in Debug builds. They are used by the XCUITest target and are not available in Release builds. Normal app launches use `EmptyLoopLibraryRepository`; no sample loops are shipped.

## Current scope

Home is the first implemented screen. Sound Kit, Your Loop, Settings & Privacy and Control Guide are route placeholders only; they must be implemented and accepted one at a time under the M02 UI shell plan.
