import Foundation

public enum CompanionID: String, Codable, CaseIterable, Sendable { case sipo }

public enum AdventureID: String, Codable, CaseIterable, Sendable {
    case snowlinePath, frozenPines, frostpeakAscent
}

public enum RegionID: String, Codable, CaseIterable, Sendable { case winterwilds }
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

public struct RegionDefinition: Codable, Equatable, Sendable {
    public let id: RegionID
    public let name: String
    public let description: String
    public let adventureIDs: [AdventureID]
    public let unlockedHomeAreaID: HomeAreaID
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
        unlockedRegions: Set<RegionID> = [.winterwilds],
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
