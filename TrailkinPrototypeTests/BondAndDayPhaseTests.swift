import XCTest
#if SWIFT_PACKAGE
@testable import TrailkinCore
#else
@testable import TrailkinPrototype
#endif

final class BondAndDayPhaseTests: XCTestCase {
    func testBondIncreasesNeverDecreasesAndDerivesMilestoneTitles() {
        var companion = PlayerCompanion()
        BondProgressionService.add(points: 2_000, to: &companion)
        XCTAssertEqual(companion.visibleBondLevel, 5)
        XCTAssertEqual(companion.currentBondTitle, "Walking Buddy")
        let points = companion.totalBondPoints
        BondProgressionService.add(points: -900, to: &companion)
        XCTAssertEqual(companion.totalBondPoints, points)
    }

    func testVisibleBondCapsButTotalPointsContinueAndFutureCapsWork() {
        var companion = PlayerCompanion()
        BondProgressionService.add(points: 40_000, to: &companion)
        XCTAssertEqual(companion.visibleBondLevel, 20)
        XCTAssertEqual(companion.currentBondTitle, "Kindred Spirit")
        XCTAssertEqual(companion.totalBondPoints, 40_000)
        XCTAssertEqual(BondProgressionService.visibleLevel(for: companion.totalBondPoints, cap: 100), 81)
        BondProgressionService.add(points: 1_000, to: &companion)
        XCTAssertEqual(companion.totalBondPoints, 41_000)
        XCTAssertEqual(companion.visibleBondLevel, 20)
    }

    func testWalkingAndCompletionBothGrantBond() {
        var save = GameSaveSnapshot.fresh()
        _ = AdventureProgressEngine.advance(distanceMeters: 10_000, save: &save)
        XCTAssertEqual(save.playerCompanion.totalBondPoints, 350)
    }

    func testRepresentativeDayPhases() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .gmt
        XCTAssertEqual(DayPhaseCalculator.phase(for: date(hour: 6, calendar: calendar), calendar: calendar), .dawn)
        XCTAssertEqual(DayPhaseCalculator.phase(for: date(hour: 12, calendar: calendar), calendar: calendar), .day)
        XCTAssertEqual(DayPhaseCalculator.phase(for: date(hour: 19, calendar: calendar), calendar: calendar), .dusk)
        XCTAssertEqual(DayPhaseCalculator.phase(for: date(hour: 23, calendar: calendar), calendar: calendar), .night)
    }

    private func date(hour: Int, calendar: Calendar) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 1, day: 2, hour: hour)) ?? Date(timeIntervalSince1970: 0)
    }
}

