import XCTest
@testable import AMSTracking

/// 2.7: the No complaining habit ticks the free days Stop Complaining counted (invented values only).
final class ComplaintsLinkTests: XCTestCase {
    func testFreeDaysBeforeTheWrittenDayAreTicked() {
        var h = ComplaintsLink.newHabit()
        h.createdAt = "2026-12-10"
        h.done["2026-12-15"] = .all          // already ticked: left alone
        h.skip.insert("2026-12-14")          // a skip mark: left alone
        let g = ComplaintsLink.Glance(figure: "7 of 21", updated: "2026-12-16T12:00:00.000Z")
        // 7 free days up to yesterday of 16 Dec = 9…15 Dec, also before the habit was made (it joins mid-run).
        XCTAssertEqual(ComplaintsLink.daysToTick(g, habit: h, today: "2026-12-16"),
                       ["2026-12-09", "2026-12-10", "2026-12-11", "2026-12-12", "2026-12-13"])
        XCTAssertEqual(ComplaintsLink.daysToTick(.init(figure: "Not started", updated: g.updated), habit: h, today: "2026-12-16"), [])
        XCTAssertEqual(ComplaintsLink.daysToTick(.init(figure: "0 of 21", updated: g.updated), habit: h, today: "2026-12-16"), [])
        XCTAssertNil(ComplaintsLink.daysToTick(.init(figure: "lots", updated: g.updated), habit: h, today: "2026-12-16"))
        XCTAssertTrue(ComplaintsLink.isLinked(h))
        // 2.7.1: a local "day" wins over the moment (late-night save in another time zone).
        var late = g; late.day = "2026-12-15"
        XCTAssertEqual(ComplaintsLink.daysToTick(late, habit: h, today: "2026-12-16")?.last, "2026-12-13")   // 14 Dec is a skip day
        late.day = "2026-2-30"; XCTAssertEqual(late.countDay, "2026-12-16")   // not a real day: the moment decides
        late.day = "2026-12-01"; XCTAssertEqual(late.countDay, "2026-12-16")  // too far from the moment
        XCTAssertNil(ComplaintsLink.Status.old(figure: "7 of 21", updated: Date()).run)
        XCTAssertEqual(ComplaintsLink.Status.ok(figure: "7 of 21", updated: Date()).run, "7 of 21")
        h.extra[ComplaintsLink.doneUpToKey] = .string("2026-12-12")   // handled before: 10–12 Dec unticked by hand stay so
        XCTAssertEqual(ComplaintsLink.daysToTick(g, habit: h, today: "2026-12-16"), ["2026-12-13"])
    }
}
