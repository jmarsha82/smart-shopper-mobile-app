//
//  smartShopperUITests.swift
//  smartShopperUITests
//

//

import XCTest

class SmartShopperUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it is important to set the initial state, such as interface orientation,
        // before the tests run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    func testExample() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))
    }

    func testLaunchPerformance() throws {
        if #available(macOS 10.15, iOS 13.0, tvOS 13.0, *) {
            // This measures how long it takes to launch your application.
            measure(metrics: [XCTApplicationLaunchMetric()]) {
                XCUIApplication().launch()
            }
        }
    }

    func testCustomListNavButton() throws {
        let app = XCUIApplication()
        app.launch()

        let addListButton = app.navigationBars.buttons["Add List"]
        XCTAssert(addListButton.exists)
    }

    func testAddListButton() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))
    }

    func testEditFilterButton() throws {
        let app = XCUIApplication()
        app.launch()

        let editFilterButton = app.buttons["EditFilter"]
        XCTAssert(editFilterButton.exists)
    }

    func testDeleteFilterButton() throws {
        let app = XCUIApplication()
        app.launch()

        let deleteFilterButton = app.buttons["DeleteFilter"]
        XCTAssert(deleteFilterButton.exists)
    }

}
