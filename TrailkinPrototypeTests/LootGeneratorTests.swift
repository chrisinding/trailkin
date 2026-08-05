import XCTest
#if SWIFT_PACKAGE
@testable import TrailkinCore
#else
@testable import TrailkinPrototype
#endif

final class LootGeneratorTests: XCTestCase {
    func testOneRollPerCompleteFiveHundredMetersAndPartialCarries() {
        var random = SeededRandomGenerator(seed: 42)
        let first = LootGenerator.roll(addedDistanceMeters: 1_249, carryMeters: 0, table: GameContent.lootTables[.snowlinePath] ?? [], random: &random)
        XCTAssertEqual(first.itemIDs.count, 2)
        XCTAssertEqual(first.carryMeters, 249)
        let second = LootGenerator.roll(addedDistanceMeters: 251, carryMeters: first.carryMeters, table: GameContent.lootTables[.snowlinePath] ?? [], random: &random)
        XCTAssertEqual(second.itemIDs.count, 1)
        XCTAssertEqual(second.carryMeters, 0)
    }

    func testSeededRandomnessIsDeterministic() {
        var one = SeededRandomGenerator(seed: 8_675_309)
        var two = SeededRandomGenerator(seed: 8_675_309)
        let a = LootGenerator.roll(addedDistanceMeters: 25_000, carryMeters: 0, table: GameContent.lootTables[.frozenPines] ?? [], random: &one)
        let b = LootGenerator.roll(addedDistanceMeters: 25_000, carryMeters: 0, table: GameContent.lootTables[.frozenPines] ?? [], random: &two)
        XCTAssertEqual(a, b)
        XCTAssertEqual(one.state, two.state)
    }

    func testTablesAreAdventureSpecific() {
        let snowline = Set((GameContent.lootTables[.snowlinePath] ?? []).map(\.itemID))
        let frostpeak = Set((GameContent.lootTables[.frostpeakAscent] ?? []).map(\.itemID))
        XCTAssertTrue(snowline.contains(.stick))
        XCTAssertFalse(frostpeak.contains(.stick))
        XCTAssertFalse(snowline.contains(.frostCrystal))
        XCTAssertTrue(frostpeak.contains(.frostCrystal))
    }

    func testCollectedAndSkippedLootUpdatesInventoryExactlyOnce() {
        var save = GameSaveSnapshot.fresh()
        save.pendingLoot = [
            PendingLoot(id: 1, itemID: .stick, sourceAdventureID: .snowlinePath),
            PendingLoot(id: 2, itemID: .stick, sourceAdventureID: .snowlinePath),
            PendingLoot(id: 3, itemID: .smoothStone, sourceAdventureID: .snowlinePath)
        ]
        XCTAssertNotNil(LootCollectionService.collectNext(in: &save))
        XCTAssertEqual(save.inventoryQuantity(.stick), 1)
        XCTAssertEqual(LootCollectionService.collectAll(in: &save), 2)
        XCTAssertEqual(save.inventoryQuantity(.stick), 2)
        XCTAssertEqual(save.inventoryQuantity(.smoothStone), 1)
        XCTAssertEqual(LootCollectionService.collectAll(in: &save), 0)
        XCTAssertEqual(save.inventoryQuantity(.stick), 2)
    }
}

