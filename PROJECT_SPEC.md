# Trailkin Product Foundation

## Core Fantasy

Trailkin is a cozy companion adventure in which everyday journeys quietly power exploration. The player chooses a companion, travels through welcoming regions, discovers materials and rare treasures, and uses those discoveries to make a beautiful home. It should feel like an adventure game with an invisible walking input—not a fitness dashboard dressed as a game.

## Passive-Walking Direction

The shipping direction is passive distance accumulation. The player should not start and stop ordinary sessions. HealthKit, Core Motion, and GPS are outside this implementation, but all distance enters through `WalkingDistanceProviding` so a later `HealthKitWalkingDistanceProvider` can replace the debug source without changing Adventure, loot, Bond, or den rules. Distance is never silently thrown away: route overflow advances the next sequential unfinished trail or enters the unallocated bank.

## Great Tree Den

The main home is a portrait composition inside a giant magical tree. Its semantic zones are the bed nook, shelves, water feature, workshop, storage, rug, bowls, lanterns, companion area, and trail entrance. Each zone equips one object. The desired long-term scene is detailed, timeless pixel art with warm lighting, foliage, mushrooms, water, a bridge or stepping stones, and a path toward future adventures.

The prototype proves the structure with replaceable SpriteKit shapes. SwiftUI owns the HUD, navigation, sheets, and actions; SpriteKit owns only presentation, ambient motion, and hit detection.

## Sipo

Sipo is a calm, curious brown adventure dog inspired by a Rhodesian Ridgeback: reddish-brown coat, darker muzzle, floppy ears, red neckerchief, and a small explorer pack. The prototype supports renaming Sipo while retaining a content-level companion identity. Additional companions can use the same `CompanionDefinition` and `PlayerCompanion` structures.

## Adventure and Region Structure

The primary production Adventure interface is an explorable illustrated world map, never a challenge-card list, node graph, or fitness dashboard. The normal navigation hierarchy is Den → World Map → Regional Route Map → Adventure Detail Sheet. The world map shows major contiguous regions and landmarks only; individual adventures appear as environmental locations on regional maps. Players tap broad irregular geographical footprints. Permanent rectangular region cards are excluded from the normal production design. Textual status and actions belong in compact SwiftUI sheets and accessible menus while SpriteKit presents geography, roads, landmarks, camera movement, selection atmosphere, and identifier-based callbacks.

Hearthwood contains the Great Tree Den near the centre-left of the initial landmass. The western edge is coastline and sea with a future harbor route. A mountain range blocks direct travel north. Winterwilds lies east of Hearthwood and its route bends east, northeast, then north toward Frostpeak. Greenway Crossing is a shorter future southern gateway whose completion will branch toward several destinations. Ambercoast lies southwest near the sea and may eventually be reached from more than one neighboring region.

The first playable regional campaign, Winterwilds, contains a sequential chain:

1. Snowline Path — 10 km — Winter Bed Blueprint.
2. The Frozen Pines — 30 km — Frost Lantern Blueprint.
3. Frostpeak Ascent — 60 km — Frostfire Hearth Blueprint.

Only one adventure is active. Unlocked routes can be switched or replayed. First-completion rewards are permanent and granted exactly once; replay discoveries continue. Completing the chain unlocks the Winter Haven home area.

Regional campaigns may contain different numbers of adventures. Connections form a graph rather than a single chain: one region may unlock multiple neighbors, multiple regions may connect to one destination, and future mountain passes and sea routes use the same model. Locked and future geography remains visible so the world can expand north, east, south, southwest, across the sea, and onto other landmasses.

Sipo appears both as an interactive companion in the Den and as a derived expedition marker on the active route. The world map shows only high-level active-region state; exact deterministic route interpolation remains on the regional map. The marker does not represent a second player location. Returning to the Den only changes navigation: it never resets, pauses, cancels, or reallocates progress.

The current vertical spike may use generated original illustrations to test composition and atmosphere. Generated terrain is replaceable presentation, not authoritative content or confirmed final art. Dynamic text, selection, locks, completion, active flags, and Sipo progress must never be baked into background artwork. Texture-backed providers must fall back to programmer art for missing assets, tests, and previews. The Great Tree Den concept establishes the intended warm, detailed, inviting, timeless, pixel-art-inspired quality bar for map art.

Every complete 500 m produces one independent, weighted roll from the active route's centralized loot table. Partial distance persists. More distance creates more rolls but does not alter a roll's rare-item probability.

## Companion Bond

Bond is a non-decreasing numerical relationship score. Walking and Adventure completion add points. Visible levels run from 1 through 20, using milestone titles:

- 1–4: New Friend
- 5–9: Walking Buddy
- 10–14: Trusted Trailmate
- 15–19: Best Friend
- 20: Kindred Spirit

The visible level caps at 20, while total points continue to accumulate for future cap increases. Bond never gates the main Adventure chain and never uses hunger, neglect, missed days, mandatory streaks, or paid power.

## Home-Area Progression

The Great Tree Den is unlocked initially. Regional chains can unlock themed extensions without replacing the main home. Winterwilds unlocks Winter Haven; this slice persists and displays that state while leaving the complete snowy section for a later content pass.

## Local-Only MVP

All state is local and versioned through SwiftData. There are no accounts, authentication, CloudKit, online services, friends, visits, leaderboards, trading, chat, payments, subscriptions, ads, or push notifications. Those exclusions are product decisions for this MVP rather than missing infrastructure to prebuild.
