import XCTest

struct SettingsPage {
    let app: XCUIApplication

    // SettingsView shows a NavigationTitle("Settings") and rows like "Report a bug".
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
