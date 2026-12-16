import XCTest

@MainActor
final class EditChecks: XCTestCase {
    let home = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    let app = XCUIApplication()

    private enum EditorError: Error { case missingSelection }

    private func select(_ labels: [String]) throws {
        let control = home.descendants(matching: .any)
            .matching(NSPredicate(format: "label IN %@", labels)).firstMatch
        guard control.waitForExistence(timeout: 6) else {
            XCTFail("Missing selection \(labels)")
            throw EditorError.missingSelection
        }
        control.tap()
    }

    func testChangeColorAndOpenPreview() throws {
        app.launch()
        XCUIDevice.shared.press(.home)
        Thread.sleep(forTimeInterval: 1)
        let icon = home.icons["LinellaeClock"].firstMatch
        if !icon.exists || !icon.isHittable { home.swipeLeft() }
        try XCTSkipUnless(icon.exists && icon.frame.width > 130, "Add the widget before testing its configuration.")
        icon.press(forDuration: 0.9)
        try select(["编辑小组件", "Edit Widget"])
        Thread.sleep(forTimeInterval: 2)
        if !home.buttons["薄荷绿"].exists && !home.buttons["Mint"].exists {
            try select(["蜜桃粉", "Peach", "薰衣草紫", "Lavender", "雾霾蓝", "Misty Blue", "奶油黄", "Butter Yellow"])
            try select(["薄荷绿", "Mint"])
        }
        if !home.buttons["半透明"].exists && !home.buttons["Translucent"].exists {
            try select(["纯色", "Solid"])
            try select(["半透明", "Translucent"])
        }
        Thread.sleep(forTimeInterval: 1)
        home.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.80)).tap()
        Thread.sleep(forTimeInterval: 4)
        app.terminate()
        home.swipeRight()
        Thread.sleep(forTimeInterval: 1)
        home.swipeLeft()
        Thread.sleep(forTimeInterval: 1)
        icon.tap()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 10))
        XCTAssertTrue(app.buttons["palette.mint"].waitForExistence(timeout: 5))
        let previewColor = app.staticTexts["preview.palette"]
        let matches = NSPredicate(format: "label IN %@", ["薄荷绿", "Mint"])
        let updated = XCTNSPredicateExpectation(predicate: matches, object: previewColor)
        XCTAssertEqual(XCTWaiter.wait(for: [updated], timeout: 5), .completed, previewColor.label)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = "Preview opened from Home Screen"
        attachment.lifetime = .keepAlways
        add(attachment)
        let segment = app.buttons.matching(NSPredicate(format: "label IN %@", ["半透明", "Translucent"])).firstMatch
        XCTAssertTrue(segment.isSelected)
        XCUIDevice.shared.press(.home)
        Thread.sleep(forTimeInterval: 1)
        app.terminate()
    }
}
