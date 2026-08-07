import Testing
@testable import TrailkinCore

@Test("The first world is valid, geographic, branching, and merge-capable")
func worldDefinitions() {
    #expect(GameContent.worldMap.startingRegionID == .hearthwood)
    #expect(GameContent.region(.winterwilds).normalizedMapPosition.x > GameContent.region(.hearthwood).normalizedMapPosition.x)
    #expect(GameContent.region(.greenwayCrossing).normalizedMapPosition.y < GameContent.region(.hearthwood).normalizedMapPosition.y)
    #expect(GameContent.region(.ambercoast).normalizedMapPosition.x < GameContent.region(.hearthwood).normalizedMapPosition.x)
    #expect(WorldMapValidator.issues(
        world: GameContent.worldMap,
        regions: GameContent.regions,
        connections: GameContent.regionConnections,
        routes: [GameContent.winterwildsRoute]
    ).isEmpty)
    #expect(WorldMapGraph.neighbors(of: .greenwayCrossing).count >= 4)
    #expect(GameContent.regionConnections.filter {
        $0.fromRegionID == .greenwayCrossing && $0.unlockRequirement == .completeRegion(.greenwayCrossing)
    }.count >= 3)
    #expect(GameContent.regionConnections.filter { $0.toRegionID == .ambercoast }.count >= 2)
    #expect(GameContent.regionConnections.contains { $0.connectionType == .seaRoute })
}

@Test("Initial and completed region states derive from established adventure state")
func derivedRegionStates() {
    var save = GameSaveSnapshot.fresh()
    #expect(RegionProgressionService.state(for: .hearthwood, in: save) == .unlocked)
    #expect(RegionProgressionService.state(for: .winterwilds, in: save) == .active)
    #expect(RegionProgressionService.state(for: .greenwayCrossing, in: save) == .locked)
    #expect(RegionProgressionService.state(for: .ambercoast, in: save) == .locked)
    #expect(RegionProgressionService.state(for: .northernPass, in: save) == .inaccessible)
    #expect(RegionProgressionService.state(for: .westernHarbor, in: save) == .future)

    _ = AdventureProgressEngine.advance(distanceMeters: 100_000, save: &save)
    #expect(RegionProgressionService.isComplete(.winterwilds, in: save))
    #expect(RegionProgressionService.state(for: .winterwilds, in: save) == .completed)
    #expect(RegionProgressionService.state(for: .northernPass, in: save) == .future)
    #expect(save.unlockedHomeAreas.contains(.winterHaven))
}

@Test("Route marker interpolation clamps and remains deterministic")
func markerInterpolation() {
    let start = NormalizedMapPoint(x: 0.2, y: 0.3)
    let end = NormalizedMapPoint(x: 0.8, y: 0.9)
    #expect(RouteProgressService.interpolate(from: start, to: end, progress: -1) == start)
    #expect(RouteProgressService.interpolate(from: start, to: end, progress: 2) == end)
    let half = RouteProgressService.interpolate(from: start, to: end, progress: 0.5)
    #expect(abs(half.x - 0.5) < 0.000_001)
    #expect(abs(half.y - 0.6) < 0.000_001)
    #expect(half == RouteProgressService.interpolate(from: start, to: end, progress: 0.5))
}

@Test("Illustrated region polygons contain anchors and preserve map hierarchy")
func illustratedRegionHitAreas() {
    #expect(GameContent.worldMapHitAreas.count == 6)
    #expect(GameContent.worldMapHitAreas.allSatisfy { $0.contains($0.selectionAnchor) })
    #expect(RegionHitAreaResolver.region(
        at: .init(x: 0.40, y: 0.57),
        in: GameContent.worldMapHitAreas
    ) == .hearthwood)
    #expect(RegionHitAreaResolver.region(
        at: .init(x: 0.78, y: 0.58),
        in: GameContent.worldMapHitAreas
    ) == .winterwilds)

    #expect(WorldMapNavigationPolicy.primaryDestination(
        for: GameContent.hearthwood,
        state: .unlocked
    ) == .greatTreeDen)
    #expect(WorldMapNavigationPolicy.primaryDestination(
        for: GameContent.winterwilds,
        state: .active
    ) == .regionalMap(.winterwilds))
    #expect(WorldMapNavigationPolicy.primaryDestination(
        for: GameContent.greenwayCrossing,
        state: .locked
    ) == .information)
    #expect(WorldMapNavigationPolicy.primaryDestination(
        for: GameContent.westernHarbor,
        state: .future
    ) == .information)
}

@Test("Map reconciliation keeps legacy progress and supplies derived map defaults")
func mapSaveReconciliation() {
    var legacy = GameSaveSnapshot.fresh()
    legacy.unlockedRegions = [.winterwilds]
    legacy.playerCompanion.totalBondPoints = 8_765
    legacy.addInventory(.stick, quantity: 4)
    for index in legacy.adventureProgress.indices {
        legacy.adventureProgress[index].completionCount = 1
        legacy.adventureProgress[index].completionState = .complete
        legacy.adventureProgress[index].active = false
    }
    legacy.unlockedHomeAreas.remove(.winterHaven)

    let migrated = GameSaveMigration.reconciled(legacy)
    #expect(migrated.unlockedRegions.contains(.hearthwood))
    #expect(migrated.unlockedHomeAreas.contains(.winterHaven))
    #expect(migrated.playerCompanion.totalBondPoints == 8_765)
    #expect(migrated.inventoryQuantity(.stick) == 4)
    #expect(migrated.adventureProgress == legacy.adventureProgress)
}
