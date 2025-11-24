//  Family_Feud_NightUITests.swift
//  Project: Family Feud Night (tvOS)
//  Author: Bhagya Deepathi - IT22306890
//  Created on: November 10, 2025
//
//  Description:
//  Defines the UI test suite scaffold for the Family Feud Night project.
//  Includes example tests and launch performance measurement hooks.
//
//  ------------------------------------------------------------

//
//  Family_Feud_NightUITests.swift
//  Family Feud NightUITests
//
//  Created by STUDENT on 2025-11-10.
//

import XCTest

final class Family_Feud_NightUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    @MainActor
    func testExample() throws {
        // UI tests must launch the application that they test.
        let app = XCUIApplication()
        app.launch()

        // Use XCTAssert and related functions to verify your tests produce the correct results.
    }

    @MainActor
    func testLaunchPerformance() throws {
        if #available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 7.0, *) {
            // This measures how long it takes to launch your application.
            measure(metrics: [XCTApplicationLaunchMetric()]) {
                XCUIApplication().launch()
            }
        }
    }
}
