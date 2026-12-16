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
            try select(["蜜桃粉", "Peach", "薰衣草紫", "Lavender", "雾霾蓝", "Misty Blue", "奶油黄", "Butter Yellow", "莫奈", "Monet"])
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

    func testMonetWidget() throws {
        app.launch()
        XCUIDevice.shared.press(.home)
        Thread.sleep(forTimeInterval: 1)
        let icon = home.icons["LinellaeClock"].firstMatch
        if !icon.exists || !icon.isHittable { home.swipeLeft() }
        try XCTSkipUnless(icon.exists && icon.frame.width > 130, "Add the widget before testing its configuration.")
        icon.press(forDuration: 0.9)
        try select(["编辑小组件", "Edit Widget"])
        Thread.sleep(forTimeInterval: 2)
        if !home.buttons["莫奈"].exists && !home.buttons["Monet"].exists {
            try select(["蜜桃粉", "Peach", "薰衣草紫", "Lavender", "薄荷绿", "Mint",
                        "雾霾蓝", "Misty Blue", "奶油黄", "Butter Yellow"])
            try select(["莫奈", "Monet"])
        }
        Thread.sleep(forTimeInterval: 1)
        home.tables.firstMatch.swipeUp()
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = "Monet editor"
        attachment.lifetime = .keepAlways
        add(attachment)
        if !home.buttons["外"].exists && !home.buttons["Outside"].exists {
            try select(["中间", "Middle", "内", "Inside"])
            try select(["外", "Outside"])
        }
        if !home.buttons["连续平滑"].exists && !home.buttons["Smooth"].exists {
            try select(["跳转", "Tick"])
            try select(["连续平滑", "Smooth"])
        }
        let field = home.tables.textFields.firstMatch
        guard field.waitForExistence(timeout: 3) else { return XCTFail("Missing Monet hex color") }
        let seed = "007769"
        if field.value as? String != seed {
            field.coordinate(withNormalizedOffset: CGVector(dx: 0.99, dy: 0.5)).tap()
            field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 16))
            field.typeText(seed + "\n")
            XCTAssertEqual(field.value as? String, seed)
        }
        home.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.92)).tap()
        Thread.sleep(forTimeInterval: 3)
        icon.tap()
        XCTAssertTrue(app.buttons["monet.copy"].waitForExistence(timeout: 8))
        XCTAssertEqual(app.buttons["monet.copy"].value as? String, seed)
        for names in [["连续平滑", "Smooth"], ["外", "Outside"]] {
            let segment = app.buttons.matching(NSPredicate(format: "label IN %@", names)).firstMatch
            XCTAssertTrue(segment.isSelected)
        }
        XCUIDevice.shared.press(.home)
    }
}
