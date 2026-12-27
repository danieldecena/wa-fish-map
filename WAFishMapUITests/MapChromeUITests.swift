import XCTest

/// Map chrome facts only a real screen can show: the recentre button's touch
/// area, and whether the layer toggles tell assistive tech their state
/// (design critique, 2026-10-14).
@MainActor
final class MapChromeUITests: XCTestCase {
    private func launch(_ extra: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"] + extra
        app.launch()
        return app
    }

    private func element(_ app: XCUIApplication, _ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    private static func labels(_ app: XCUIApplication) -> String {
        app.staticTexts.allElementsBoundByIndex.map(\.label).joined(separator: " | ")
    }

    /// `-uiTesting` opens a card on launch, which takes the map's controls off
    /// the screen until it closes.
    private func dismissSheet(_ app: XCUIApplication) {
        let close = element(app, "closeCardButton")
        if close.waitForExistence(timeout: 120) {
            close.tap()
            _ = close.waitForNonExistence(timeout: 10)
        }
    }

    func testAnOpenCardTakesTheMapsControlsOffTheScreen() {
        let app = launch()
        let close = element(app, "closeCardButton")
        guard close.waitForExistence(timeout: 120) else {
            XCTFail("The card never came up. On screen: \(Self.labels(app))")
            return
        }
        let controls = ["recenterButton", "guidanceInfoButton"].map { ($0, element(app, $0)) }
        for (id, control) in controls {
            XCTAssertFalse(control.exists, "\(id) is on screen with a card open.")
        }
        close.tap()
        for (id, control) in controls {
            XCTAssertTrue(control.waitForExistence(timeout: 10), "\(id) did not come back.")
        }
    }

    func testRecenterButtonIsAtLeastFortyFourPoints() {
        let app = launch()
        dismissSheet(app)
        let button = element(app, "recenterButton")
        guard button.waitForExistence(timeout: 120) else {
            XCTFail("recenterButton never appeared. On screen: \(Self.labels(app))")
            return
        }
        XCTAssertGreaterThanOrEqual(button.frame.width, 44, "Recentre target is \(button.frame.width)pt wide.")
        XCTAssertGreaterThanOrEqual(button.frame.height, 44, "Recentre target is \(button.frame.height)pt tall.")
    }

    /// On is either the selected trait or a switch-style value of "1",
    /// depending on how SwiftUI exposes a button-style toggle. Accepting both
    /// is not loose: a plain `Button` reports neither, before or after a tap,
    /// which is the defect.
    private static func isOn(_ e: XCUIElement) -> Bool {
        e.isSelected || (e.value as? String) == "1"
    }

    private func assertReportsState(_ id: String, file: StaticString = #filePath, line: UInt = #line) {
        let app = launch()
        dismissSheet(app)
        let toggle = element(app, id)
        guard toggle.waitForExistence(timeout: 30) else {
            XCTFail("\(id) never appeared. On screen: \(Self.labels(app))", file: file, line: line)
            return
        }
        XCTAssertFalse(Self.isOn(toggle), "\(id) reads on before any tap.", file: file, line: line)
        for _ in 0..<20 where !toggle.isHittable {
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        toggle.tap()
        for _ in 0..<20 where !Self.isOn(toggle) {
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        XCTAssertTrue(Self.isOn(toggle),
                      "\(id) still reads off after a tap (selected: \(toggle.isSelected), value: \(String(describing: toggle.value))).",
                      file: file, line: line)
        // Kept so the on-state can be looked at, not just asserted: the
        // contrast test assumes a white label on a filled capsule.
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "\(id)-on"
        shot.lifetime = .keepAlways
        add(shot)
    }

    func testRiversToggleReportsItsState() {
        assertReportsState("riversToggle")
    }

    private func assertGuidancePopoverFits(textSize: String, file: StaticString = #filePath, line: UInt = #line) {
        let app = launch(["-UIPreferredContentSizeCategoryName", textSize])
        dismissSheet(app)
        let info = element(app, "guidanceInfoButton")
        guard info.waitForExistence(timeout: 30) else {
            XCTFail("No (i) button. On screen: \(Self.labels(app))", file: file, line: line)
            return
        }
        info.tap()
        let key = element(app, "ratingKey")
        XCTAssertTrue(key.waitForExistence(timeout: 10),
                      "No colour key. On screen: \(Self.labels(app))", file: file, line: line)
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "popover-\(textSize)"
        shot.lifetime = .keepAlways
        add(shot)

        let screen = app.windows.firstMatch.frame
        let link = element(app, "wdfwLink")
        let popover = app.popovers.firstMatch
        let bounds = popover.exists ? popover.frame : screen
        print("POPOVER \(textSize) screen \(screen) popover \(popover.exists) \(bounds) key \(key.frame) link \(link.frame)")
        XCTAssertTrue(key.frame.minX >= bounds.minX && key.frame.maxX <= bounds.maxX,
                      "The key \(key.frame) runs past the popover \(bounds).", file: file, line: line)
        for _ in 0..<6 where !bounds.contains(link.frame) {
            app.swipeUp()
        }
        let end = XCTAttachment(screenshot: app.screenshot())
        end.name = "popover-end-\(textSize)"
        end.lifetime = .keepAlways
        add(end)
        XCTAssertTrue(link.isHittable && bounds.contains(link.frame),
                      "The WDFW link \(link.frame) cannot be reached in \(bounds).", file: file, line: line)
    }

    func testTheGuidancePopoverFitsAtTheDefaultTextSize() {
        assertGuidancePopoverFits(textSize: "UICTContentSizeCategoryL")
    }

    func testTheGuidancePopoverFitsAtTheLargestTextSize() {
        assertGuidancePopoverFits(textSize: "UICTContentSizeCategoryAccessibilityXXXL")
    }

    /// Heat is hidden app-wide by `MapLayers.heatEnabled`. The Rivers control is
    /// the control: it must be found where Heat would sit, or a query that
    /// matches nothing would pass this.
    func testHeatToggleIsAbsentWhileHeatIsHidden() {
        let app = launch()
        dismissSheet(app)
        XCTAssertTrue(element(app, "riversToggle").waitForExistence(timeout: 30),
                      "riversToggle never appeared. On screen: \(Self.labels(app))")
        XCTAssertFalse(element(app, "heatToggle").exists, "Heat is hidden but heatToggle is on screen.")
    }

    func testHeatToggleReportsItsState() throws {
        throw XCTSkip("Heat is hidden by MapLayers.heatEnabled; run this when the switch is turned on.")
    }
}
