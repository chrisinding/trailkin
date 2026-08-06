# TrailkinPrototype

TrailkinPrototype is the first playable foundation for a cozy, walking-powered companion adventure on iPhone. Real-world journey distance is deliberately kept behind the game fantasy: Sipo explores regional trails, brings discoveries home, and helps the player turn the Great Tree Den into a warm, living space.

The temporary product name is isolated to the Xcode target, bundle settings, and documentation so it can be replaced later.

## Current Prototype

- Five-screen first-launch flow that introduces Sipo and supports a custom companion name.
- Portrait Great Tree Den rendered by SpriteKit inside SwiftUI with blocky, self-contained placeholder art.
- Tappable Sipo with idle/tail motion, night sleep pose, reactions, dialogue, and celebration effects.
- Dawn, day, dusk, and night presentation based on local time, with DEBUG overrides.
- Winterwilds content data with Snowline Path, The Frozen Pines, and Frostpeak Ascent.
- Map-first Adventure tab with a pannable fantasy world, Hearthwood home region, western sea, northern mountain barrier, future southern/coastal branches, and accessible region actions.
- Data-driven Winterwilds regional route map with connected trail nodes, detail sheets, route states, completion emblem, and a progress-derived Sipo expedition marker.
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

SpriteKit DenScene / map scenes ← render snapshot + identifier callbacks only
```

Content and balancing values live in `GameContent`, not in views. Typed enums prevent scattered string identifiers. `WalkingDistanceProviding` is the injection boundary for the later passive importer.

## Map-First Adventure Flow

The normal flow is Den → World Map → Regional Route Map → Adventure Detail Sheet. Hearthwood and the Great Tree Den sit near the centre-left of the initial landmass; Winterwilds lies east and curves north toward Frostpeak; mountains block direct northern travel; Greenway Crossing hints at branching southern progression; Ambercoast and the western harbor establish future coastal and maritime routes. Roads are graph data, so regions may branch to several destinations or converge on the same destination.

`WorldMapScene` and `RegionalRouteScene` use central cameras with constrained panning. SwiftUI supplies safe-area-aware recenter, navigation, detail, locked-state, and accessible list actions without replacing the visible map. Sipo remains interactive in the Den while a separately rendered marker interpolates deterministically along the active route segment. Returning home only changes navigation and never changes Adventure state.

Existing saves remain at snapshot version 1 because the feature adds no persisted fields. On load, Hearthwood and Winterwilds are reconciled as unlocked defaults, Winterwilds completion is derived from the existing three `AdventureProgress` records, and a completed chain restores Winter Haven if needed. Inventory, Bond, den objects, pending loot, partial distance, and overflow are decoded unchanged.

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

`PlaceholderPixelArtFactory` implements `DenAssetProviding` and `CompanionAssetProviding`. `PlaceholderMapArtFactory` separately implements `MapAssetProviding` for terrain, roads, region markers, route nodes, and Sipo's expedition marker. Both construct replaceable presentation from grid-like SpriteKit shapes and cohesive palettes. Central content definitions own normalized geography; scenes convert it to world coordinates and never mutate progression.

Production PNG adoption should add texture-backed providers implementing the same protocols, use `.nearest` texture filtering, and inject them into the relevant scenes. Domain models and save data do not refer to SpriteKit nodes or textures, so replacing the placeholders does not require progression changes.

## Known Limitations

- Walking distance is simulated; passive HealthKit import is intentionally absent.
- Placeholder shapes are meant to prove composition and state changes, not final visual quality.
- World and route maps currently use generated placeholder landmarks rather than production pixel assets.
- Winter Haven is an unlock marker rather than a second complete den scene.
- Den objects have a persisted level field, but this slice implements construction rather than a full upgrade catalog.
- There is no production audio, localized copy catalog, or production asset set yet.

## Recommended Next Tasks

1. Improve the visual quality and geographic detail of the world and Winterwilds maps.
2. Replace placeholder map landmarks and the expedition marker with production pixel assets.
3. Add the first polished regional-progress and completion animation.
4. Improve the Great Tree Den visual vertical slice.
5. Add passive HealthKit walking-distance import after the map loop feels correct.
