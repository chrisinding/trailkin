import XCTest
#if SWIFT_PACKAGE
@testable import TrailkinCore
#else
@testable import TrailkinPrototype
#endif

final class WorldMapTests: XCTestCase {
    func testInitialWorldDefinitionsHaveExpectedGeographyAndUniqueIdentity() {
        XCTAssertEqual(GameContent.worldMap.startingRegionID, .hearthwood)
        XCTAssertEqual(GameContent.region(.hearthwood).name, "Hearthwood")

        let hearthwood = GameContent.region(.hearthwood).normalizedMapPosition
        let winterwilds = GameContent.region(.winterwilds).normalizedMapPosition
        let greenway = GameContent.region(.greenwayCrossing).normalizedMapPosition
        let ambercoast = GameContent.region(.ambercoast).normalizedMapPosition
        XCTAssertGreaterThan(winterwilds.x, hearthwood.x)
        XCTAssertLessThan(greenway.y, hearthwood.y)
        XCTAssertLessThan(ambercoast.x, hearthwood.x)
        XCTAssertLessThan(ambercoast.y, hearthwood.y)

        XCTAssertEqual(Set(GameContent.regions.map(\.id)).count, GameContent.regions.count)
        XCTAssertEqual(Set(GameContent.worldMap.regionIDs), Set(GameContent.regions.map(\.id)))
    }

    func testConnectionsAndRouteReferencesAreValid() {
        let issues = WorldMapValidator.issues(
            world: GameContent.worldMap,
            regions: GameContent.regions,
            connections: GameContent.regionConnections,
            routes: [GameContent.winterwildsRoute]
        )
        XCTAssertTrue(issues.isEmpty, "Unexpected map definition issues: \(issues)")
        XCTAssertTrue(GameContent.regionConnections.contains(where: {
            $0.connectionType == .seaRoute && $0.fromRegionID == .westernHarbor
        }))

        let route = GameContent.winterwildsRoute
        XCTAssertEqual(route.regionID, .winterwilds)
        XCTAssertEqual(Set(route.routeNodeIDs), Set(GameContent.winterwildsRouteNodes.map(\.id)))
        XCTAssertTrue(route.segments.allSatisfy { segment in
            route.routeNodeIDs.contains(segment.fromNodeID) &&
            route.routeNodeIDs.contains(segment.toNodeID) &&
            GameContent.winterwilds.adventureIDs.contains(segment.adventureID)
        })
    }

    func testInvalidSelfConnectionIsRejected() {
        let invalid = RegionConnectionDefinition(
            id: "invalid-self",
            fromRegionID: .hearthwood,
            toRegionID: .hearthwood,
            visualPathStyle: .forestRoad,
            lockedAppearance: .broken,
            connectionType: .road,
            bidirectional: true,
            unlockRequirement: .always
        )
        XCTAssertFalse(invalid.isValid)
        XCTAssertTrue(WorldMapValidator.validConnections([invalid]).isEmpty)
    }

    func testGraphSupportsBranchingMergesAndBidirectionalRoads() {
        let greenwayNeighbors = WorldMapGraph.neighbors(of: .greenwayCrossing)
        XCTAssertTrue(greenwayNeighbors.isSuperset(of: [.hearthwood, .ambercoast, .riverlands, .sunwardGrove]))
        XCTAssertGreaterThanOrEqual(GameContent.regionConnections.filter {
            $0.fromRegionID == .greenwayCrossing && $0.unlockRequirement == .completeRegion(.greenwayCrossing)
        }.count, 3)

        let ambercoastIncoming = GameContent.regionConnections.filter { $0.toRegionID == .ambercoast }
        XCTAssertEqual(Set(ambercoastIncoming.map(\.fromRegionID)), [.hearthwood, .greenwayCrossing])

        let winterRoad = GameContent.regionConnections.first(where: { $0.id == "hearthwood-winterwilds" })
        XCTAssertTrue(winterRoad?.connects(.hearthwood, .winterwilds) == true)
        XCTAssertTrue(winterRoad?.connects(.winterwilds, .hearthwood) == true)
    }

    func testInitialRegionStatesAreDerivedWithoutDuplicatingCompletion() {
        let save = GameSaveSnapshot.fresh()
        XCTAssertEqual(RegionProgressionService.state(for: .hearthwood, in: save), .unlocked)
        XCTAssertEqual(RegionProgressionService.state(for: .winterwilds, in: save), .active)
        XCTAssertEqual(RegionProgressionService.state(for: .greenwayCrossing, in: save), .locked)
        XCTAssertEqual(RegionProgressionService.state(for: .ambercoast, in: save), .locked)
        XCTAssertEqual(RegionProgressionService.state(for: .northernPass, in: save), .inaccessible)
        XCTAssertEqual(RegionProgressionService.state(for: .westernHarbor, in: save), .future)
        XCTAssertFalse(RegionProgressionService.isComplete(.winterwilds, in: save))
    }

    func testWinterwildsCompletionAndNorthernRoadAreDerivedFromExistingProgress() {
        var save = GameSaveSnapshot.fresh()
        _ = AdventureProgressEngine.advance(distanceMeters: 100_000, save: &save)
        XCTAssertTrue(RegionProgressionService.isComplete(.winterwilds, in: save))
        XCTAssertEqual(RegionProgressionService.state(for: .winterwilds, in: save), .completed)
        XCTAssertEqual(RegionProgressionService.state(for: .northernPass, in: save), .future)
        XCTAssertTrue(save.unlockedHomeAreas.contains(.winterHaven))

        let northernRoad = GameContent.regionConnections.first(where: { $0.id == "winterwilds-northern-pass" })
        XCTAssertEqual(northernRoad.map { RegionProgressionService.connectionState(for: $0, in: save) }, .revealedFuture)
    }

    func testMarkerInterpolationIsClampedAndDeterministic() throws {
        let start = NormalizedMapPoint(x: 0.2, y: 0.3)
        let end = NormalizedMapPoint(x: 0.8, y: 0.9)
        XCTAssertEqual(RouteProgressService.interpolate(from: start, to: end, progress: 0), start)
        XCTAssertEqual(RouteProgressService.interpolate(from: start, to: end, progress: 1), end)
        XCTAssertEqual(RouteProgressService.interpolate(from: start, to: end, progress: -10), start)
        XCTAssertEqual(RouteProgressService.interpolate(from: start, to: end, progress: 10), end)

        let midpoint = RouteProgressService.interpolate(from: start, to: end, progress: 0.5)
        XCTAssertEqual(midpoint.x, 0.5, accuracy: 0.000_001)
        XCTAssertEqual(midpoint.y, 0.6, accuracy: 0.000_001)
        XCTAssertEqual(midpoint, RouteProgressService.interpolate(from: start, to: end, progress: 0.5))
    }

    func testRegionPolygonsContainTheirAnchorsAndResolveBroadTapTargets() throws {
        XCTAssertEqual(GameContent.worldMapHitAreas.count, 6)
        for hitArea in GameContent.worldMapHitAreas {
            XCTAssertGreaterThanOrEqual(hitArea.normalizedPolygonPoints.count, 3)
            XCTAssertTrue(hitArea.contains(hitArea.selectionAnchor), "Selection anchor escaped \(hitArea.regionID)")
            XCTAssertTrue(hitArea.contains(hitArea.accessibilityAnchor), "Accessibility anchor escaped \(hitArea.regionID)")
        }

        XCTAssertEqual(
            RegionHitAreaResolver.region(at: .init(x: 0.40, y: 0.57), in: GameContent.worldMapHitAreas),
            .hearthwood
        )
        XCTAssertEqual(
            RegionHitAreaResolver.region(at: .init(x: 0.78, y: 0.58), in: GameContent.worldMapHitAreas),
            .winterwilds
        )
        XCTAssertEqual(
            RegionHitAreaResolver.region(at: .init(x: 0.64, y: 0.18), in: GameContent.worldMapHitAreas),
            .greenwayCrossing
        )
        XCTAssertNil(RegionHitAreaResolver.region(at: .init(x: -0.2, y: 0.5), in: GameContent.worldMapHitAreas))
    }

    func testWorldMapSceneSelectionUsesPolygonAndInvokesCallback() {
        let scene = WorldMapScene(art: PlaceholderMapArtFactory(), size: CGSize(width: 390, height: 720))
        var selected: RegionID?
        scene.onRegionTapped = { selected = $0 }

        let winterTap = CGPoint(
            x: GameContent.worldMap.contentBounds.width * 0.78,
            y: GameContent.worldMap.contentBounds.height * 0.58
        )
        XCTAssertEqual(scene.selectRegion(at: winterTap), .winterwilds)
        XCTAssertEqual(selected, .winterwilds)
        XCTAssertEqual(scene.selectedRegionID, .winterwilds)
    }

    func testPrimaryNavigationDestinationsPreserveHierarchyAndInspectLockedRegions() {
        let fresh = GameSaveSnapshot.fresh()
        XCTAssertEqual(
            WorldMapNavigationPolicy.primaryDestination(
                for: GameContent.hearthwood,
                state: RegionProgressionService.state(for: .hearthwood, in: fresh)
            ),
            .greatTreeDen
        )
        XCTAssertEqual(
            WorldMapNavigationPolicy.primaryDestination(
                for: GameContent.winterwilds,
                state: RegionProgressionService.state(for: .winterwilds, in: fresh)
            ),
            .regionalMap(.winterwilds)
        )
        XCTAssertEqual(
            WorldMapNavigationPolicy.primaryDestination(
                for: GameContent.greenwayCrossing,
                state: .locked
            ),
            .information
        )
        XCTAssertEqual(
            WorldMapNavigationPolicy.primaryDestination(
                for: GameContent.westernHarbor,
                state: .future
            ),
            .information
        )
    }

    func testExactAdventureProgressOnlyChangesRegionalMarkerState() {
        let before = GameSaveSnapshot.fresh()
        var after = before
        let index = after.adventureProgress.firstIndex(where: { $0.adventureID == .snowlinePath })!
        after.adventureProgress[index].accumulatedDistanceMeters = 4_250

        XCTAssertEqual(
            WorldMapSceneRenderState.make(from: before, reducedMotion: false),
            WorldMapSceneRenderState.make(from: after, reducedMotion: false)
        )
        XCTAssertNotEqual(
            RegionalRouteSceneRenderState.make(from: before, reducedMotion: false).markerPosition,
            RegionalRouteSceneRenderState.make(from: after, reducedMotion: false).markerPosition
        )
    }

    func testGeneratedProviderFallsBackWhenAssetsAreMissing() {
        let provider = GeneratedMapArtProvider(textureLoader: { _ in nil })
        let bounds = CGRect(x: 0, y: 0, width: 900, height: 1_200)
        XCTAssertEqual(provider.worldBackdrop(in: bounds).name, "fallback-world-backdrop")
        XCTAssertEqual(provider.regionalBackdrop(in: bounds).name, "fallback-winterwilds-backdrop")
        XCTAssertEqual(provider.sipoExpeditionMarker(name: "Sipo").name, "fallback-sipo-marker")
    }

    func testProductionProviderLoadsIntegratedGeneratedBases() {
        let provider = GeneratedMapArtProvider()
        let bounds = CGRect(x: 0, y: 0, width: 900, height: 1_200)
        XCTAssertEqual(provider.worldBackdrop(in: bounds).name, "generated-world-backdrop")
        XCTAssertEqual(provider.regionalBackdrop(in: bounds).name, "generated-winterwilds-backdrop")
    }

    func testMarkerUsesAdventureSegmentAtZeroHalfAndFullProgress() throws {
        let segment = try XCTUnwrap(GameContent.winterwildsRoute.segments.first(where: { $0.adventureID == .snowlinePath }))
        let start = GameContent.routeNode(segment.fromNodeID).normalizedMapPosition
        let end = GameContent.routeNode(segment.toNodeID).normalizedMapPosition
        XCTAssertEqual(RouteProgressService.markerPosition(for: .snowlinePath, progress: 0), start)
        XCTAssertEqual(RouteProgressService.markerPosition(for: .snowlinePath, progress: 1), end)

        let half = try XCTUnwrap(RouteProgressService.markerPosition(for: .snowlinePath, progress: 0.5))
        XCTAssertEqual(half.x, (start.x + end.x) / 2, accuracy: 0.000_001)
        XCTAssertEqual(half.y, (start.y + end.y) / 2, accuracy: 0.000_001)
    }

    func testSwitchingAdventureAndViewingHomePreserveProgress() {
        var save = GameSaveSnapshot.fresh()
        _ = AdventureProgressEngine.advance(distanceMeters: 10_000, save: &save)
        _ = AdventureProgressEngine.advance(distanceMeters: 4_000, save: &save)
        let frozenBefore = progress(.frozenPines, in: save).accumulatedDistanceMeters

        XCTAssertTrue(AdventureProgressEngine.setActive(.snowlinePath, in: &save))
        XCTAssertEqual(progress(.frozenPines, in: save).accumulatedDistanceMeters, frozenBefore)

        let snapshotBeforeHome = save
        _ = RegionProgressionService.state(for: .hearthwood, in: save)
        _ = RouteProgressService.expeditionMarkerPosition(in: save)
        XCTAssertEqual(save, snapshotBeforeHome)
    }

    func testMigrationPreservesExistingStateAndAddsOnlyDerivedDefaults() {
        var legacy = GameSaveSnapshot.fresh()
        legacy.unlockedRegions = [.winterwilds]
        legacy.playerCompanion.totalBondPoints = 12_345
        legacy.addInventory(.stick, quantity: 9)
        if let index = legacy.denObjects.firstIndex(where: { $0.objectID == .mossyWaterHole }) {
            legacy.denObjects[index].built = true
        }
        for index in legacy.adventureProgress.indices {
            legacy.adventureProgress[index].completionCount = 1
            legacy.adventureProgress[index].completionState = .complete
            legacy.adventureProgress[index].active = false
        }
        legacy.unlockedHomeAreas.remove(.winterHaven)

        let migrated = GameSaveMigration.reconciled(legacy)
        XCTAssertTrue(migrated.unlockedRegions.isSuperset(of: [.hearthwood, .winterwilds]))
        XCTAssertTrue(migrated.unlockedHomeAreas.contains(.winterHaven))
        XCTAssertEqual(migrated.playerCompanion.totalBondPoints, 12_345)
        XCTAssertEqual(migrated.inventoryQuantity(.stick), 9)
        XCTAssertTrue(migrated.denObjects.first(where: { $0.objectID == .mossyWaterHole })?.built == true)
        XCTAssertEqual(migrated.adventureProgress, legacy.adventureProgress)
    }

    private func progress(_ id: AdventureID, in save: GameSaveSnapshot) -> AdventureProgress {
        save.adventureProgress.first(where: { $0.adventureID == id }) ?? AdventureProgress(adventureID: id)
    }
}
