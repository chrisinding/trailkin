import Foundation

public enum GameContent {
    public static let sipo = CompanionDefinition(
        id: .sipo,
        name: "Sipo",
        description: "A curious, calm trail dog who always notices the small wonders along the way.",
        placeholderVisualStyle: "Warm brown blocky dog, dark muzzle, floppy ears, red neckerchief, explorer pack.",
        bondRanks: ["New Friend", "Walking Buddy", "Trusted Trailmate", "Best Friend", "Kindred Spirit"]
    )

    public static let winterwilds = RegionDefinition(
        id: .winterwilds,
        name: "Winterwilds",
        description: "Snow-soft trails, silver pines, and a warm light waiting beyond the frost.",
        adventureIDs: [.snowlinePath, .frozenPines, .frostpeakAscent],
        unlockedHomeAreaID: .winterHaven
    )

    public static let adventures: [AdventureDefinition] = [
        AdventureDefinition(
            id: .snowlinePath,
            name: "Snowline Path",
            description: "Follow the first quiet trail into the Winterwilds.",
            requiredDistanceMeters: 10_000,
            completionReward: .winterBedBlueprint,
            possibleDiscoveries: [.stick, .smoothStone, .wildflower, .silverPinecone, .frozenFlower]
        ),
        AdventureDefinition(
            id: .frozenPines,
            name: "The Frozen Pines",
            description: "Explore a silver forest where flowers bloom beneath the snow.",
            requiredDistanceMeters: 30_000,
            completionReward: .frostLanternBlueprint,
            possibleDiscoveries: [.stick, .smoothStone, .silverPinecone, .frozenFlower, .frostCrystal]
        ),
        AdventureDefinition(
            id: .frostpeakAscent,
            name: "Frostpeak Ascent",
            description: "Climb toward the blue fire glowing at the crown of the Winterwilds.",
            requiredDistanceMeters: 60_000,
            completionReward: .frostfireHearthBlueprint,
            possibleDiscoveries: [.smoothStone, .silverPinecone, .frozenFlower, .frostCrystal]
        )
    ]

    public static let items: [ItemDefinition] = [
        ItemDefinition(id: .stick, name: "Stick", rarity: .common, regionSource: "Winterwilds", description: "Good, sturdy kindling and building timber.", placeholderSymbol: "／"),
        ItemDefinition(id: .smoothStone, name: "Smooth Stone", rarity: .common, regionSource: "Winterwilds", description: "A river-worn stone, cool and pleasing to hold.", placeholderSymbol: "●"),
        ItemDefinition(id: .wildflower, name: "Wildflower", rarity: .common, regionSource: "Winterwilds", description: "A tiny bloom that brings the trail indoors.", placeholderSymbol: "✿"),
        ItemDefinition(id: .silverPinecone, name: "Silver Pinecone", rarity: .uncommon, regionSource: "Winterwilds", description: "It shines softly in lantern light.", placeholderSymbol: "◆"),
        ItemDefinition(id: .frozenFlower, name: "Frozen Flower", rarity: .uncommon, regionSource: "Winterwilds", description: "Frost keeps its delicate petals forever bright.", placeholderSymbol: "❉"),
        ItemDefinition(id: .frostCrystal, name: "Frost Crystal", rarity: .rare, regionSource: "Winterwilds", description: "A rare shard humming with winter light.", placeholderSymbol: "✦"),
        ItemDefinition(id: .winterBedBlueprint, name: "Winter Bed Blueprint", rarity: .blueprint, regionSource: "Snowline Path", description: "A permanent plan for a snug winter bed.", placeholderSymbol: "▤"),
        ItemDefinition(id: .frostLanternBlueprint, name: "Frost Lantern Blueprint", rarity: .blueprint, regionSource: "The Frozen Pines", description: "A permanent plan for a cool-glowing lantern.", placeholderSymbol: "▤"),
        ItemDefinition(id: .frostfireHearthBlueprint, name: "Frostfire Hearth Blueprint", rarity: .blueprint, regionSource: "Frostpeak Ascent", description: "A permanent plan for a magical winter hearth.", placeholderSymbol: "▤")
    ]

    public static let lootTables: [AdventureID: [LootEntry]] = [
        .snowlinePath: [
            LootEntry(itemID: .stick, weight: 36), LootEntry(itemID: .smoothStone, weight: 31),
            LootEntry(itemID: .wildflower, weight: 21), LootEntry(itemID: .silverPinecone, weight: 10),
            LootEntry(itemID: .frozenFlower, weight: 2)
        ],
        .frozenPines: [
            LootEntry(itemID: .stick, weight: 30), LootEntry(itemID: .smoothStone, weight: 30),
            LootEntry(itemID: .silverPinecone, weight: 22), LootEntry(itemID: .frozenFlower, weight: 15),
            LootEntry(itemID: .frostCrystal, weight: 3)
        ],
        .frostpeakAscent: [
            LootEntry(itemID: .smoothStone, weight: 40), LootEntry(itemID: .silverPinecone, weight: 30),
            LootEntry(itemID: .frozenFlower, weight: 22), LootEntry(itemID: .frostCrystal, weight: 8)
        ]
    ]

    public static let denObjects: [DenObjectDefinition] = [
        DenObjectDefinition(id: .basicBed, name: "Basic Bed", zone: .bedNook, level: 1, maximumLevel: 1, constructionCost: [], requiredBlueprintID: nil, placeholderAppearance: "leaf bed", description: "A soft place for Sipo to curl up."),
        DenObjectDefinition(id: .basicBowls, name: "Basic Bowls", zone: .bowls, level: 1, maximumLevel: 1, constructionCost: [], requiredBlueprintID: nil, placeholderAppearance: "two clay bowls", description: "Simple bowls for water and trail snacks."),
        DenObjectDefinition(id: .smallStorageChest, name: "Small Storage Chest", zone: .storage, level: 1, maximumLevel: 1, constructionCost: [], requiredBlueprintID: nil, placeholderAppearance: "wood chest", description: "A little chest for important finds."),
        DenObjectDefinition(id: .simpleLantern, name: "Simple Lantern", zone: .lanterns, level: 1, maximumLevel: 1, constructionCost: [], requiredBlueprintID: nil, placeholderAppearance: "amber lantern", description: "A steady glow beneath the Great Tree."),
        DenObjectDefinition(id: .basicRug, name: "Basic Rug", zone: .rug, level: 1, maximumLevel: 1, constructionCost: [], requiredBlueprintID: nil, placeholderAppearance: "woven red rug", description: "A warm patch beneath muddy paws."),
        DenObjectDefinition(id: .mossyWaterHole, name: "Mossy Water Hole", zone: .waterFeature, level: 1, maximumLevel: 1, constructionCost: [.init(.smoothStone, 8), .init(.stick, 5), .init(.wildflower, 2)], requiredBlueprintID: nil, placeholderAppearance: "blue pool with mossy stones", description: "A clear pool tucked between soft mossy stones."),
        DenObjectDefinition(id: .woodenShelves, name: "Wooden Shelves", zone: .shelves, level: 1, maximumLevel: 1, constructionCost: [.init(.stick, 10), .init(.smoothStone, 3)], requiredBlueprintID: nil, placeholderAppearance: "timber shelves", description: "A home for little trail treasures."),
        DenObjectDefinition(id: .explorerWorkbench, name: "Explorer Workbench", zone: .workshop, level: 1, maximumLevel: 1, constructionCost: [.init(.stick, 15), .init(.smoothStone, 8), .init(.wildflower, 3)], requiredBlueprintID: nil, placeholderAppearance: "map-covered workbench", description: "A sturdy spot to plan the next journey."),
        DenObjectDefinition(id: .frostfireHearth, name: "Frostfire Hearth", zone: .trailEntrance, level: 1, maximumLevel: 1, constructionCost: [.init(.smoothStone, 20), .init(.frostCrystal, 3)], requiredBlueprintID: .frostfireHearthBlueprint, placeholderAppearance: "blue crystal hearth", description: "A rare hearth lit by gentle blue frostfire.")
    ]

    public static let initiallyBuiltDenObjects: Set<DenObjectID> = [.basicBed, .basicBowls, .smallStorageChest, .simpleLantern, .basicRug]

    public static let bondRewards: [BondRewardDefinition] = [
        .init(level: 2, title: "Happy Paws", description: "Unlocks an extra tail-wag reaction."),
        .init(level: 5, title: "Walking Buddy", description: "Unlocks a red trail-ball keepsake."),
        .init(level: 10, title: "Trusted Trailmate", description: "Unlocks a stargazing memory."),
        .init(level: 15, title: "Best Friend", description: "Unlocks a special den portrait."),
        .init(level: 20, title: "Kindred Spirit", description: "Unlocks Sipo's moonlit howl animation.")
    ]

    public static func adventure(_ id: AdventureID) -> AdventureDefinition {
        adventures.first(where: { $0.id == id }) ?? adventures[0]
    }

    public static func item(_ id: ItemID) -> ItemDefinition {
        items.first(where: { $0.id == id }) ?? items[0]
    }

    public static func denObject(_ id: DenObjectID) -> DenObjectDefinition {
        denObjects.first(where: { $0.id == id }) ?? denObjects[0]
    }
}

