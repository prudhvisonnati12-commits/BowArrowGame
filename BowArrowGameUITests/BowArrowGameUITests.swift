import XCTest

final class BowArrowGameUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testStartAndOpenSettings() {
        let app = XCUIApplication()
        app.launch()

        let startButton = app.buttons["StartButton"]
        XCTAssertTrue(startButton.waitForExistence(timeout: 2))
        startButton.tap()

        let settingsButton = app.buttons["SettingsButtonInGame"]
        XCTAssertTrue(settingsButton.waitForExistence(timeout: 2))
        settingsButton.tap()

        let muteToggle = app.switches["MuteToggle"]
        XCTAssertTrue(muteToggle.waitForExistence(timeout: 2))
        muteToggle.tap()

        let helpButton = app.cells["HelpButton"]
        XCTAssertTrue(helpButton.waitForExistence(timeout: 2))
        helpButton.tap()
    }
}
