//  Family_Feud_NightUITestsLaunchTests.swift
//  Project: Family Feud Night (tvOS)
//  Author: Bhagya Deepathi - IT22306890
//  Created on: November 10, 2025
//
//  Description:
//  Provides the UI launch tests scaffold for measuring app startup and
//  capturing initial screenshots. Intended for future extension with
//  pre-launch setup actions.
//
//  ------------------------------------------------------------

//
//  Family_Feud_NightUITestsLaunchTests.swift
//  Family Feud NightUITests
//
//  Created by STUDENT on 2025-11-10.
//

import XCTest

final class Family_Feud_NightUITestsLaunchTests: XCTestCase {

    override class var runsForEachTargetApplicationUIConfiguration: Bool {
        true
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLaunch() throws {
        let app = XCUIApplication()
        app.launch()

        // Insert steps here to perform after app launch but before taking a screenshot,
        // such as logging into a test account or navigating somewhere in the app

        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "Launch Screen"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
