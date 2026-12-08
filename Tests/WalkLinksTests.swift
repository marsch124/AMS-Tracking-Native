import XCTest
@testable import AMSTracking

/// 2.4: the links AMS Walk Through opens, and how long "Back to Walk Through" shows.
final class WalkLinksTests: XCTestCase {
    func testLinksAndBackWindow() {
        XCTAssertEqual(WalkLinks.target(URL(string: "amstracking://today")!), QuickActions.todayItem)
        XCTAssertEqual(WalkLinks.target(URL(string: "amstracking://yesterday")!), QuickActions.yesterdayItem)
        XCTAssertEqual(WalkLinks.target(URL(string: "amstracking://")!), QuickActions.todayItem)
        XCTAssertNil(WalkLinks.target(URL(string: "amswalk://done")!))
        let t = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertFalse(WalkLinks.showsBack(openedAt: nil, now: t))
        XCTAssertTrue(WalkLinks.showsBack(openedAt: t.addingTimeInterval(-9 * 60), now: t))
        XCTAssertFalse(WalkLinks.showsBack(openedAt: t.addingTimeInterval(-10 * 60), now: t))
    }

    /// 2.5: the Habits figure for Walk Through ("1 of 2", which are open, doneToday).
    @MainActor func testHabitsGlance() {
        let day = "2026-11-26", d0 = DayKey.date(day)!
        var d = TrackingData()
        d.habits = [Habit(name: "Read", createdAt: "2026-11-01", done: [day: DayMark.all]),
                    Habit(name: "Stretch", createdAt: "2026-11-01", done: [:])]
        let f = WalkGlance.make(d, day: d0)!
        XCTAssertEqual(f.figure, "1 of 2"); XCTAssertEqual(f.line, "Open: Stretch")
        XCTAssertEqual(f.dots, [2, 1]); XCTAssertFalse(f.doneToday)
        d.habits[1].done[day] = DayMark.all
        XCTAssertTrue(WalkGlance.make(d, day: d0)!.doneToday)
        XCTAssertEqual(WalkGlance.make(d, day: d0)!.line, "All done today")
        XCTAssertNil(WalkGlance.make(TrackingData(), day: d0))
    }
}
