import XCTest

/// Screen tests for How it works and What's new, found by identifiers only (iPhone: Settings opens from the floating bar).
final class DocsUITests: XCTestCase {
    private func launch() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-sample"]
        app.launch()
        return app
    }

    private func element(_ app: XCUIApplication, _ id: String) -> XCUIElement { app.descendants(matching: .any)[id] }

    func testGuideShowsSigns() {
        let app = launch()
        XCTAssertTrue(element(app, "settings").waitForExistence(timeout: 10))
        element(app, "settings").tap()
        let link = element(app, "btn-guide")
        XCTAssertTrue(link.waitForExistence(timeout: 5))
        link.tap()
        XCTAssertTrue(element(app, "screen-guide").waitForExistence(timeout: 5))
        XCTAssertTrue(element(app, "signs").exists)
    }

    /// 2.6: the picture guide — the first part is found by its identifier, its picture opens bigger, Done closes it.
    func testPictureGuideOpensBigger() {
        let app = launch()
        XCTAssertTrue(element(app, "settings").waitForExistence(timeout: 10))
        element(app, "settings").tap()
        let link = element(app, "btn-guide")
        XCTAssertTrue(link.waitForExistence(timeout: 5))
        link.tap()
        XCTAssertTrue(element(app, "guide-part-today").waitForExistence(timeout: 5))
        let picture = element(app, "guidePicture-today")
        XCTAssertTrue(picture.waitForExistence(timeout: 5))
        picture.tap()
        XCTAssertTrue(element(app, "guideViewer").waitForExistence(timeout: 5))
        element(app, "guideViewerDone").firstMatch.tap()
        XCTAssertTrue(element(app, "guide-part-today").waitForExistence(timeout: 5))
    }

    func testWhatsNewShowsVersion20() {
        let app = launch()
        XCTAssertTrue(element(app, "settings").waitForExistence(timeout: 10))
        element(app, "settings").tap()
        let link = element(app, "btn-whatsnew")
        XCTAssertTrue(link.waitForExistence(timeout: 5))
        link.tap()
        XCTAssertTrue(element(app, "screen-whatsnew").waitForExistence(timeout: 5))
        XCTAssertTrue(element(app, "version-2.0").exists)
    }
}
