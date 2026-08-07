# TrailkinPrototype Repository Guide

- Keep authoritative game state and game rules separate from SpriteKit rendering.
- Do not add third-party dependencies without explicit approval.
- Run the unit tests after modifications and build the iOS target when Xcode is available.
- Keep all progress local until online work is explicitly requested.
- Do not add accounts, CloudKit, monetization, advertisements, or social features.
- Preserve the iPhone-only, portrait-first layout and accessibility support.
- Treat all placeholder art as replaceable presentation code.
- Never discard overflow walking distance or Bond points earned beyond the visible cap.
- Keep the production Adventure experience map-first: an adventure list may exist only as a DEBUG diagnostic, never as the normal primary interface.
- Hearthwood contains the Great Tree Den; Winterwilds lies east and curves north toward initially blocking mountains; Greenway Crossing is the shorter southern branching gateway; Ambercoast lies southwest beside the western sea and future maritime routes.
- Model world connections as a graph: campaigns may have different lengths, one region may unlock several neighbors, and several regions may connect to one destination.
- Render Sipo both at home and as a progress-derived expedition marker; returning to the Den must never mutate Adventure progress.
- Keep placeholder map landmarks and terrain replaceable by future pixel assets without moving geography or progression rules into SpriteKit.
- Build the production world map from illustrated contiguous geography; do not reintroduce permanent rectangular region cards or graph-node presentation.
- Keep individual adventures on regional maps and major regions/landmarks only on the world map.
- Keep generated or hand-authored map backgrounds free of dynamic text, Sipo progress, locks, completion state, flags, and UI.
- Preserve `PlaceholderMapArtFactory` as the fallback for missing assets, tests, previews, and DEBUG comparison.
- Treat the Great Tree Den concept as the visual mood and quality reference; generated spike art remains replaceable until manually approved.
