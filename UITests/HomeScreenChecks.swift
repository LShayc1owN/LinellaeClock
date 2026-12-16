import XCTest

@MainActor
final class HomeScreenChecks: XCTestCase {
    let home = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    let app = XCUIApplication()

    func testInstallWidget() throws {
        app.launch()
        try showHomePage()
        let icon = home.icons["Scallop Clock"].firstMatch
        if icon.frame.width < 130 {
            // A fresh simulator installation may not register its widget until the
            // first ordinary launch from SpringBoard, especially on iOS 18.
            icon.tap()
            XCTAssertTrue(app.wait(for: .runningForeground, timeout: 10))
            Thread.sleep(forTimeInterval: 3)
            try showHomePage()
            icon.press(forDuration: 0.85)
            let small = home.buttons.matching(NSPredicate(
                format: "label IN %@", ["小型小组件", "小号小组件", "Small Widget", "Small"]
            )).firstMatch
            guard small.waitForExistence(timeout: 8) else {
                return XCTFail("Small widget unavailable in the Home Screen menu.")
            }
            small.tap()
        }
        Thread.sleep(forTimeInterval: 3)
        app.terminate()
        XCTAssertTrue(icon.waitForExistence(timeout: 5))
        XCTAssertGreaterThan(icon.frame.width, 130)
        saveScreen("Widget without host app")
    }

    private func showHomePage() throws {
        XCUIDevice.shared.press(.home)
        Thread.sleep(forTimeInterval: 1)
        let icon = home.icons["Scallop Clock"].firstMatch
        if !icon.exists || !icon.isHittable {
            home.swipeLeft()
        }
        try XCTSkipUnless(icon.waitForExistence(timeout: 5), "Use a fresh simulator with the app on page 1 or 2.")
    }

    private func saveScreen(_ title: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = title
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
