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
}
