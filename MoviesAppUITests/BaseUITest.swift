import XCTest

class BaseUITest: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        try super.setUpWithError()
        continueAfterFailure = false

        app = XCUIApplication()
        // Add any launch arguments your app supports to make tests deterministic
        app.launchArguments += [
            "-uiTests",
            "-resetState", "YES",
            "-skipAnimations", "YES"
        ]
        app.launchEnvironment["UITESTS"] = "1"
        app.launch()
        waitForAppToBeStable()
    }

    override func tearDownWithError() throws {
        app.terminate()
        try super.tearDownWithError()
    }

    func waitForAppToBeStable(timeout: TimeInterval = 5) {
        _ = app.wait(for: .runningForeground, timeout: timeout)
    }

    func waitFor(element: XCUIElement, timeout: TimeInterval = 5, file: StaticString = #filePath, line: UInt = #line) {
        let exists = element.waitForExistence(timeout: timeout)
        XCTAssertTrue(exists, "Expected element to exist: \(element)", file: file, line: line)
    }

    func tap(_ element: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        waitFor(element: element, timeout: 5, file: file, line: line)
        element.tap()
    }

    func type(_ text: String, into element: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        waitFor(element: element, timeout: 5, file: file, line: line)
        element.tap()
        element.typeText(text)
    }

    func attachScreenshot(name: String = "Screenshot", lifetime: XCTAttachment.Lifetime = .keepAlways) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = lifetime
        add(attachment)
    }
}
