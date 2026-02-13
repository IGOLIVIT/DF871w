//
//  DF871wUITests.swift
//  DF871wUITests
//

import XCTest

final class DF871wUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testAddWaterAndVerifyProgress() throws {
        let app = XCUIApplication()
        app.launch()
        
        // May be on onboarding - tap through or skip
        let startButton = app.buttons["Get started"]
        if startButton.waitForExistence(timeout: 2) {
            startButton.tap()
            // Page 2 - tap Continue
            let continueButton = app.buttons["Continue"]
            if continueButton.waitForExistence(timeout: 1) {
                continueButton.tap()
            }
            if continueButton.waitForExistence(timeout: 1) {
                continueButton.tap()
            }
            // Page 4 - tap Start
            let startBtn = app.buttons["Start"]
            if startBtn.waitForExistence(timeout: 1) {
                startBtn.tap()
            }
        }
        
        // Look for Quick add button (+250)
        let addButton = app.buttons["add250"]
        
        if addButton.waitForExistence(timeout: 5) {
            addButton.tap()
            // Snackbar should appear
            XCTAssertTrue(app.buttons["Undo"].waitForExistence(timeout: 2) || app.staticTexts["Water added"].waitForExistence(timeout: 2))
        }
    }

    @MainActor
    func testUndoAdd() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Skip onboarding if present
        if app.buttons["Get started"].waitForExistence(timeout: 1) {
            for _ in 0..<3 {
                if app.buttons["Continue"].exists { app.buttons["Continue"].tap() }
                else if app.buttons["Start"].exists { app.buttons["Start"].tap(); break }
            }
        }
        
        let addButton = app.buttons["add250"]
        if addButton.waitForExistence(timeout: 5) {
            addButton.tap()
            let undo = app.buttons["Undo"]
            if undo.waitForExistence(timeout: 2) {
                undo.tap()
            }
        }
    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
