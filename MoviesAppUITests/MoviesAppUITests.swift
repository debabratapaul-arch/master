//
//  MoviesAppUITests.swift
//  MoviesAppUITests
//
//  Automation structure for MoviesApp UI tests
//

import XCTest

final class MoviesAppUITests: XCTestCase {

    // Shared app instance for this suite
    var app: XCUIApplication!

    override func setUpWithError() throws {
        try super.setUpWithError()
        continueAfterFailure = false

        app = XCUIApplication()
        app.launchArguments += [
            "-uiTests",
            "-resetState", "YES",
            "-skipAnimations", "YES"
        ]
        app.launchEnvironment["UITESTS"] = "1"
        app.launch()
        _ = app.wait(for: .runningForeground, timeout: 5)
    }

    override func tearDownWithError() throws {
        app.terminate()
        try super.tearDownWithError()
    }

    // Helper: explicit wait
    func waitFor(element: XCUIElement, timeout: TimeInterval = 5, file: StaticString = #filePath, line: UInt = #line) {
        let exists = element.waitForExistence(timeout: timeout)
        XCTAssertTrue(exists, "Expected element to exist: \(element)", file: file, line: line)
    }

    // Helper: attach a screenshot
    func attachScreenshot(name: String = "Screenshot", lifetime: XCTAttachment.Lifetime = .keepAlways) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = lifetime
        add(attachment)
    }

    // MARK: - Launch
    @MainActor
    func testLaunchesToHome() throws {
        let home = HomePage(app: app)
        home.assertLoaded()
        attachScreenshot(name: "Home_AfterLaunch")
    }

    // MARK: - Search
    @MainActor
    func testSearch_TypesQueryAndClears() throws {
        let home = HomePage(app: app)
        home.assertLoaded()
        home.focusSearch()
        home.typeInSearch("Avengers")
        home.submitSearchIfNeeded()
        attachScreenshot(name: "Home_SearchResults")
        home.clearSearchIfVisible()
        attachScreenshot(name: "Home_SearchCleared")
    }

    // MARK: - Settings
    @MainActor
    func testOpenSettings_ReportBug() throws {
        let home = HomePage(app: app)
        home.assertLoaded()
        home.openSettings()

        let settings = SettingsPage(app: app)
        settings.assertLoaded()
        settings.tapReportBug()

        _ = app.staticTexts["Recording screen"].waitForExistence(timeout: 3)
        attachScreenshot(name: "Settings_ReportBug")
    }

    // MARK: - Background/Foreground
    @MainActor
    func testBackgroundAndResume() throws {
        let home = HomePage(app: app)
        home.assertLoaded()

        XCUIDevice.shared.press(.home)
        sleep(1)
        app.activate()

        home.assertLoaded()
        attachScreenshot(name: "Home_AfterResume")
    }
}

// MARK: - Page Objects (scoped to this test suite to avoid target membership issues)
extension MoviesAppUITests {
    struct HomePage {
        let app: XCUIApplication

        // Prefer a UISearchField if present; fall back to a SwiftUI TextField with placeholder "Search"
        var searchField: XCUIElement { app.searchFields["Search"].firstMatch }
        var searchTextField: XCUIElement { app.textFields["Search"].firstMatch }

        var settingsButton: XCUIElement { app.buttons["Settings"].firstMatch }
        var moviesList: XCUIElement { app.tables["homeList"].firstMatch }

        func assertLoaded(file: StaticString = #filePath, line: UInt = #line) {
            let loaded = searchField.waitForExistence(timeout: 3)
                || searchTextField.waitForExistence(timeout: 3)
                || moviesList.waitForExistence(timeout: 5)
            XCTAssertTrue(loaded, "Home screen did not load", file: file, line: line)
        }

        func focusSearch() {
            if searchField.waitForExistence(timeout: 2) {
                searchField.tap()
            } else if searchTextField.waitForExistence(timeout: 2) {
                searchTextField.tap()
            }
        }

        func typeInSearch(_ text: String) {
            if searchField.waitForExistence(timeout: 2) {
                searchField.tap()
                searchField.typeText(text)
            } else if searchTextField.waitForExistence(timeout: 2) {
                searchTextField.tap()
                searchTextField.typeText(text)
            }
        }

        func submitSearchIfNeeded() {
            let searchButton = app.keyboards.buttons["Search"].firstMatch
            if searchButton.exists { searchButton.tap() }
        }

        func clearSearchIfVisible() {
            let clearButton = app.images["xmark.circle.fill"].firstMatch
            if clearButton.exists { clearButton.tap() }
        }

        func openSettings() {
            if settingsButton.waitForExistence(timeout: 2) {
                settingsButton.tap()
                return
            }
            let navSettings = app.navigationBars.buttons["Settings"].firstMatch
            if navSettings.exists {
                navSettings.tap()
                return
            }
            let tabSettings = app.tabBars.buttons["Settings"].firstMatch
            if tabSettings.exists {
                tabSettings.tap()
            }
        }
    }

    struct SettingsPage {
        let app: XCUIApplication

        var title: XCUIElement { app.staticTexts["Settings"].firstMatch }
        var reportBugRow: XCUIElement { app.staticTexts["Report a bug"].firstMatch }

        func assertLoaded(file: StaticString = #filePath, line: UInt = #line) {
            XCTAssertTrue(title.waitForExistence(timeout: 5), "Settings screen not visible", file: file, line: line)
        }

        func tapReportBug() {
            if reportBugRow.waitForExistence(timeout: 3) {
                reportBugRow.tap()
            }
        }
    }
}
