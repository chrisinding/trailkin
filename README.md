# TrailkinPrototype

TrailkinPrototype is the first playable foundation for a cozy, walking-powered companion adventure on iPhone. Real-world journey distance is deliberately kept behind the game fantasy: Sipo explores regional trails, brings discoveries home, and helps the player turn the Great Tree Den into a warm, living space.

The temporary product name is isolated to the Xcode target, bundle settings, and documentation so it can be replaced later.

## Current Prototype

- Five-screen first-launch flow that introduces Sipo and supports a custom companion name.
- Portrait Great Tree Den rendered by SpriteKit inside SwiftUI with blocky, self-contained placeholder art.
- Tappable Sipo with idle/tail motion, night sleep pose, reactions, dialogue, and celebration effects.
- Dawn, day, dusk, and night presentation based on local time, with DEBUG overrides.
- Winterwilds content data with Snowline Path, The Frozen Pines, and Frostpeak Ascent.
- Map-first Adventure tab built over a generated illustrated atlas: Hearthwood, Winterwilds, Greenway Crossing, Ambercoast, the northern barrier, and the western sea read as contiguous geography rather than nodes or cards.
- Broad irregular region hit polygons, direct restrained labels, subtle biome-aware selection effects, compact information sheets, and an independent VoiceOver region selector.
- Illustrated Winterwilds regional map with environmental trail locations, detail sheets, route states, completion treatment, and a separately rendered progress-derived Sipo marker.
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

`WorldMapScene` and `RegionalRouteScene` use central cameras with constrained panning. The world map shows major geographical regions only; Snowline Path, The Frozen Pines, Frostpeak Ascent, and Frostpeak Summit belong to the Winterwilds regional map. Players tap wide invisible polygons following the illustrated terrain rather than permanent rectangular region controls. A compact sheet confirms the destination and available action without hiding most of the map. SwiftUI supplies safe-area-aware recenter, navigation, detail, locked-state, and accessible menu actions. Sipo remains interactive in the Den while a separately rendered marker interpolates deterministically along the active route segment. Returning home only changes navigation and never changes Adventure state.

Dynamic labels, selection state, locks, completion, flags, and Sipo progress are overlays and are never baked into the background textures. `GeneratedMapArtProvider` loads the spike images through the asset catalog; `PlaceholderMapArtFactory` remains the automatic missing-asset, test, and preview fallback. Launch a DEBUG build with `-UseFallbackMapArt` to inspect the programmer-art provider or `-ShowMapHitAreas` to display polygon boundaries.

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

## Replaceable Map Art

`PlaceholderPixelArtFactory` implements `DenAssetProviding` and `CompanionAssetProviding`. Map rendering is divided into `WorldMapAssetProviding`, `RegionalMapAssetProviding`, and `MapLandmarkAssetProviding`, composed by `MapAssetProviding`. `GeneratedMapArtProvider` supplies the atlas, Winterwilds environment, direct labels, and Sipo spike sprite while delegating any missing asset to `PlaceholderMapArtFactory`. Central content definitions own normalized geography and hit footprints; scenes convert them to world coordinates and never mutate progression.

The generated backgrounds use linear filtering because they are painterly high-resolution illustrations rather than strict low-resolution sprites. The true pixel Sipo marker uses nearest-neighbor filtering. Domain models and save data do not refer to SpriteKit nodes or texture names, so future PixelLab or hand-authored replacements require no progression or migration changes. See `VISUAL_SPIKE_NOTES.md` for dimensions, prompts, candidate review, and replacement steps.

## Known Limitations

- Walking distance is simulated; passive HealthKit import is intentionally absent.
- The generated map images are visual-spike art, not confirmed production-ready assets; terrain/road alignment and pixel scale need a manual PixelLab cleanup pass.
- Several major landmarks are integrated into the cohesive base paintings. A future production pass should split them into transparent assets for stronger focus animation and seasonal variants.
- Winter Haven is an unlock marker rather than a second complete den scene.
- Den objects have a persisted level field, but this slice implements construction rather than a full upgrade catalog.
- There is no production audio, localized copy catalog, or production asset set yet.

## Recommended Next Tasks

1. Rebuild the selected atlas and Winterwilds background in PixelLab on a shared pixel grid while preserving the documented geography and anchors.
2. Split the Great Tree, lighthouse, Greenway bridge, northern gate, harbor, fog, flag, and completion emblem into transparent landmark assets.
3. Redraw and animate the Sipo marker from the approved companion model sheet.
4. Tune region polygons and label anchors on the smallest supported iPhone after device playtesting.
5. Bring the Great Tree Den environment up to the same visual fidelity.
