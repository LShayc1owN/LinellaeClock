import XCTest

@MainActor
final class AppearanceChecks: XCTestCase {
    let home = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    let app = XCUIApplication()

    private func tap(_ names: [String]) throws {
        let button = home.descendants(matching: .any).matching(NSPredicate(format: "label IN %@", names)).firstMatch
        guard button.waitForExistence(timeout: 4) else {
            throw TestIssue.unavailable
        }
        button.tap()
    }

    enum TestIssue: Error { case unavailable }

    func testAddAnother() throws {
        app.launch()
        XCUIDevice.shared.press(.home)
        Thread.sleep(forTimeInterval: 1)
        let icon = home.icons["LinellaeClock"].firstMatch
        if !icon.exists || !icon.isHittable { home.swipeLeft() }
        try XCTSkipUnless(icon.exists && icon.frame.width > 130, "Install a widget on the Home Screen first.")
        if home.icons.matching(identifier: "LinellaeClock").count < 2 {
            icon.press(forDuration: 0.9)
            try tap(["编辑主屏幕", "Edit Home Screen"])
            try tap(["编辑", "Edit"])
            try tap(["添加小组件", "Add Widget", " 添加小组件", " Add Widget"])
            let search = home.searchFields.matching(NSPredicate(format: "label IN %@", ["搜索小组件", "Search Widgets"])).firstMatch
            guard search.waitForExistence(timeout: 5) else {
                throw TestIssue.unavailable
            }
            search.tap()
            let onboarding = home.buttons.matching(NSPredicate(format: "label IN %@", ["继续", "Continue"])).firstMatch
            if onboarding.exists && onboarding.isHittable { onboarding.tap() }
            search.typeText("LinellaeClock")
            Thread.sleep(forTimeInterval: 1)
            let result = home.staticTexts["LinellaeClock"].firstMatch
            guard result.waitForExistence(timeout: 4) else {
                throw TestIssue.unavailable
            }
            result.tap()
            try tap(["添加小组件", "Add Widget", " 添加小组件", " Add Widget"])
            Thread.sleep(forTimeInterval: 1)
            try tap(["完成", "Done"])
        }
        Thread.sleep(forTimeInterval: 2)
        XCTAssertEqual(home.icons.matching(identifier: "LinellaeClock").count, 2)
    }

    func testHomeScreenStyles() throws {
        guard #available(iOS 26, *) else { throw XCTSkip("Clear mode requires iOS 26.") }
        app.launch()
        XCUIDevice.shared.press(.home)
        Thread.sleep(forTimeInterval: 1)
        let icon = home.icons["LinellaeClock"].firstMatch
        if !icon.exists || !icon.isHittable { home.swipeLeft() }
        try XCTSkipUnless(icon.exists && icon.frame.width > 130)
        home.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.54)).press(forDuration: 1.4)
        try tap(["编辑", "Edit"])
        try tap(["自定义", "自定", "Customize"])
        Thread.sleep(forTimeInterval: 1)
        for names in [["透明", "清透", "Clear"], ["色调", "着色", "染色", "Tinted"], ["默认", "Default"]] {
            try tap(names)
            Thread.sleep(forTimeInterval: 3)
            let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
            attachment.name = names[0]
            attachment.lifetime = .keepAlways
            add(attachment)
        }
        home.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.51)).tap()
    }
}
