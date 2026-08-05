# Initial Implementation Plan

1. Establish an iOS 17, iPhone-only SwiftUI application and XCTest target.
2. Model content and save state with typed identifiers; keep rules in pure Swift services.
3. Persist one versioned, Codable save snapshot in SwiftData with corruption recovery.
4. Coordinate services through a main-actor observable store.
5. Host a replaceable pixel-placeholder Great Tree Den in `SpriteView`.
6. Build onboarding and the Den, Adventure, Inventory, Companion, construction, loot, and debug interfaces.
7. Test progression, loot, construction, Bond, day phase, and persistence; build for an iPhone simulator where Xcode is available.

