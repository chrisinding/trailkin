import Foundation
import Testing
@testable import TrailkinCore

@Test("Adventure progression, sequential unlocks, overflow, and one-time rewards")
func adventureProgression() {
    var save = GameSaveSnapshot.fresh()
    let result = AdventureProgressEngine.advance(distanceMeters: 15_000, save: &save)
    #expect(result.completedAdventureIDs == [.snowlinePath])
    #expect(result.grantedBlueprintIDs == [.winterBedBlueprint])
    #expect(save.activeAdventureID == .frozenPines)
    #expect(save.adventureProgress.first(where: { $0.adventureID == .frozenPines })?.accumulatedDistanceMeters == 5_000)
    #expect(save.blueprintUnlocks.contains(.winterBedBlueprint))

    #expect(AdventureProgressEngine.setActive(.snowlinePath, in: &save))
    let replay = AdventureProgressEngine.advance(distanceMeters: 10_000, save: &save)
    #expect(replay.grantedBlueprintIDs.isEmpty)
    #expect(save.adventureProgress.first(where: { $0.adventureID == .snowlinePath })?.completionCount == 2)
}

@Test("Full regional chain unlocks its home area and banks end overflow")
func fullChain() {
    var save = GameSaveSnapshot.fresh()
    _ = AdventureProgressEngine.advance(distanceMeters: 102_500, save: &save)
    #expect(save.unlockedHomeAreas.contains(.winterHaven))
    #expect(save.unallocatedDistanceMeters == 2_500)
}

@Test("Seeded loot is deterministic and partial distance carries")
func deterministicLoot() {
    var one = SeededRandomGenerator(seed: 42)
    var two = SeededRandomGenerator(seed: 42)
    let a = LootGenerator.roll(addedDistanceMeters: 1_249, carryMeters: 0, table: GameContent.lootTables[.snowlinePath] ?? [], random: &one)
    let b = LootGenerator.roll(addedDistanceMeters: 1_249, carryMeters: 0, table: GameContent.lootTables[.snowlinePath] ?? [], random: &two)
    #expect(a == b)
    #expect(a.itemIDs.count == 2)
    #expect(a.carryMeters == 249)
    let c = LootGenerator.roll(addedDistanceMeters: 251, carryMeters: a.carryMeters, table: GameContent.lootTables[.snowlinePath] ?? [], random: &one)
    #expect(c.itemIDs.count == 1)
    #expect(c.carryMeters == 0)
}

@Test("Pending discoveries collect exactly once")
func lootCollection() {
    var save = GameSaveSnapshot.fresh()
    save.pendingLoot = [
        PendingLoot(id: 1, itemID: .stick, sourceAdventureID: .snowlinePath),
        PendingLoot(id: 2, itemID: .stick, sourceAdventureID: .snowlinePath)
    ]
    #expect(LootCollectionService.collectAll(in: &save) == 2)
    #expect(save.inventoryQuantity(.stick) == 2)
    #expect(LootCollectionService.collectAll(in: &save) == 0)
    #expect(save.inventoryQuantity(.stick) == 2)
}

@Test("Den construction is atomic and enforces costs")
func denConstruction() throws {
    var save = GameSaveSnapshot.fresh()
    save.addInventory(.smoothStone, quantity: 10)
    save.addInventory(.stick, quantity: 10)
    save.addInventory(.wildflower, quantity: 5)
    try DenConstructionService.construct(.mossyWaterHole, in: &save)
    #expect(save.denObjects.first(where: { $0.objectID == .mossyWaterHole })?.built == true)
    #expect(save.inventoryQuantity(.smoothStone) == 2)
    #expect(save.inventoryQuantity(.stick) == 5)
    #expect(save.inventoryQuantity(.wildflower) == 3)
    #expect(throws: DenConstructionError.self) { try DenConstructionService.construct(.mossyWaterHole, in: &save) }
}

@Test("Failed construction never partially deducts")
func failedConstructionIsAtomic() {
    var save = GameSaveSnapshot.fresh()
    save.addInventory(.smoothStone, quantity: 8)
    save.addInventory(.stick, quantity: 5)
    let before = save.inventory
    #expect(throws: DenConstructionError.self) { try DenConstructionService.construct(.mossyWaterHole, in: &save) }
    #expect(save.inventory == before)
}

@Test("The default debug seed makes the first 25 km sufficient for the water-hole vertical slice")
func firstPlayableConstructionLoop() throws {
    var save = GameSaveSnapshot.fresh()
    _ = AdventureProgressEngine.advance(distanceMeters: 25_000, save: &save)
    _ = LootCollectionService.collectAll(in: &save)
    try DenConstructionService.construct(.mossyWaterHole, in: &save)
    #expect(save.denObjects.first(where: { $0.objectID == .mossyWaterHole })?.built == true)
}

@Test("Bond caps visibly, retains post-cap points, and can use a future cap")
func bondProgression() {
    var companion = PlayerCompanion()
    BondProgressionService.add(points: 40_000, to: &companion)
    #expect(companion.visibleBondLevel == 20)
    #expect(companion.currentBondTitle == "Kindred Spirit")
    #expect(companion.totalBondPoints == 40_000)
    #expect(BondProgressionService.visibleLevel(for: companion.totalBondPoints, cap: 100) == 81)
    BondProgressionService.add(points: -1_000, to: &companion)
    #expect(companion.totalBondPoints == 40_000)
}

@Test("Day phases cover dawn, day, dusk, and night")
func dayPhases() {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .gmt
    func date(_ hour: Int) -> Date { calendar.date(from: DateComponents(year: 2026, month: 1, day: 2, hour: hour)) ?? Date(timeIntervalSince1970: 0) }
    #expect(DayPhaseCalculator.phase(for: date(6), calendar: calendar) == .dawn)
    #expect(DayPhaseCalculator.phase(for: date(12), calendar: calendar) == .day)
    #expect(DayPhaseCalculator.phase(for: date(19), calendar: calendar) == .dusk)
    #expect(DayPhaseCalculator.phase(for: date(23), calendar: calendar) == .night)
}
