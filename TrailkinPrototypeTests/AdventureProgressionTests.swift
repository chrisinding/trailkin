import XCTest
#if SWIFT_PACKAGE
@testable import TrailkinCore
#else
@testable import TrailkinPrototype
#endif

final class AdventureProgressionTests: XCTestCase {
    func testDistanceAdvancesAndCompletesAtThreshold() {
        var save = GameSaveSnapshot.fresh()
        let first = AdventureProgressEngine.advance(distanceMeters: 9_999, save: &save)
        XCTAssertTrue(first.completedAdventureIDs.isEmpty)
        XCTAssertEqual(progress(.snowlinePath, in: save).accumulatedDistanceMeters, 9_999)

        let second = AdventureProgressEngine.advance(distanceMeters: 1, save: &save)
        XCTAssertEqual(second.completedAdventureIDs, [.snowlinePath])
        XCTAssertEqual(progress(.snowlinePath, in: save).completionCount, 1)
        XCTAssertTrue(progress(.frozenPines, in: save).unlocked)
        XCTAssertEqual(save.activeAdventureID, .frozenPines)
    }

    func testFirstCompletionRewardGrantedExactlyOnceAndReplayStillWorks() {
        var save = GameSaveSnapshot.fresh()
        var result = AdventureProgressEngine.advance(distanceMeters: 10_000, save: &save)
        XCTAssertEqual(result.grantedBlueprintIDs, [.winterBedBlueprint])
        XCTAssertTrue(save.blueprintUnlocks.contains(.winterBedBlueprint))

        XCTAssertTrue(AdventureProgressEngine.setActive(.snowlinePath, in: &save))
        result = AdventureProgressEngine.advance(distanceMeters: 10_000, save: &save)
        XCTAssertTrue(result.grantedBlueprintIDs.isEmpty)
        XCTAssertEqual(progress(.snowlinePath, in: save).completionCount, 2)
        XCTAssertTrue(progress(.snowlinePath, in: save).firstCompletionRewardClaimed)
    }

    func testOverflowAppliesToNextUnfinishedAdventure() {
        var save = GameSaveSnapshot.fresh()
        _ = AdventureProgressEngine.advance(distanceMeters: 15_000, save: &save)
        XCTAssertEqual(progress(.snowlinePath, in: save).accumulatedDistanceMeters, 10_000)
        XCTAssertEqual(progress(.frozenPines, in: save).accumulatedDistanceMeters, 5_000)
        XCTAssertEqual(save.unallocatedDistanceMeters, 0)
    }

    func testFullChainUnlocksWinterHavenAndBanksEndOverflow() {
        var save = GameSaveSnapshot.fresh()
        let result = AdventureProgressEngine.advance(distanceMeters: 102_500, save: &save)
        XCTAssertEqual(result.completedAdventureIDs, [.snowlinePath, .frozenPines, .frostpeakAscent])
        XCTAssertTrue(save.unlockedHomeAreas.contains(.winterHaven))
        XCTAssertTrue(result.unlockedWinterHaven)
        XCTAssertEqual(save.unallocatedDistanceMeters, 2_500)
        XCTAssertNil(save.activeAdventureID)
    }

    private func progress(_ id: AdventureID, in save: GameSaveSnapshot) -> AdventureProgress {
        save.adventureProgress.first(where: { $0.adventureID == id }) ?? AdventureProgress(adventureID: id)
    }
}

