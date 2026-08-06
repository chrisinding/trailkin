import Foundation

public struct SeededRandomGenerator: RandomNumberGenerator, Sendable {
    public private(set) var state: UInt64

    public init(seed: UInt64) { state = seed == 0 ? 0x9E3779B97F4A7C15 : seed }

    public mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}

public struct LootRollResult: Equatable, Sendable {
    public let itemIDs: [ItemID]
    public let carryMeters: Double
}

public enum LootGenerator {
    public static let metersPerRoll = 500.0

    public static func roll(
        addedDistanceMeters: Double,
        carryMeters: Double,
        table: [LootEntry],
        random: inout SeededRandomGenerator
    ) -> LootRollResult {
        let total = max(0, addedDistanceMeters) + max(0, carryMeters)
        let rollCount = Int(total / metersPerRoll)
        let carry = total.truncatingRemainder(dividingBy: metersPerRoll)
        guard rollCount > 0, !table.isEmpty else { return LootRollResult(itemIDs: [], carryMeters: carry) }
        let totalWeight = max(1, table.reduce(0) { $0 + max(0, $1.weight) })
        var discoveries: [ItemID] = []
        discoveries.reserveCapacity(rollCount)
        for _ in 0..<rollCount {
            var value = Int(random.next() % UInt64(totalWeight))
            for entry in table {
                value -= max(0, entry.weight)
                if value < 0 {
                    discoveries.append(entry.itemID)
                    break
                }
            }
        }
        return LootRollResult(itemIDs: discoveries, carryMeters: carry)
    }
}

public enum BondProgressionService {
    public static let pointsPerLevel = 500
    public static let completionBonus = 250

    public static func visibleLevel(for points: Int, cap: Int = 20) -> Int {
        min(max(1, points / pointsPerLevel + 1), max(1, cap))
    }

    public static func title(for level: Int) -> String {
        switch level {
        case 1...4: "New Friend"
        case 5...9: "Walking Buddy"
        case 10...14: "Trusted Trailmate"
        case 15...19: "Best Friend"
        default: "Kindred Spirit"
        }
    }

    public static func pointsEarned(fromNewDistance distance: Double, previousLifetimeDistance: Double) -> Int {
        let before = Int(max(0, previousLifetimeDistance) / 100)
        let after = Int(max(0, previousLifetimeDistance + max(0, distance)) / 100)
        return max(0, after - before)
    }

    public static func add(points: Int, to companion: inout PlayerCompanion, cap: Int = 20) {
        companion.totalBondPoints = max(companion.totalBondPoints, companion.totalBondPoints + max(0, points))
        companion.visibleBondLevel = visibleLevel(for: companion.totalBondPoints, cap: cap)
        companion.currentBondTitle = title(for: companion.visibleBondLevel)
    }
}

public enum WorldMapValidationIssue: Equatable, Sendable {
    case duplicateRegionID(RegionID)
    case missingStartingRegion(RegionID)
    case duplicateConnectionID(String)
    case invalidConnectionEndpoint(String)
    case selfConnection(String)
    case invalidRouteReference(RegionID)
}

public enum WorldMapValidator {
    public static func issues(
        world: WorldMapDefinition,
        regions: [RegionDefinition],
        connections: [RegionConnectionDefinition],
        routes: [RouteMapDefinition]
    ) -> [WorldMapValidationIssue] {
        var result: [WorldMapValidationIssue] = []
        var seenRegions = Set<RegionID>()
        for region in regions where !seenRegions.insert(region.id).inserted {
            result.append(.duplicateRegionID(region.id))
        }
        let regionIDs = Set(regions.map(\.id))
        if !regionIDs.contains(world.startingRegionID) {
            result.append(.missingStartingRegion(world.startingRegionID))
        }

        var seenConnections = Set<String>()
        for connection in connections {
            if !seenConnections.insert(connection.id).inserted {
                result.append(.duplicateConnectionID(connection.id))
            }
            if !regionIDs.contains(connection.fromRegionID) || !regionIDs.contains(connection.toRegionID) {
                result.append(.invalidConnectionEndpoint(connection.id))
            }
            if !connection.isValid {
                result.append(.selfConnection(connection.id))
            }
        }

        let routeIDs = Set(routes.map(\.id))
        for region in regions {
            if let routeID = region.routeDefinitionID, !routeIDs.contains(routeID) {
                result.append(.invalidRouteReference(region.id))
            }
        }
        return result
    }

    public static func validConnections(_ connections: [RegionConnectionDefinition]) -> [RegionConnectionDefinition] {
        connections.filter(\.isValid)
    }
}

public enum WorldMapGraph {
    public static func neighbors(
        of regionID: RegionID,
        connections: [RegionConnectionDefinition] = GameContent.regionConnections
    ) -> Set<RegionID> {
        Set(connections.compactMap { connection in
            if connection.fromRegionID == regionID { return connection.toRegionID }
            if connection.bidirectional, connection.toRegionID == regionID { return connection.fromRegionID }
            return nil
        })
    }
}

public enum RegionProgressionService {
    public static func isComplete(_ regionID: RegionID, in save: GameSaveSnapshot) -> Bool {
        let adventureIDs = GameContent.region(regionID).adventureIDs
        guard !adventureIDs.isEmpty else { return false }
        return adventureIDs.allSatisfy { adventureID in
            save.adventureProgress.first(where: { $0.adventureID == adventureID })?.completionCount ?? 0 > 0
        }
    }

    public static func requirementIsMet(_ requirement: RegionUnlockRequirement, in save: GameSaveSnapshot) -> Bool {
        switch requirement {
        case .always:
            true
        case let .completeRegion(regionID):
            isComplete(regionID, in: save)
        case let .completeAnyRegion(regionIDs):
            regionIDs.contains(where: { isComplete($0, in: save) })
        case let .completeAdventure(adventureID):
            (save.adventureProgress.first(where: { $0.adventureID == adventureID })?.completionCount ?? 0) > 0
        case .futureRelease:
            false
        }
    }

    public static func state(for regionID: RegionID, in save: GameSaveSnapshot) -> RegionMapState {
        let definition = GameContent.region(regionID)
        if isComplete(regionID, in: save) { return .completed }
        if definition.adventureIDs.contains(where: { adventureID in
            save.adventureProgress.first(where: { $0.adventureID == adventureID })?.active == true
        }) {
            return .active
        }
        switch definition.futureContentState {
        case .available:
            return requirementIsMet(definition.unlockRequirement, in: save) ? .unlocked : .locked
        case .locked:
            return .locked
        case .hinted:
            return .future
        case .futureRelease:
            if regionID == .northernPass, !isComplete(.winterwilds, in: save) { return .inaccessible }
            return .future
        }
    }

    public static func connectionState(
        for connection: RegionConnectionDefinition,
        in save: GameSaveSnapshot
    ) -> RegionConnectionState {
        if case .always = connection.unlockRequirement { return .available }
        if requirementIsMet(connection.unlockRequirement, in: save) { return .revealedFuture }
        if connection.unlockRequirement == .futureRelease { return .future }
        return .locked
    }
}

public enum RouteProgressService {
    public static func progressFraction(for progress: AdventureProgress, definition: AdventureDefinition) -> Double {
        guard definition.requiredDistanceMeters > 0 else { return 1 }
        return min(1, max(0, progress.accumulatedDistanceMeters / definition.requiredDistanceMeters))
    }

    public static func nodeState(for adventureID: AdventureID, in save: GameSaveSnapshot) -> RouteNodeState {
        guard let progress = save.adventureProgress.first(where: { $0.adventureID == adventureID }) else { return .locked }
        if progress.active { return .active }
        if progress.completionCount > 0 { return .replayable }
        if progress.unlocked { return .available }
        return .locked
    }

    public static func interpolate(
        from start: NormalizedMapPoint,
        to end: NormalizedMapPoint,
        progress: Double
    ) -> NormalizedMapPoint {
        let fraction = min(1, max(0, progress))
        if fraction == 0 { return start }
        if fraction == 1 { return end }
        return NormalizedMapPoint(
            x: start.x + (end.x - start.x) * fraction,
            y: start.y + (end.y - start.y) * fraction
        )
    }

    public static func markerPosition(
        for adventureID: AdventureID,
        progress: Double,
        route: RouteMapDefinition = GameContent.winterwildsRoute
    ) -> NormalizedMapPoint? {
        guard let segment = route.segments.first(where: { $0.adventureID == adventureID }) else { return nil }
        let start = GameContent.routeNode(segment.fromNodeID).normalizedMapPosition
        let end = GameContent.routeNode(segment.toNodeID).normalizedMapPosition
        return interpolate(from: start, to: end, progress: progress)
    }

    public static func expeditionMarkerPosition(
        in save: GameSaveSnapshot,
        route: RouteMapDefinition = GameContent.winterwildsRoute
    ) -> NormalizedMapPoint {
        if let activeID = save.activeAdventureID,
           let progress = save.adventureProgress.first(where: { $0.adventureID == activeID }),
           let position = markerPosition(
               for: activeID,
               progress: progressFraction(for: progress, definition: GameContent.adventure(activeID)),
               route: route
           ) {
            return position
        }
        if RegionProgressionService.isComplete(route.regionID, in: save) {
            return GameContent.routeNode(route.completionLandmarkID).normalizedMapPosition
        }
        return GameContent.routeNode(route.entryNodeID).normalizedMapPosition
    }
}

public enum GameSaveMigration {
    public static func reconciled(_ snapshot: GameSaveSnapshot) -> GameSaveSnapshot {
        var migrated = snapshot
        migrated.unlockedRegions.formUnion([.hearthwood, .winterwilds])
        if RegionProgressionService.isComplete(.winterwilds, in: migrated) {
            migrated.unlockedHomeAreas.insert(.winterHaven)
        }
        return migrated
    }
}

public struct AdventureAdvanceResult: Equatable, Sendable {
    public var completedAdventureIDs: [AdventureID] = []
    public var newlyUnlockedAdventureIDs: [AdventureID] = []
    public var grantedBlueprintIDs: [ItemID] = []
    public var generatedLootCount = 0
    public var unlockedWinterHaven = false
}

public enum AdventureProgressEngine {
    public static func setActive(_ id: AdventureID, in save: inout GameSaveSnapshot) -> Bool {
        guard let selected = save.adventureProgress.first(where: { $0.adventureID == id }), selected.unlocked else { return false }
        for index in save.adventureProgress.indices { save.adventureProgress[index].active = save.adventureProgress[index].adventureID == id }
        if let index = save.adventureProgress.firstIndex(where: { $0.adventureID == id }), save.adventureProgress[index].completionCount > 0 {
            save.adventureProgress[index].accumulatedDistanceMeters = 0
        }
        return true
    }

    public static func advance(distanceMeters: Double, save: inout GameSaveSnapshot, now: Date = Date()) -> AdventureAdvanceResult {
        var result = AdventureAdvanceResult()
        var remaining = max(0, distanceMeters)
        guard remaining > 0 else { return result }

        let previousLifetime = save.lifetimeWalkingDistanceMeters
        save.lifetimeWalkingDistanceMeters += remaining
        BondProgressionService.add(
            points: BondProgressionService.pointsEarned(fromNewDistance: remaining, previousLifetimeDistance: previousLifetime),
            to: &save.playerCompanion
        )

        var random = SeededRandomGenerator(seed: save.deterministicRandomSeed)
        var safetyCount = 0
        while remaining > 0, safetyCount < 16 {
            safetyCount += 1
            guard let activeIndex = save.adventureProgress.firstIndex(where: { $0.active && $0.unlocked }) else {
                save.unallocatedDistanceMeters += remaining
                remaining = 0
                break
            }
            let id = save.adventureProgress[activeIndex].adventureID
            let definition = GameContent.adventure(id)
            let needed = max(0, definition.requiredDistanceMeters - save.adventureProgress[activeIndex].accumulatedDistanceMeters)
            let applied = min(remaining, needed)
            save.adventureProgress[activeIndex].accumulatedDistanceMeters += applied
            remaining -= applied

            let loot = LootGenerator.roll(
                addedDistanceMeters: applied,
                carryMeters: save.partialDistanceTowardLootRoll,
                table: GameContent.lootTables[id] ?? [],
                random: &random
            )
            save.partialDistanceTowardLootRoll = loot.carryMeters
            for itemID in loot.itemIDs {
                save.pendingLootSequence += 1
                save.pendingLoot.append(PendingLoot(id: save.pendingLootSequence, itemID: itemID, sourceAdventureID: id))
            }
            result.generatedLootCount += loot.itemIDs.count

            guard save.adventureProgress[activeIndex].accumulatedDistanceMeters >= definition.requiredDistanceMeters else { break }
            let firstCompletion = save.adventureProgress[activeIndex].completionCount == 0
            save.adventureProgress[activeIndex].completionState = .complete
            save.adventureProgress[activeIndex].completionCount += 1
            result.completedAdventureIDs.append(id)
            BondProgressionService.add(points: BondProgressionService.completionBonus, to: &save.playerCompanion)

            if firstCompletion {
                save.adventureProgress[activeIndex].firstCompletionDate = now
                if !save.adventureProgress[activeIndex].firstCompletionRewardClaimed {
                    save.adventureProgress[activeIndex].firstCompletionRewardClaimed = true
                    save.blueprintUnlocks.insert(definition.completionReward)
                    result.grantedBlueprintIDs.append(definition.completionReward)
                }
            }

            save.adventureProgress[activeIndex].active = false
            let sequence = GameContent.winterwilds.adventureIDs
            if let position = sequence.firstIndex(of: id), position + 1 < sequence.count {
                let nextID = sequence[position + 1]
                if let nextIndex = save.adventureProgress.firstIndex(where: { $0.adventureID == nextID }), save.adventureProgress[nextIndex].completionCount == 0 {
                    if !save.adventureProgress[nextIndex].unlocked {
                        save.adventureProgress[nextIndex].unlocked = true
                        result.newlyUnlockedAdventureIDs.append(nextID)
                    }
                    save.adventureProgress[nextIndex].active = true
                    continue
                }
            }

            if RegionProgressionService.isComplete(.winterwilds, in: save) {
                save.unlockedRegions.insert(.winterwilds)
                let wasNew = save.unlockedHomeAreas.insert(.winterHaven).inserted
                result.unlockedWinterHaven = wasNew
            }
            if let nextIndex = save.adventureProgress.firstIndex(where: { $0.unlocked && $0.completionCount == 0 }) {
                save.adventureProgress[nextIndex].active = true
                continue
            }
            save.unallocatedDistanceMeters += remaining
            remaining = 0
        }
        save.deterministicRandomSeed = random.state
        return result
    }
}

public enum LootCollectionService {
    @discardableResult
    public static func collectNext(in save: inout GameSaveSnapshot) -> PendingLoot? {
        guard !save.pendingLoot.isEmpty else { return nil }
        let loot = save.pendingLoot.removeFirst()
        save.addInventory(loot.itemID)
        return loot
    }

    @discardableResult
    public static func collectAll(in save: inout GameSaveSnapshot) -> Int {
        var count = 0
        while collectNext(in: &save) != nil { count += 1 }
        return count
    }
}

public enum DenConstructionError: Error, Equatable, LocalizedError {
    case alreadyBuilt, missingBlueprint(ItemID), insufficientMaterial(ItemID, missing: Int), unknownObject

    public var errorDescription: String? {
        switch self {
        case .alreadyBuilt: "This object is already built."
        case .missingBlueprint: "A required blueprint has not been discovered yet."
        case let .insufficientMaterial(_, missing): "More materials are needed (missing \(missing))."
        case .unknownObject: "This den object is unavailable."
        }
    }
}

public enum DenConstructionService {
    public static func missingMaterials(for definition: DenObjectDefinition, in save: GameSaveSnapshot) -> [MaterialCost] {
        definition.constructionCost.compactMap { cost in
            let missing = max(0, cost.quantity - save.inventoryQuantity(cost.itemID))
            return missing > 0 ? MaterialCost(cost.itemID, missing) : nil
        }
    }

    public static func construct(_ objectID: DenObjectID, in save: inout GameSaveSnapshot) throws {
        guard let definition = GameContent.denObjects.first(where: { $0.id == objectID }),
              let stateIndex = save.denObjects.firstIndex(where: { $0.objectID == objectID }) else {
            throw DenConstructionError.unknownObject
        }
        guard !save.denObjects[stateIndex].built else { throw DenConstructionError.alreadyBuilt }
        if let blueprint = definition.requiredBlueprintID, !save.blueprintUnlocks.contains(blueprint) {
            throw DenConstructionError.missingBlueprint(blueprint)
        }
        if let firstMissing = missingMaterials(for: definition, in: save).first {
            throw DenConstructionError.insufficientMaterial(firstMissing.itemID, missing: firstMissing.quantity)
        }
        for cost in definition.constructionCost {
            save.setInventory(cost.itemID, quantity: save.inventoryQuantity(cost.itemID) - cost.quantity)
        }
        save.denObjects[stateIndex].built = true
        save.denObjects[stateIndex].level = max(1, definition.level)
    }
}

public enum DayPhaseCalculator {
    public static func phase(for date: Date, calendar: Calendar = .current) -> DayPhase {
        let hour = calendar.component(.hour, from: date)
        return switch hour {
        case 5..<8: .dawn
        case 8..<18: .day
        case 18..<21: .dusk
        default: .night
        }
    }
}
