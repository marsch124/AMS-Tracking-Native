import XCTest

/// Screen test for Today, found by identifiers only.
final class TodayUITests: XCTestCase {
    func testTodayShowsTheCards() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-sample"]
        app.launch()
        XCTAssertTrue(app.descendants(matching: .any)["card-h_fast"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.descendants(matching: .any)["review-week"].exists)
    }

    /// 2.2: the Yesterday button turns Today into Yesterday mode; "Back to today" leaves it.
    func testYesterdayModeOpensAndCloses() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-sample"]
        app.launch()
        let any = app.descendants(matching: .any)
        XCTAssertTrue(any["btn-yesterday"].waitForExistence(timeout: 10))
        any["btn-yesterday"].firstMatch.tap()
        XCTAssertTrue(any["yesterday-band"].waitForExistence(timeout: 5))
        any["btn-back-to-today"].firstMatch.tap()
        XCTAssertTrue(any["btn-yesterday"].waitForExistence(timeout: 5))
    }
}
