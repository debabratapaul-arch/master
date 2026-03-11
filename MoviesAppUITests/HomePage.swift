import XCTest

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
