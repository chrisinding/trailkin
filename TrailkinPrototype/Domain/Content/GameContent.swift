import Foundation

public enum GameContent {
    public static let sipo = CompanionDefinition(
        id: .sipo,
        name: "Sipo",
        description: "A curious, calm trail dog who always notices the small wonders along the way.",
        placeholderVisualStyle: "Warm brown blocky dog, dark muzzle, floppy ears, red neckerchief, explorer pack.",
        bondRanks: ["New Friend", "Walking Buddy", "Trusted Trailmate", "Best Friend", "Kindred Spirit"]
    )

    // Provisional world names stay centralized so narrative changes do not leak into scenes.
    public static let greenwayCrossingName = "Greenway Crossing"
    public static let ambercoastName = "Ambercoast"

    public static let hearthwood = RegionDefinition(
        id: .hearthwood,
        name: "Hearthwood",
        description: "A welcoming old forest of clearings, streams, and winding roads surrounding the Great Tree Den.",
        biome: .woodland,
        normalizedMapPosition: .init(x: 0.36, y: 0.52),
        connectedRegionIDs: [.winterwilds, .greenwayCrossing, .ambercoast, .westernHarbor],
        unlockRequirement: .always,
        routeDefinitionID: nil,
        denExpansionID: .greatTreeDen,
        placeholderAppearance: "great tree, dense green canopy, river bridge, forest crossroads",
        futureContentState: .available,
        adventureIDs: []
    )

    public static let winterwilds = RegionDefinition(
        id: .winterwilds,
        name: "Winterwilds",
        description: "Snow-soft trails, silver pines, and a warm light waiting beyond the frost.",
        biome: .winter,
        normalizedMapPosition: .init(x: 0.68, y: 0.57),
        connectedRegionIDs: [.hearthwood, .northernPass],
        unlockRequirement: .always,
        routeDefinitionID: .winterwilds,
        denExpansionID: .winterHaven,
        placeholderAppearance: "snowline, frozen pines, blue-white mountain trail",
        futureContentState: .available,
        adventureIDs: [.snowlinePath, .frozenPines, .frostpeakAscent]
    )

    public static let greenwayCrossing = RegionDefinition(
        id: .greenwayCrossing,
        name: greenwayCrossingName,
        description: "A gentle southern crossing where one road will eventually divide into several new journeys.",
        biome: .meadow,
        normalizedMapPosition: .init(x: 0.45, y: 0.28),
        connectedRegionIDs: [.hearthwood, .ambercoast, .riverlands, .sunwardGrove],
        unlockRequirement: .futureRelease,
        routeDefinitionID: nil,
        denExpansionID: nil,
        placeholderAppearance: "meadow gate, low bridge, three unlit signposts",
        futureContentState: .locked,
        adventureIDs: []
    )

    public static let ambercoast = RegionDefinition(
        id: .ambercoast,
        name: ambercoastName,
        description: "Wind-shaped trees and grassy cliffs overlook beaches, caves, and a distant lighthouse.",
        biome: .coast,
        normalizedMapPosition: .init(x: 0.18, y: 0.27),
        connectedRegionIDs: [.hearthwood, .greenwayCrossing, .westernHarbor],
        unlockRequirement: .completeAnyRegion([.hearthwood, .greenwayCrossing]),
        routeDefinitionID: nil,
        denExpansionID: nil,
        placeholderAppearance: "amber cliffs, lighthouse, beach and sea caves",
        futureContentState: .locked,
        adventureIDs: []
    )

    public static let northernPass = RegionDefinition(
        id: .northernPass,
        name: "Northern Pass",
        description: "A frozen gate beyond Frostpeak. The road is visible, but the territory beyond remains unnamed.",
        biome: .mountain,
        normalizedMapPosition: .init(x: 0.57, y: 0.87),
        connectedRegionIDs: [.winterwilds],
        unlockRequirement: .completeRegion(.winterwilds),
        routeDefinitionID: nil,
        denExpansionID: nil,
        placeholderAppearance: "blocked pass, watchtower and cloud-covered gate",
        futureContentState: .futureRelease,
        adventureIDs: []
    )

    public static let westernHarbor = RegionDefinition(
        id: .westernHarbor,
        name: "Western Harbor",
        description: "A broken pier and unlit harbor face a fog-covered sea route.",
        biome: .coast,
        normalizedMapPosition: .init(x: 0.095, y: 0.48),
        connectedRegionIDs: [.hearthwood, .ambercoast, .mistboundIsles],
        unlockRequirement: .futureRelease,
        routeDefinitionID: nil,
        denExpansionID: nil,
        placeholderAppearance: "broken pier, beached rowboat, ship silhouette in fog",
        futureContentState: .futureRelease,
        adventureIDs: []
    )

    public static let riverlands = RegionDefinition(
        id: .riverlands,
        name: "Riverlands Beyond",
        description: "A southern road fades among broad rivers and half-seen ruins.",
        biome: .marsh,
        normalizedMapPosition: .init(x: 0.45, y: 0.07),
        connectedRegionIDs: [.greenwayCrossing],
        unlockRequirement: .futureRelease,
        routeDefinitionID: nil,
        denExpansionID: nil,
        placeholderAppearance: "distant wetland silhouette and ruined arch",
        futureContentState: .hinted,
        adventureIDs: []
    )

    public static let sunwardGrove = RegionDefinition(
        id: .sunwardGrove,
        name: "Sunward Wilds",
        description: "A warm southeastern forest glimpsed beyond the crossing.",
        biome: .jungle,
        normalizedMapPosition: .init(x: 0.72, y: 0.13),
        connectedRegionIDs: [.greenwayCrossing],
        unlockRequirement: .futureRelease,
        routeDefinitionID: nil,
        denExpansionID: nil,
        placeholderAppearance: "warm forest canopy behind gold mist",
        futureContentState: .hinted,
        adventureIDs: []
    )

    public static let mistboundIsles = RegionDefinition(
        id: .mistboundIsles,
        name: "Mistbound Sea",
        description: "Only the outline of an island can be seen beyond the western fog.",
        biome: .ocean,
        normalizedMapPosition: .init(x: 0.015, y: 0.64),
        connectedRegionIDs: [.westernHarbor],
        unlockRequirement: .futureRelease,
        routeDefinitionID: nil,
        denExpansionID: nil,
        placeholderAppearance: "island and ship silhouettes behind sea fog",
        futureContentState: .hinted,
        adventureIDs: []
    )

    public static let regions: [RegionDefinition] = [
        hearthwood, winterwilds, greenwayCrossing, ambercoast, northernPass,
        westernHarbor, riverlands, sunwardGrove, mistboundIsles
    ]

    public static let worldMap = WorldMapDefinition(
        id: .firstLand,
        name: "The First Land",
        regionIDs: regions.map(\.id),
        startingRegionID: .hearthwood,
        initialCameraPosition: .init(x: 0.40, y: 0.52),
        contentBounds: .init(width: 900, height: 1_200)
    )

    /// Tappable footprints for the major illustrated regions shown on the production world map.
    /// Future southern lands remain atmospheric background until they become first-class regions.
    public static let worldMapHitAreas: [RegionHitAreaDefinition] = [
        .init(
            regionID: .westernHarbor,
            normalizedPolygonPoints: [
                .init(x: 0.00, y: 0.10), .init(x: 0.18, y: 0.10), .init(x: 0.22, y: 0.25),
                .init(x: 0.15, y: 0.34), .init(x: 0.02, y: 0.31)
            ],
            accessibilityAnchor: .init(x: 0.09, y: 0.20),
            selectionAnchor: .init(x: 0.09, y: 0.20),
            labelAnchor: .init(x: 0.20, y: 0.31)
        ),
        .init(
            regionID: .ambercoast,
            normalizedPolygonPoints: [
                .init(x: 0.05, y: 0.00), .init(x: 0.38, y: 0.00), .init(x: 0.42, y: 0.18),
                .init(x: 0.34, y: 0.35), .init(x: 0.17, y: 0.38), .init(x: 0.04, y: 0.28)
            ],
            accessibilityAnchor: .init(x: 0.22, y: 0.20),
            selectionAnchor: .init(x: 0.22, y: 0.20),
            labelAnchor: .init(x: 0.21, y: 0.12)
        ),
        .init(
            regionID: .greenwayCrossing,
            normalizedPolygonPoints: [
                .init(x: 0.35, y: 0.00), .init(x: 0.94, y: 0.00), .init(x: 0.93, y: 0.34),
                .init(x: 0.74, y: 0.40), .init(x: 0.52, y: 0.35), .init(x: 0.40, y: 0.25)
            ],
            accessibilityAnchor: .init(x: 0.64, y: 0.22),
            selectionAnchor: .init(x: 0.64, y: 0.22),
            labelAnchor: .init(x: 0.58, y: 0.18)
        ),
        .init(
            regionID: .hearthwood,
            normalizedPolygonPoints: [
                .init(x: 0.18, y: 0.33), .init(x: 0.49, y: 0.33), .init(x: 0.59, y: 0.49),
                .init(x: 0.56, y: 0.73), .init(x: 0.37, y: 0.80), .init(x: 0.19, y: 0.68)
            ],
            accessibilityAnchor: .init(x: 0.40, y: 0.57),
            selectionAnchor: .init(x: 0.40, y: 0.57),
            labelAnchor: .init(x: 0.31, y: 0.70)
        ),
        .init(
            regionID: .winterwilds,
            normalizedPolygonPoints: [
                .init(x: 0.52, y: 0.34), .init(x: 0.97, y: 0.34), .init(x: 0.97, y: 0.82),
                .init(x: 0.77, y: 0.83), .init(x: 0.58, y: 0.72), .init(x: 0.54, y: 0.53)
            ],
            accessibilityAnchor: .init(x: 0.75, y: 0.57),
            selectionAnchor: .init(x: 0.75, y: 0.57),
            labelAnchor: .init(x: 0.77, y: 0.65)
        ),
        .init(
            regionID: .northernPass,
            normalizedPolygonPoints: [
                .init(x: 0.18, y: 0.78), .init(x: 0.97, y: 0.78), .init(x: 0.97, y: 1.00),
                .init(x: 0.13, y: 1.00)
            ],
            accessibilityAnchor: .init(x: 0.59, y: 0.90),
            selectionAnchor: .init(x: 0.59, y: 0.90),
            labelAnchor: .init(x: 0.56, y: 0.82)
        )
    ]

    public static let greatTreeDenMapAnchor = NormalizedMapPoint(x: 0.47, y: 0.60)

    public static let regionConnections: [RegionConnectionDefinition] = [
        .init(id: "hearthwood-winterwilds", fromRegionID: .hearthwood, toRegionID: .winterwilds, visualPathStyle: .forestRoad, lockedAppearance: .unlitSignpost, connectionType: .road, bidirectional: true, unlockRequirement: .always),
        .init(id: "hearthwood-greenway", fromRegionID: .hearthwood, toRegionID: .greenwayCrossing, visualPathStyle: .meadowRoad, lockedAppearance: .lockedGate, connectionType: .road, bidirectional: true, unlockRequirement: .futureRelease),
        .init(id: "hearthwood-ambercoast", fromRegionID: .hearthwood, toRegionID: .ambercoast, visualPathStyle: .coastalTrail, lockedAppearance: .broken, connectionType: .trail, bidirectional: true, unlockRequirement: .futureRelease),
        .init(id: "greenway-ambercoast", fromRegionID: .greenwayCrossing, toRegionID: .ambercoast, visualPathStyle: .coastalTrail, lockedAppearance: .faded, connectionType: .trail, bidirectional: true, unlockRequirement: .completeRegion(.greenwayCrossing)),
        .init(id: "greenway-riverlands", fromRegionID: .greenwayCrossing, toRegionID: .riverlands, visualPathStyle: .brokenRoad, lockedAppearance: .cloudCover, connectionType: .bridge, bidirectional: true, unlockRequirement: .completeRegion(.greenwayCrossing)),
        .init(id: "greenway-sunward", fromRegionID: .greenwayCrossing, toRegionID: .sunwardGrove, visualPathStyle: .brokenRoad, lockedAppearance: .fog, connectionType: .trail, bidirectional: true, unlockRequirement: .completeRegion(.greenwayCrossing)),
        .init(id: "winterwilds-northern-pass", fromRegionID: .winterwilds, toRegionID: .northernPass, visualPathStyle: .mountainPass, lockedAppearance: .lockedGate, connectionType: .mountainPass, bidirectional: true, unlockRequirement: .completeRegion(.winterwilds)),
        .init(id: "hearthwood-harbor", fromRegionID: .hearthwood, toRegionID: .westernHarbor, visualPathStyle: .coastalTrail, lockedAppearance: .broken, connectionType: .trail, bidirectional: true, unlockRequirement: .futureRelease),
        .init(id: "harbor-mistbound-sea", fromRegionID: .westernHarbor, toRegionID: .mistboundIsles, visualPathStyle: .foggySeaRoute, lockedAppearance: .fog, connectionType: .seaRoute, bidirectional: true, unlockRequirement: .futureRelease)
    ]

    public static let winterwildsRouteNodes: [RouteNodeDefinition] = [
        .init(id: .hearthwoodRoad, name: "Hearthwood Road", normalizedMapPosition: .init(x: 0.12, y: 0.13), adventureID: nil, placeholderAppearance: "forest road entrance"),
        .init(id: .snowlinePath, name: "Snowline Path", normalizedMapPosition: .init(x: 0.40, y: 0.24), adventureID: .snowlinePath, placeholderAppearance: "first snow signpost and bridge"),
        .init(id: .frozenPines, name: "The Frozen Pines", normalizedMapPosition: .init(x: 0.68, y: 0.51), adventureID: .frozenPines, placeholderAppearance: "dense silver pine camp"),
        .init(id: .frostpeakAscent, name: "Frostpeak Summit", normalizedMapPosition: .init(x: 0.57, y: 0.88), adventureID: .frostpeakAscent, placeholderAppearance: "summit gate and blue-fire overlook")
    ]

    public static let winterwildsRoute = RouteMapDefinition(
        id: .winterwilds,
        regionID: .winterwilds,
        routeNodeIDs: winterwildsRouteNodes.map(\.id),
        entryNodeID: .hearthwoodRoad,
        completionLandmarkID: .frostpeakAscent,
        segments: [
            .init(id: "snowline-segment", fromNodeID: .hearthwoodRoad, toNodeID: .snowlinePath, adventureID: .snowlinePath),
            .init(id: "frozen-pines-segment", fromNodeID: .snowlinePath, toNodeID: .frozenPines, adventureID: .frozenPines),
            .init(id: "frostpeak-segment", fromNodeID: .frozenPines, toNodeID: .frostpeakAscent, adventureID: .frostpeakAscent)
        ],
        contentBounds: .init(width: 760, height: 1_100)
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

    public static func region(_ id: RegionID) -> RegionDefinition {
        regions.first(where: { $0.id == id }) ?? hearthwood
    }

    public static func routeMap(_ id: RouteMapID) -> RouteMapDefinition {
        switch id {
        case .winterwilds: winterwildsRoute
        }
    }

    public static func routeNode(_ id: RouteNodeID) -> RouteNodeDefinition {
        winterwildsRouteNodes.first(where: { $0.id == id }) ?? winterwildsRouteNodes[0]
    }

    public static func item(_ id: ItemID) -> ItemDefinition {
        items.first(where: { $0.id == id }) ?? items[0]
    }

    public static func denObject(_ id: DenObjectID) -> DenObjectDefinition {
        denObjects.first(where: { $0.id == id }) ?? denObjects[0]
    }
}
