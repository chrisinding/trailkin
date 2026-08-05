# TrailkinPrototype

TrailkinPrototype is the first playable foundation for a cozy, walking-powered companion adventure on iPhone. Real-world journey distance is deliberately kept behind the game fantasy: Sipo explores regional trails, brings discoveries home, and helps the player turn the Great Tree Den into a warm, living space.

The temporary product name is isolated to the Xcode target, bundle settings, and documentation so it can be replaced later.

## Current Prototype

- Five-screen first-launch flow that introduces Sipo and supports a custom companion name.
- Portrait Great Tree Den rendered by SpriteKit inside SwiftUI with blocky, self-contained placeholder art.
- Tappable Sipo with idle/tail motion, night sleep pose, reactions, dialogue, and celebration effects.
- Dawn, day, dusk, and night presentation based on local time, with DEBUG overrides.
- Winterwilds content data with Snowline Path, The Frozen Pines, and Frostpeak Ascent.
- One active route, sequential unlocks, replay, one-time blueprints, cross-route overflow, and banked end-of-chain distance.
- One deterministic discovery roll per complete 500 metres, partial-distance carry, route-specific tables, pending reveals, and collect-once inventory transfer.
- Persistent materials, blueprints, Adventure state, Bond, den objects, onboarding, home areas, seed, pending loot, and overflow.
- Fixed semantic den zones and atomic construction for the Mossy Water Hole, Wooden Shelves, Explorer Workbench, and blueprint-gated Frostfire Hearth.
- Bond levels 1–20 with milestone titles; lifetime points continue beyond the visible level cap.
- Winter Haven unlock state and scene marker after the complete Winterwilds chain.
- DEBUG-only distance, seed, time-phase, completion, and confirmed reset controls.
- No network, account, payment, advertising, social, HealthKit, motion, GPS, or third-party code.

## Architecture

Authoritative state is a Codable `GameSaveSnapshot`. SwiftData stores that versioned snapshot in a local `GameSaveRecord`; invalid payloads recover to a fresh save. `AppStore` is a main-actor coordinator, while calculations remain in focused, testable services:

```text
SwiftUI controls / future passive provider
                  │
               AppStore
                  │
     ┌────────────┼───────────────┐
Adventure engine  Loot generator  Den construction / Bond / Day phase
                  │
        versioned save snapshot
                  │
          SwiftData repository

SpriteKit DenScene ← render snapshot + tap callbacks only
```

Content and balancing values live in `GameContent`, not in views. Typed enums prevent scattered string identifiers. `WalkingDistanceProviding` is the injection boundary for the later passive importer.

## Build and Test

Requirements: Xcode 16 or a compatible Xcode version with the iOS 17 SDK and an installed iPhone simulator.

1. Open `TrailkinPrototype.xcodeproj`.
2. Select the shared `TrailkinPrototype` scheme and an iPhone simulator.
3. Run with **Product → Run** or test with **Product → Test**.

Command-line equivalents:

```sh
xcodebuild -project TrailkinPrototype.xcodeproj \
  -scheme TrailkinPrototype \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  build

xcodebuild -project TrailkinPrototype.xcodeproj \
  -scheme TrailkinPrototype \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  test
```

The pure domain suite can also run without an iOS simulator:

```sh
swift test
```

`TrailkinPrototypeTests` contains the full XCTest suite, including in-memory SwiftData reload coverage. `PortableTests` mirrors the highest-value game-rule checks using Swift Testing so environments without the SwiftData macro plugin can still validate domain behavior.

## DEBUG Trail Workshop

From the Den, open **Trail Workshop** to:

- add 500 m, 1 km, 5 km, or 25 km;
- add exactly enough distance to finish the active adventure;
- choose or reset the deterministic discovery seed;
- override dawn, day, dusk, or night (or return to local time);
- reset the complete local save after confirmation.

Every distance button queues distance through `DebugWalkingDistanceProvider` and imports it through the normal game engine. The panel never edits inventory or Adventure progress directly.

## Placeholder Art

`PlaceholderPixelArtFactory` implements `DenAssetProviding` and `CompanionAssetProviding`. It constructs Sipo, den furnishings, plants, mushrooms, water, empty zones, and other scene pieces from grid-like SpriteKit shapes and a small woodland palette. `DenLayout` owns normalized positions and recalculates them whenever `didChangeSize(_:)` runs.

Production PNG adoption should add a texture-backed provider implementing the same protocols, use `.nearest` texture filtering, and inject it into `DenScene`. Domain models and save data do not refer to SpriteKit nodes or textures, so replacing the placeholders does not require progression changes.

## Known Limitations

- Walking distance is simulated; passive HealthKit import is intentionally absent.
- Placeholder shapes are meant to prove composition and state changes, not final visual quality.
- Winter Haven is an unlock marker rather than a second complete den scene.
- Den objects have a persisted level field, but this slice implements construction rather than a full upgrade catalog.
- There is no production audio, localized copy catalog, or production asset set yet.

## Recommended Next Tasks

1. Add passive HealthKit walking-distance import.
2. Replace Sipo and the Great Tree Den placeholders with the first production PixelLab asset set.
3. Add production sound and ambient audio.
4. Expand Winter Haven into a complete themed den section.
5. Add the second adventure region.

