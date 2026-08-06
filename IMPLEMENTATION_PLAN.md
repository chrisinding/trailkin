# World Map Feature Plan

1. Add centralized typed world, region, connection, and route definitions while deriving new map state from established Adventure progress.
2. Replace the production Adventure list with a pannable `WorldMapScene`, a reusable `RegionalRouteScene`, and SwiftUI navigation/detail layers.
3. Keep SpriteKit presentation-only, provide accessible identifier-based alternatives, respect Reduce Motion, and preserve every existing progression path.
4. Reconcile old saves without a schema-version increase, cover graph/state/interpolation/migration behavior with tests, and update product documentation.
5. Validate the portable rules suite and the complete app source; run the iOS build and XCTest target whenever full Xcode is available.
