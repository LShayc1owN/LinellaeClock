import XCTest

@MainActor
final class StudioChecks: XCTestCase {
    let app = XCUIApplication()

    private func button(_ names: [String]) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label IN %@", names)).firstMatch
    }

    func testPlayWithHands() throws {
        app.launch()
        let face = app.descendants(matching: .any)["preview.clock"].firstMatch
        guard face.waitForExistence(timeout: 8) else { return XCTFail("Missing clock preview") }
        let center = face.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let scale = face.frame.width / 494
        func point(_ angle: Double, _ radius: CGFloat) -> XCUICoordinate {
            center.withOffset(CGVector(dx: sin(angle) * radius * scale, dy: -cos(angle) * radius * scale))
        }
        func drag(period: Double, radius: CGFloat, turns: Double) {
            let now = Date()
            let local = floor(now.timeIntervalSinceReferenceDate) + Double(TimeZone.current.secondsFromGMT(for: now))
            let angle = 2 * Double.pi * local.truncatingRemainder(dividingBy: period) / period
            point(angle, radius).press(forDuration: 0.15, thenDragTo: point(angle + turns * .pi * 2, 182),
                                       withVelocity: XCUIGestureVelocity(rawValue: 120), thenHoldForDuration: 0.55)
            Thread.sleep(forTimeInterval: 0.85)
        }
        drag(period: 3600, radius: 110, turns: 0.34)
        drag(period: 43200, radius: 70, turns: -0.31)
        drag(period: 60, radius: 190, turns: 0.36)
        XCTAssertTrue(app.buttons["palette.peach"].isSelected)
        XCTAssertTrue(button(["跳转", "Tick"]).isSelected)
        XCTAssertTrue(button(["中间", "Middle"]).isSelected)
        savePreview("After releasing the hands")

        app.switches["outline"].firstMatch.tap()
        app.scrollViews.firstMatch.swipeUp()
        button(["连续平滑", "Smooth"]).tap()
        drag(period: 60, radius: 190, turns: -0.34)
        XCTAssertTrue(button(["连续平滑", "Smooth"]).isSelected)
        savePreview("After releasing the sweeping dot")
    }

    func testMonetMotionAndPosition() throws {
        app.launch()
        let monet = app.buttons["palette.monet"]
        XCTAssertTrue(monet.waitForExistence(timeout: 8))
        monet.tap()
        XCTAssertTrue(app.buttons["monet.copy"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["monet.photo"].exists)
        savePreview("Monet")
        let tick = button(["跳转", "Tick"])
        let middle = button(["中间", "Middle"])
        if !middle.isHittable { app.scrollViews.firstMatch.swipeUp() }
        XCTAssertTrue(tick.isSelected)
        XCTAssertTrue(middle.isSelected)
        let smooth = button(["连续平滑", "Smooth"])
        smooth.tap()
        XCTAssertTrue(smooth.isSelected)
        for labels in [["内", "Inside"], ["外", "Outside"], ["中间", "Middle"]] {
            let position = button(labels)
            position.tap()
            XCTAssertTrue(position.isSelected)
            savePreview(labels[1])
        }
        tick.tap()
        XCTAssertTrue(tick.isSelected)
    }

    func testManualColor() {
        app.launch()
        let picker = app.descendants(matching: .colorWell)["monet.color"]
        XCTAssertTrue(picker.waitForExistence(timeout: 8))
        if !picker.isHittable { app.scrollViews.firstMatch.swipeUp() }
        picker.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
        let spectrum = button(["光谱", "Spectrum"])
        guard spectrum.waitForExistence(timeout: 5) else { return XCTFail("No color spectrum") }
        spectrum.tap()
        savePreview("Color spectrum")
        let close = button(["关闭", "Close"])
        let point = spectrum.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        point.withOffset(CGVector(dx: -50, dy: 102)).tap()
        if close.exists { close.tap() }
        XCTAssertTrue(app.buttons["monet.copy"].waitForExistence(timeout: 4))
        savePreview("Custom color")
    }

    // Run on a test simulator with a sample photo in the library.
    func testPhotoSeed() throws {
        app.launch()
        let photo = app.buttons["monet.photo"]
        XCTAssertTrue(photo.waitForExistence(timeout: 6))
        if !photo.isHittable { app.scrollViews.firstMatch.swipeUp() }
        photo.tap()
        let image = app.images.matching(identifier: "PXGGridLayout-Info").firstMatch
        try XCTSkipUnless(image.waitForExistence(timeout: 6), "Add a sample image on the test simulator.")
        image.tap()
        let copy = app.buttons["monet.copy"]
        guard copy.waitForExistence(timeout: 8) else { return XCTFail("No color after selecting a photo") }
        XCTAssertEqual((copy.value as? String)?.count, 6)
        savePreview("Photo color")
    }

    private func savePreview(_ title: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = title
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
