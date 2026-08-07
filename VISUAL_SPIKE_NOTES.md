# Trailkin Map Visual Spike Notes

## Status and intent

This is a production-oriented visual spike, not an art sign-off. The built-in Codex image-generation tool was available and produced original raster candidates for this repository. Candidate 2 was selected for the world map after visual inspection. The generated images prove composition, atmosphere, asset-backed rendering, and map-first interaction; they remain replaceable presentation assets.

No external game artwork, trademark, or third-party dependency was used. The attachment supplied for this task contained the written brief only; it did not include the referenced current-map screenshot or Great Tree Den concept image. The existing map implementation and the established written geography were therefore the composition reference. The brief's description of the Great Tree Den was the mood and quality reference.

## Generated and integrated images

| Asset | Catalog/path | Source dimensions | Runtime strategy | Status |
| --- | --- | ---: | --- | --- |
| First Land atlas, candidate 2 | `TrailkinPrototype/Resources/Assets.xcassets/WorldMapFirstLandBase.imageset/world_map_first_land_base.png` | 1086×1448, RGB PNG | Scaled once to the 900×1200 world canvas; linear filtering | Integrated spike art; strongest candidate, not final production art |
| Winterwilds regional environment | `TrailkinPrototype/Resources/Assets.xcassets/WinterwildsRegionMapBase.imageset/winterwilds_region_map_base.png` | 1044×1507, RGB PNG | Scaled once to the 760×1100 route canvas; linear filtering | Integrated spike art; not final production art |
| Sipo map marker | `TrailkinPrototype/Resources/Assets.xcassets/SipoMapMarker.imageset/sipo_map_marker.png` | 256×256, RGBA PNG | Drawn as a 96-point sprite; nearest-neighbor filtering | Integrated test art; requires character-model approval/redraw |

The Sipo source was generated on a flat `#ff00ff` chroma-key field, converted to alpha with the image-generation skill's `remove_chroma_key.py`, downsampled to 256×256, and validated for a transparent corner and nonempty alpha bounds.

## World candidate review

### Candidate 1 — rejected from the catalog

Path: `DesignExperiments/WorldMapCandidates/world_map_candidate_01_dense.png` (1086×1448).

Strengths: strong atmosphere, convincing northern wall, rich coastline, especially memorable Great Tree. Rejected because the centre is visually dense at phone scale, the southern identities are less cleanly separated, and labels have less quiet space.

### Candidate 2 — selected

Integrated as `WorldMapFirstLandBase`.

Strengths: the clearest western coastline; unmistakable Ambercoast, Greenway meadow, Hearthwood, Winterwilds, and northern mountain barrier; a readable snow transition; strong but not overwhelming landmarks; good quiet terrain for dynamic labels. It best preserves the established Trailkin geography in a portrait composition.

### Candidate 3 — rejected from the catalog

Path: `DesignExperiments/WorldMapCandidates/world_map_candidate_03_road_heavy.png` (1086×1448).

Strengths: crispest pixel-art character and strong vertical drama. Rejected because the oversized roads begin to read like connectors, Hearthwood shifts too far northwest, southern region boundaries become ambiguous, and the eastern summit implies a structure more specific than current content.

Rejected candidates are intentionally outside `Assets.xcassets` and are never loaded by the app.

## Prompts used

All generation used the built-in image-generation tool in the `stylized-concept` category. These are the effective prompt specifications; no image reference was passed.

### World-map candidate 1

> Original cohesive portrait fantasy atlas for Trailkin's First Land, high oblique top-down, never a node graph. Western sea on the left with teal water, foam, rocks, islands and silhouettes; irregular landmass; Hearthwood centre-left with warm forest, giant inhabited tree, river, bridges and woodland road; Winterwilds directly east curving northeast through first snow, frozen pines and icy Frostpeak cliffs; northern mountain wall with a mist pass; Greenway south as meadow/crossroads/bridge; Ambercoast southwest with cliffs, coves, lighthouse, roofs and broken harbor. Polished handcrafted painterly pixel-art-inspired RPG map, portrait 3:4 for a 900×1200 canvas, quiet terrain for labels, warm/cool biome lighting. No characters, text, runes, numbers, UI, pins, panels, graph nodes, straight connectors, logos, watermark, franchise imitation, flat vector art, or blurry wash.

### World-map candidate 2 — selected

> Original production-quality handcrafted Trailkin atlas with four large readable contiguous biome regions and strong landmark silhouettes. Western sea occupies the left third; continent rises southwest to northeast. Hearthwood centre-left around a colossal cozy Great Tree Den, river and roads. Winterwilds starts immediately east, sweeps northeast from first snow to dense frozen pines and Frostpeak cliffs. Huge northern mountains with one cloud-blocked gate. Greenway is a short southern gateway with meadow, low bridge and branching roads. Ambercoast is southwest with amber grass, wind-bent pines, beaches, lighthouse/hamlet and broken harbor. Classic hand-painted fantasy atlas translated into refined painterly pixel art; top-down/oblique portrait 3:4 mobile composition with calm label patches. No characters, markers, progress, text, glyphs, UI, border, pins, cards, circles, watermark, node graph, straight connector lines, franchise imitation, flat geometry, photorealism, or excessive clutter.

### World-map candidate 3

> Original Trailkin fantasy atlas emphasizing large contiguous irregular regions, clear terrain transitions and bold landmarks. Western sea left; Hearthwood centre-left with giant lantern-lit tree, river and bridge; Winterwilds right and northeast with snow transition, frozen pines, switchbacks and northern mountain wall; Greenway below as meadow/river crossing; Ambercoast lower-left with golden cliffs, lighthouse and broken pier. Premium painterly pixel-art environment, almost top-down portrait 3:4 for a 900×1200 SpriteKit map, label space and wide tappable footprints. No text, glyphs, compass, border, UI, panels, pins, circles, characters, dynamic state, straight connectors, franchise imitation, flowchart layout, or photorealism.

### Winterwilds regional map

> Cohesive illustrated Winterwilds environment. One natural trail moves east through first snow, northeast into blue-green frozen pines, then north through rocky switchbacks, cliffs and snowdrifts to Frostpeak and a closed mountain gate. Lower-left warm Hearthwood road and bridge; Snowline around 40%/24%; Frozen Pines around 68%/51% with camp/ancient tree; Frostpeak around 57%/88% with summit overlook and future peaks. Original premium painterly pixel-art RPG regional map, portrait 3:4 for a 760×1100 canvas, increasing cold and altitude, calm label space. No text, UI, cards, graph nodes, pins, dog, state icons, progress fill, locks, completion emblem, logo, watermark, franchise imitation, straight lines, ski-map symbols, or whiteout.

### Sipo marker

> One original tiny full-body pixel-art map sprite of a reddish-brown trail dog with floppy ears, red neckerchief and olive-brown backpack, friendly alert three-quarter pose facing upper-right, four paws and raised tail, clear small-scale silhouette. Handcrafted 32-bit-era painterly pixel clusters, centered with generous padding. Perfectly flat `#ff00ff` chroma-key background with no shadows, gradients, texture, floor or reflection. Do not use the key color in the subject. No text, frame, pin, scenery, multiple poses, realistic fur wisps, franchise resemblance, or watermark.

## Asset/provider architecture

`WorldMapAssetProviding`, `RegionalMapAssetProviding`, and `MapLandmarkAssetProviding` split the rendering responsibilities; `MapAssetProviding` composes them. `GeneratedMapArtProvider` requests named textures from the catalog and adds lightweight runtime state overlays. Every missing texture delegates to `PlaceholderMapArtFactory`.

The scenes know provider methods, region/adventure identifiers, normalized anchors, and render state. They do not know PNG filenames and do not write progression. The base art contains terrain and several static environmental landmarks, but never dynamic labels, Sipo, lock state, completion state, selection, or active flags.

DEBUG launch arguments:

- `-UseFallbackMapArt` uses the previous programmer-art provider for both map levels.
- `-ShowMapHitAreas` displays the irregular polygon boundaries and identifiers.

Previews or tests can inject `PlaceholderMapArtFactory()` directly. Missing-asset behavior can be exercised by injecting `GeneratedMapArtProvider(textureLoader: { _ in nil })`.

## Interaction and performance strategy

- Six major map footprints are normalized polygons: Hearthwood, Winterwilds, Greenway Crossing, Ambercoast, Northern Pass, and Western Harbor.
- Polygons are invisible in normal play. Region labels are separate, restrained SpriteKit overlays.
- VoiceOver uses a SwiftUI menu independent of SpriteKit polygons and includes region state plus available action.
- World state contains only region/connection/active-region information. Exact route interpolation remains in `RegionalRouteSceneRenderState`.
- Only the active scene loads its base texture. Generated textures are catalog-managed and not decoded repeatedly each frame.
- The two painterly backgrounds use linear filtering. The strict pixel Sipo sprite uses nearest-neighbor filtering.
- Selection uses a single polygon outline and eight small motes, with no full-screen shader. Reduce Motion removes pulsing, drifting and hopping.

## Known visual inconsistencies

- The atlas and Winterwilds images were generated separately, so pine shape, snow clustering, road width, and camera angle are close but not identical.
- The base atlas bakes the Great Tree, lighthouse, Greenway bridge, northern gate, and harbor into one image. This limits raised-landmark and seasonal animation until those are split into transparent assets.
- Some generated roads branch more often than the current graph. Runtime connectivity remains authoritative; art must be corrected rather than changing rules to match it.
- The regional background's most prominent ancient-tree camp is slightly east of the current Frozen Pines anchor.
- Generated output is painterly pixel-inspired art at high resolution, not a single consistent production pixel grid.
- Sipo's generated proportions are more rounded/cartoon-like than the written Rhodesian Ridgeback direction. It is suitable for testing silhouette, transparency, motion and scale only.
- Small-device label anchors and polygon edges still need hands-on tuning after simulator/device screenshots.

## Previous implementation and comparison

The complete previous visual implementation remains in `TrailkinPrototype/SpriteKit/PlaceholderArt/PlaceholderMapArtFactory.swift`; it is selectable with `-UseFallbackMapArt`. It is the authoritative before-state path for clean A/B screenshots. No pre-change screenshot was supplied in the task attachment, and no original raster screenshot was present in the repository.

Captured on an iPhone 17 Pro simulator from the DEBUG comparison paths:

- Fallback/before provider: `DesignExperiments/Screenshots/before_fallback_world_map.png`
- Generated world map: `DesignExperiments/Screenshots/after_generated_world_map.png`
- Generated Winterwilds regional map: `DesignExperiments/Screenshots/after_generated_winterwilds_map.png`

The fallback screenshot uses the new simplified HUD and production hit-area list while rendering the retained programmer-art provider, so it isolates the largest visual/provider difference rather than pretending to be an untouched historical binary.

## Recommended PixelLab replacement workflow

1. Import the selected atlas as a locked composition reference and establish one shared production pixel grid, palette, light direction, and contour language.
2. Redraw terrain in layers: sea/coast, land base, biome masses, river, mountains, then natural roads. Preserve the 900×1200 logical geography and documented normalized anchors.
3. Remove baked landmarks from the terrain master and export the Great Tree, Winterwilds entrance, Greenway bridge, Ambercoast lighthouse, northern pass, western harbor, fog, completion emblem, flag, and Sipo as aligned transparent assets.
4. Rebuild Winterwilds on the same grid/palette at 760×1100 while preserving route anchor order and quiet label space. Keep text, locks, Sipo and progress out of the bitmap.
5. Export lossless PNGs, replace images inside the existing image sets without renaming the catalog assets, then verify both normal and fallback providers on the smallest and largest supported portrait iPhones with Reduce Motion and VoiceOver.

## Reuse assessment

The selected composition, geography, normalized polygons, label anchors, provider architecture, sheets, accessibility path, and dynamic marker flow are candidates for production reuse. The generated backgrounds are best used as paint-over references. The Sipo marker and generated baked landmarks are testing assets until manually redrawn and approved.
