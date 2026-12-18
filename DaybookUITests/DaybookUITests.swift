import XCTest

final class DaybookUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    func testAddCoffee() {
        app.buttons["add"].tap()
        app.buttons["save"].tap()
        XCTAssertEqual(app.staticTexts["total"].label, "$184.50")
        XCTAssertTrue(app.staticTexts["Coffee"].exists)
    }

    func testCancel() {
        app.buttons["add"].tap()
        app.buttons["cancel"].tap()
        XCTAssertEqual(app.staticTexts["total"].label, "$178.50")
        XCTAssertTrue(app.buttons["add"].exists)
    }

    func testUndo() {
        app.buttons["add"].tap()
        app.buttons["save"].tap()
        app.buttons["undo"].tap()
        XCTAssertEqual(app.staticTexts["total"].label, "$178.50")
        XCTAssertFalse(app.staticTexts["Coffee"].exists)
    }
}
