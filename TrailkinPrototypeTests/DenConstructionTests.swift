import XCTest
#if SWIFT_PACKAGE
@testable import TrailkinCore
#else
@testable import TrailkinPrototype
#endif

final class DenConstructionTests: XCTestCase {
    func testConstructionSucceedsAndDeductsMaterials() throws {
        var save = suppliedSave()
        try DenConstructionService.construct(.mossyWaterHole, in: &save)
        XCTAssertTrue(state(.mossyWaterHole, in: save).built)
        XCTAssertEqual(save.inventoryQuantity(.smoothStone), 22)
        XCTAssertEqual(save.inventoryQuantity(.stick), 5)
        XCTAssertEqual(save.inventoryQuantity(.wildflower), 3)
    }

    func testInsufficientMaterialsFailWithoutPartialDeduction() {
        var save = suppliedSave()
        save.setInventory(.wildflower, quantity: 0)
        let before = save.inventory
        XCTAssertThrowsError(try DenConstructionService.construct(.mossyWaterHole, in: &save))
        XCTAssertEqual(save.inventory, before)
        XCTAssertFalse(state(.mossyWaterHole, in: save).built)
    }

    func testBlueprintRequirementAndDuplicateConstructionAreEnforced() throws {
        var save = suppliedSave()
        save.addInventory(.frostCrystal, quantity: 3)
        XCTAssertThrowsError(try DenConstructionService.construct(.frostfireHearth, in: &save)) { error in
            XCTAssertEqual(error as? DenConstructionError, .missingBlueprint(.frostfireHearthBlueprint))
        }
        save.blueprintUnlocks.insert(.frostfireHearthBlueprint)
        try DenConstructionService.construct(.frostfireHearth, in: &save)
        let remainingStones = save.inventoryQuantity(.smoothStone)
        XCTAssertThrowsError(try DenConstructionService.construct(.frostfireHearth, in: &save))
        XCTAssertEqual(save.inventoryQuantity(.smoothStone), remainingStones)
    }

    private func suppliedSave() -> GameSaveSnapshot {
        var save = GameSaveSnapshot.fresh()
        save.addInventory(.smoothStone, quantity: 30)
        save.addInventory(.stick, quantity: 10)
        save.addInventory(.wildflower, quantity: 5)
        return save
    }

    private func state(_ id: DenObjectID, in save: GameSaveSnapshot) -> DenObjectState {
        save.denObjects.first(where: { $0.objectID == id }) ?? DenObjectState(objectID: id, built: false, level: 0)
    }
}
