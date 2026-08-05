import XCTest
import SwiftData
#if SWIFT_PACKAGE
@testable import TrailkinCore
#else
@testable import TrailkinPrototype
#endif

@MainActor
final class PersistenceTests: XCTestCase {
    func testDefaultSaveCreationAndReloadOfRequiredState() throws {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: GameSaveRecord.self, configurations: configuration)
        let repository = SwiftDataGameSaveRepository(context: ModelContext(container))

        var save = repository.loadOrCreate()
        XCTAssertFalse(save.onboardingCompleted)
        XCTAssertEqual(save.activeAdventureID, .snowlinePath)

        save.onboardingCompleted = true
        save.playerCompanion.customName = "Maple"
        save.playerCompanion.totalBondPoints = 12_345
        save.playerCompanion.visibleBondLevel = 20
        save.playerCompanion.currentBondTitle = "Kindred Spirit"
        save.adventureProgress[0].accumulatedDistanceMeters = 4_500
        save.addInventory(.stick, quantity: 7)
        save.blueprintUnlocks.insert(.winterBedBlueprint)
        if let index = save.denObjects.firstIndex(where: { $0.objectID == .mossyWaterHole }) {
            save.denObjects[index].built = true
            save.denObjects[index].level = 1
        }
        try repository.save(save)

        let reloaded = repository.loadOrCreate()
        XCTAssertTrue(reloaded.onboardingCompleted)
        XCTAssertEqual(reloaded.playerCompanion.customName, "Maple")
        XCTAssertEqual(reloaded.playerCompanion.totalBondPoints, 12_345)
        XCTAssertEqual(reloaded.adventureProgress[0].accumulatedDistanceMeters, 4_500)
        XCTAssertEqual(reloaded.inventoryQuantity(.stick), 7)
        XCTAssertTrue(reloaded.blueprintUnlocks.contains(.winterBedBlueprint))
        XCTAssertTrue(reloaded.denObjects.first(where: { $0.objectID == .mossyWaterHole })?.built == true)
    }

    func testCorruptPayloadRecoversToFreshSave() throws {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: GameSaveRecord.self, configurations: configuration)
        let context = ModelContext(container)
        context.insert(GameSaveRecord(saveVersion: 1, payload: Data("not-json".utf8)))
        try context.save()
        let repository = SwiftDataGameSaveRepository(context: context)
        let recovered = repository.loadOrCreate()
        XCTAssertEqual(recovered, GameSaveSnapshot.fresh())
    }
}
