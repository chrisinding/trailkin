import Foundation

public enum CompanionID: String, Codable, CaseIterable, Sendable { case sipo }

public enum AdventureID: String, Codable, CaseIterable, Sendable {
    case snowlinePath, frozenPines, frostpeakAscent
}

public enum RegionID: String, Codable, CaseIterable, Sendable {
    case hearthwood
    case winterwilds
    case greenwayCrossing
    case ambercoast
    case northernPass
    case westernHarbor
    case riverlands
    case sunwardGrove
    case mistboundIsles
}

public enum WorldMapID: String, Codable, CaseIterable, Sendable { case firstLand }
public enum RouteMapID: String, Codable, CaseIterable, Sendable { case winterwilds }
public enum RouteNodeID: String, Codable, CaseIterable, Sendable {
    case hearthwoodRoad
    case snowlinePath
    case frozenPines
    case frostpeakAscent
}

public enum RegionBiome: String, Codable, CaseIterable, Sendable {
    case woodland, winter, meadow, marsh, coast, mountain, jungle, desert, ruins, ocean
}

public enum RegionConnectionType: String, Codable, CaseIterable, Sendable {
    case road, trail, mountainPass, bridge, seaRoute, tunnel
}

public enum FutureContentState: String, Codable, CaseIterable, Sendable {
    case available, locked, hinted, futureRelease
}

public enum RegionPathStyle: String, Codable, CaseIterable, Sendable {
    case forestRoad, meadowRoad, coastalTrail, snowTrail, mountainPass, brokenRoad, foggySeaRoute
}

public enum LockedPathAppearance: String, Codable, CaseIterable, Sendable {
    case faded, broken, fog, lockedGate, incompleteBridge, cloudCover, unlitSignpost
}

public enum RegionUnlockRequirement: Codable, Equatable, Sendable {
    case always
    case completeRegion(RegionID)
    case completeAnyRegion([RegionID])
    case completeAdventure(AdventureID)
    case futureRelease
}

public enum RegionMapState: String, Codable, CaseIterable, Sendable {
    case unlocked, active, completed, locked, inaccessible, future

    public var accessibleDescription: String {
        switch self {
        case .unlocked: "Available"
        case .active: "Current expedition"
        case .completed: "Completed, replay available"
        case .locked: "Locked"
        case .inaccessible: "Inaccessible"
        case .future: "Future journey"
        }
    }
}

public enum RegionConnectionState: String, Codable, CaseIterable, Sendable {
    case available, locked, future, revealedFuture
}

public enum RouteNodeState: String, Codable, CaseIterable, Sendable {
    case locked, available, active, complete, replayable

    public var accessibleDescription: String {
        switch self {
        case .locked: "Locked"
        case .available: "Available"
        case .active: "Active"
        case .complete: "Complete"
        case .replayable: "Complete, replay available"
        }
    }
}

public struct NormalizedMapPoint: Codable, Equatable, Sendable {
    public let x: Double
    public let y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

/// Presentation-only geography used to make broad illustrated regions tappable.
/// These polygons never participate in progression, persistence, or world graph rules.
public struct RegionHitAreaDefinition: Codable, Equatable, Sendable, Identifiable {
    public var id: RegionID { regionID }
    public let regionID: RegionID
    public let normalizedPolygonPoints: [NormalizedMapPoint]
    public let accessibilityAnchor: NormalizedMapPoint
    public let selectionAnchor: NormalizedMapPoint
    public let labelAnchor: NormalizedMapPoint

    public init(
        regionID: RegionID,
        normalizedPolygonPoints: [NormalizedMapPoint],
        accessibilityAnchor: NormalizedMapPoint,
        selectionAnchor: NormalizedMapPoint,
        labelAnchor: NormalizedMapPoint
    ) {
        self.regionID = regionID
        self.normalizedPolygonPoints = normalizedPolygonPoints
        self.accessibilityAnchor = accessibilityAnchor
        self.selectionAnchor = selectionAnchor
        self.labelAnchor = labelAnchor
    }

    public func contains(_ point: NormalizedMapPoint) -> Bool {
        guard normalizedPolygonPoints.count >= 3 else { return false }
        var isInside = false
        var previous = normalizedPolygonPoints[normalizedPolygonPoints.count - 1]

        for current in normalizedPolygonPoints {
            if point.isOnSegment(from: previous, to: current) { return true }
            let crossesHorizontalRay = (current.y > point.y) != (previous.y > point.y)
            if crossesHorizontalRay {
                let intersectionX = (previous.x - current.x) * (point.y - current.y)
                    / (previous.y - current.y) + current.x
                if point.x < intersectionX { isInside.toggle() }
            }
            previous = current
        }
        return isInside
    }
}

public enum RegionHitAreaResolver {
    public static func region(
        at point: NormalizedMapPoint,
        in definitions: [RegionHitAreaDefinition]
    ) -> RegionID? {
        definitions
            .filter { $0.contains(point) }
            .min { lhs, rhs in
                point.squaredDistance(to: lhs.selectionAnchor) < point.squaredDistance(to: rhs.selectionAnchor)
            }?
            .regionID
    }
}

public enum RegionSelectionDestination: Equatable, Sendable {
    case greatTreeDen
    case regionalMap(RouteMapID)
    case information
}

public enum WorldMapNavigationPolicy {
    public static func primaryDestination(
        for region: RegionDefinition,
        state: RegionMapState
    ) -> RegionSelectionDestination {
        if region.id == .hearthwood { return .greatTreeDen }
        if let routeID = region.routeDefinitionID,
           state != .locked,
           state != .inaccessible,
           state != .future {
            return .regionalMap(routeID)
        }
        return .information
    }
}

private extension NormalizedMapPoint {
    func squaredDistance(to other: NormalizedMapPoint) -> Double {
        let dx = x - other.x
        let dy = y - other.y
        return dx * dx + dy * dy
    }

    func isOnSegment(from start: NormalizedMapPoint, to end: NormalizedMapPoint) -> Bool {
        let cross = (y - start.y) * (end.x - start.x) - (x - start.x) * (end.y - start.y)
        guard abs(cross) <= 0.000_000_1 else { return false }
        let dot = (x - start.x) * (end.x - start.x) + (y - start.y) * (end.y - start.y)
        guard dot >= 0 else { return false }
        let lengthSquared = start.squaredDistance(to: end)
        return dot <= lengthSquared
    }
}

public struct MapContentBounds: Codable, Equatable, Sendable {
    public let width: Double
    public let height: Double

    public init(width: Double, height: Double) {
        self.width = width
        self.height = height
    }
}
public enum HomeAreaID: String, Codable, CaseIterable, Sendable { case greatTreeDen, winterHaven }

public enum ItemID: String, Codable, CaseIterable, Sendable {
    case stick, smoothStone, wildflower, silverPinecone, frozenFlower, frostCrystal
    case winterBedBlueprint, frostLanternBlueprint, frostfireHearthBlueprint
}

public enum DenZone: String, Codable, CaseIterable, Sendable {
    case bedNook, shelves, waterFeature, workshop, storage, rug, bowls, lanterns, companionArea, trailEntrance
}

public enum DenObjectID: String, Codable, CaseIterable, Sendable {
    case basicBed, basicBowls, smallStorageChest, simpleLantern, basicRug
    case mossyWaterHole, woodenShelves, explorerWorkbench, frostfireHearth
}

public enum ItemRarity: String, Codable, CaseIterable, Sendable {
    case common, uncommon, rare, blueprint
}

public enum AdventureCompletionState: String, Codable, Sendable { case incomplete, complete }
public enum DayPhase: String, Codable, CaseIterable, Sendable { case dawn, day, dusk, night }

public struct CompanionDefinition: Codable, Equatable, Sendable {
    public let id: CompanionID
    public let name: String
    public let description: String
    public let placeholderVisualStyle: String
    public let bondRanks: [String]

    public init(id: CompanionID, name: String, description: String, placeholderVisualStyle: String, bondRanks: [String]) {
        self.id = id
        self.name = name
        self.description = description
        self.placeholderVisualStyle = placeholderVisualStyle
        self.bondRanks = bondRanks
    }
}

public struct PlayerCompanion: Codable, Equatable, Sendable {
    public var companionID: CompanionID
    public var customName: String
    public var totalBondPoints: Int
    public var visibleBondLevel: Int
    public var currentBondTitle: String
    public var selectedCosmeticIDs: [String]

    public init(
        companionID: CompanionID = .sipo,
        customName: String = "Sipo",
        totalBondPoints: Int = 0,
        visibleBondLevel: Int = 1,
        currentBondTitle: String = "New Friend",
        selectedCosmeticIDs: [String] = []
    ) {
        self.companionID = companionID
        self.customName = customName
        self.totalBondPoints = totalBondPoints
        self.visibleBondLevel = visibleBondLevel
        self.currentBondTitle = currentBondTitle
        self.selectedCosmeticIDs = selectedCosmeticIDs
    }
}

public struct WorldMapDefinition: Codable, Equatable, Sendable, Identifiable {
    public let id: WorldMapID
    public let name: String
    public let regionIDs: [RegionID]
    public let startingRegionID: RegionID
    public let initialCameraPosition: NormalizedMapPoint
    public let contentBounds: MapContentBounds

    public init(
        id: WorldMapID,
        name: String,
        regionIDs: [RegionID],
        startingRegionID: RegionID,
        initialCameraPosition: NormalizedMapPoint,
        contentBounds: MapContentBounds
    ) {
        self.id = id
        self.name = name
        self.regionIDs = regionIDs
        self.startingRegionID = startingRegionID
        self.initialCameraPosition = initialCameraPosition
        self.contentBounds = contentBounds
    }
}

public struct RegionDefinition: Codable, Equatable, Sendable, Identifiable {
    public let id: RegionID
    public let name: String
    public let description: String
    public let biome: RegionBiome
    public let normalizedMapPosition: NormalizedMapPoint
    public let connectedRegionIDs: [RegionID]
    public let unlockRequirement: RegionUnlockRequirement
    public let routeDefinitionID: RouteMapID?
    public let denExpansionID: HomeAreaID?
    public let placeholderAppearance: String
    public let futureContentState: FutureContentState
    public let adventureIDs: [AdventureID]

    public init(
        id: RegionID,
        name: String,
        description: String,
        biome: RegionBiome,
        normalizedMapPosition: NormalizedMapPoint,
        connectedRegionIDs: [RegionID],
        unlockRequirement: RegionUnlockRequirement,
        routeDefinitionID: RouteMapID?,
        denExpansionID: HomeAreaID?,
        placeholderAppearance: String,
        futureContentState: FutureContentState,
        adventureIDs: [AdventureID]
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.biome = biome
        self.normalizedMapPosition = normalizedMapPosition
        self.connectedRegionIDs = connectedRegionIDs
        self.unlockRequirement = unlockRequirement
        self.routeDefinitionID = routeDefinitionID
        self.denExpansionID = denExpansionID
        self.placeholderAppearance = placeholderAppearance
        self.futureContentState = futureContentState
        self.adventureIDs = adventureIDs
    }
}

public struct RegionConnectionDefinition: Codable, Equatable, Sendable, Identifiable {
    public let id: String
    public let fromRegionID: RegionID
    public let toRegionID: RegionID
    public let visualPathStyle: RegionPathStyle
    public let lockedAppearance: LockedPathAppearance
    public let connectionType: RegionConnectionType
    public let bidirectional: Bool
    public let unlockRequirement: RegionUnlockRequirement

    public init(
        id: String,
        fromRegionID: RegionID,
        toRegionID: RegionID,
        visualPathStyle: RegionPathStyle,
        lockedAppearance: LockedPathAppearance,
        connectionType: RegionConnectionType,
        bidirectional: Bool,
        unlockRequirement: RegionUnlockRequirement
    ) {
        self.id = id
        self.fromRegionID = fromRegionID
        self.toRegionID = toRegionID
        self.visualPathStyle = visualPathStyle
        self.lockedAppearance = lockedAppearance
        self.connectionType = connectionType
        self.bidirectional = bidirectional
        self.unlockRequirement = unlockRequirement
    }

    public var isValid: Bool { fromRegionID != toRegionID }

    public func connects(_ first: RegionID, _ second: RegionID) -> Bool {
        (fromRegionID == first && toRegionID == second) ||
        (bidirectional && fromRegionID == second && toRegionID == first)
    }
}

public struct RouteNodeDefinition: Codable, Equatable, Sendable, Identifiable {
    public let id: RouteNodeID
    public let name: String
    public let normalizedMapPosition: NormalizedMapPoint
    public let adventureID: AdventureID?
    public let placeholderAppearance: String

    public init(
        id: RouteNodeID,
        name: String,
        normalizedMapPosition: NormalizedMapPoint,
        adventureID: AdventureID?,
        placeholderAppearance: String
    ) {
        self.id = id
        self.name = name
        self.normalizedMapPosition = normalizedMapPosition
        self.adventureID = adventureID
        self.placeholderAppearance = placeholderAppearance
    }
}

public struct RouteSegmentDefinition: Codable, Equatable, Sendable, Identifiable {
    public let id: String
    public let fromNodeID: RouteNodeID
    public let toNodeID: RouteNodeID
    public let adventureID: AdventureID

    public init(id: String, fromNodeID: RouteNodeID, toNodeID: RouteNodeID, adventureID: AdventureID) {
        self.id = id
        self.fromNodeID = fromNodeID
        self.toNodeID = toNodeID
        self.adventureID = adventureID
    }
}

public struct RouteMapDefinition: Codable, Equatable, Sendable, Identifiable {
    public let id: RouteMapID
    public let regionID: RegionID
    public let routeNodeIDs: [RouteNodeID]
    public let entryNodeID: RouteNodeID
    public let completionLandmarkID: RouteNodeID
    public let segments: [RouteSegmentDefinition]
    public let contentBounds: MapContentBounds

    public init(
        id: RouteMapID,
        regionID: RegionID,
        routeNodeIDs: [RouteNodeID],
        entryNodeID: RouteNodeID,
        completionLandmarkID: RouteNodeID,
        segments: [RouteSegmentDefinition],
        contentBounds: MapContentBounds
    ) {
        self.id = id
        self.regionID = regionID
        self.routeNodeIDs = routeNodeIDs
        self.entryNodeID = entryNodeID
        self.completionLandmarkID = completionLandmarkID
        self.segments = segments
        self.contentBounds = contentBounds
    }
}

public struct AdventureDefinition: Codable, Equatable, Sendable, Identifiable {
    public let id: AdventureID
    public let name: String
    public let description: String
    public let requiredDistanceMeters: Double
    public let completionReward: ItemID
    public let possibleDiscoveries: [ItemID]
}

public struct AdventureProgress: Codable, Equatable, Sendable, Identifiable {
    public var id: AdventureID { adventureID }
    public let adventureID: AdventureID
    public var accumulatedDistanceMeters: Double
    public var completionState: AdventureCompletionState
    public var completionCount: Int
    public var firstCompletionDate: Date?
    public var firstCompletionRewardClaimed: Bool
    public var unlocked: Bool
    public var active: Bool

    public init(adventureID: AdventureID, unlocked: Bool = false, active: Bool = false) {
        self.adventureID = adventureID
        self.accumulatedDistanceMeters = 0
        self.completionState = .incomplete
        self.completionCount = 0
        self.firstCompletionDate = nil
        self.firstCompletionRewardClaimed = false
        self.unlocked = unlocked
        self.active = active
    }
}

public struct InventoryEntry: Codable, Equatable, Sendable, Identifiable {
    public var id: ItemID { itemID }
    public let itemID: ItemID
    public var quantity: Int
}

public struct ItemDefinition: Codable, Equatable, Sendable, Identifiable {
    public let id: ItemID
    public let name: String
    public let rarity: ItemRarity
    public let regionSource: String
    public let description: String
    public let placeholderSymbol: String
}

public struct LootEntry: Codable, Equatable, Sendable {
    public let itemID: ItemID
    public let weight: Int
}

public struct PendingLoot: Codable, Equatable, Sendable, Identifiable {
    public let id: Int
    public let itemID: ItemID
    public let sourceAdventureID: AdventureID
}

public struct MaterialCost: Codable, Equatable, Sendable {
    public let itemID: ItemID
    public let quantity: Int

    public init(_ itemID: ItemID, _ quantity: Int) {
        self.itemID = itemID
        self.quantity = quantity
    }
}

public struct DenObjectDefinition: Codable, Equatable, Sendable, Identifiable {
    public let id: DenObjectID
    public let name: String
    public let zone: DenZone
    public let level: Int
    public let maximumLevel: Int
    public let constructionCost: [MaterialCost]
    public let requiredBlueprintID: ItemID?
    public let placeholderAppearance: String
    public let description: String
}

public struct DenObjectState: Codable, Equatable, Sendable, Identifiable {
    public var id: DenObjectID { objectID }
    public let objectID: DenObjectID
    public var built: Bool
    public var level: Int
}

public struct BondRewardDefinition: Codable, Equatable, Sendable, Identifiable {
    public var id: Int { level }
    public let level: Int
    public let title: String
    public let description: String
}

public struct GameSaveSnapshot: Codable, Equatable, Sendable {
    public static let currentVersion = 1

    public var saveVersion: Int
    public var onboardingCompleted: Bool
    public var playerCompanion: PlayerCompanion
    public var lifetimeWalkingDistanceMeters: Double
    public var adventureProgress: [AdventureProgress]
    public var unlockedRegions: Set<RegionID>
    public var unlockedHomeAreas: Set<HomeAreaID>
    public var inventory: [InventoryEntry]
    public var blueprintUnlocks: Set<ItemID>
    public var denObjects: [DenObjectState]
    public var pendingLoot: [PendingLoot]
    public var pendingLootSequence: Int
    public var partialDistanceTowardLootRoll: Double
    public var unallocatedDistanceMeters: Double
    public var deterministicRandomSeed: UInt64
    public var dayPhaseOverride: DayPhase?

    public init(
        saveVersion: Int = currentVersion,
        onboardingCompleted: Bool = false,
        playerCompanion: PlayerCompanion = PlayerCompanion(),
        lifetimeWalkingDistanceMeters: Double = 0,
        adventureProgress: [AdventureProgress],
        unlockedRegions: Set<RegionID> = [.hearthwood, .winterwilds],
        unlockedHomeAreas: Set<HomeAreaID> = [.greatTreeDen],
        inventory: [InventoryEntry] = [],
        blueprintUnlocks: Set<ItemID> = [],
        denObjects: [DenObjectState],
        pendingLoot: [PendingLoot] = [],
        pendingLootSequence: Int = 0,
        partialDistanceTowardLootRoll: Double = 0,
        unallocatedDistanceMeters: Double = 0,
        deterministicRandomSeed: UInt64 = 0x5EED,
        dayPhaseOverride: DayPhase? = nil
    ) {
        self.saveVersion = saveVersion
        self.onboardingCompleted = onboardingCompleted
        self.playerCompanion = playerCompanion
        self.lifetimeWalkingDistanceMeters = lifetimeWalkingDistanceMeters
        self.adventureProgress = adventureProgress
        self.unlockedRegions = unlockedRegions
        self.unlockedHomeAreas = unlockedHomeAreas
        self.inventory = inventory
        self.blueprintUnlocks = blueprintUnlocks
        self.denObjects = denObjects
        self.pendingLoot = pendingLoot
        self.pendingLootSequence = pendingLootSequence
        self.partialDistanceTowardLootRoll = partialDistanceTowardLootRoll
        self.unallocatedDistanceMeters = unallocatedDistanceMeters
        self.deterministicRandomSeed = deterministicRandomSeed
        self.dayPhaseOverride = dayPhaseOverride
    }

    public static func fresh() -> GameSaveSnapshot {
        GameSaveSnapshot(
            adventureProgress: AdventureID.allCases.map {
                AdventureProgress(adventureID: $0, unlocked: $0 == .snowlinePath, active: $0 == .snowlinePath)
            },
            denObjects: DenObjectID.allCases.map {
                DenObjectState(objectID: $0, built: GameContent.initiallyBuiltDenObjects.contains($0), level: GameContent.initiallyBuiltDenObjects.contains($0) ? 1 : 0)
            }
        )
    }

    public var activeAdventureID: AdventureID? {
        adventureProgress.first(where: { $0.active })?.adventureID
    }

    public func inventoryQuantity(_ itemID: ItemID) -> Int {
        inventory.first(where: { $0.itemID == itemID })?.quantity ?? 0
    }

    public mutating func addInventory(_ itemID: ItemID, quantity: Int = 1) {
        guard quantity > 0 else { return }
        if let index = inventory.firstIndex(where: { $0.itemID == itemID }) {
            inventory[index].quantity += quantity
        } else {
            inventory.append(InventoryEntry(itemID: itemID, quantity: quantity))
        }
    }

    public mutating func setInventory(_ itemID: ItemID, quantity: Int) {
        inventory.removeAll(where: { $0.itemID == itemID })
        if quantity > 0 { inventory.append(InventoryEntry(itemID: itemID, quantity: quantity)) }
    }
}
