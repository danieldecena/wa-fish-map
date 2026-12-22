import XCTest

/// Every screen that shows seasonal guidance must carry the disclaimer and a WDFW
/// link (CLAUDE.md). Every card has a Rules and sources page reached by the
/// shield button; this opens each kind of card and reads what is on screen.
@MainActor
final class GuidanceOnEverySheetUITests: XCTestCase {
    private static let linkLabel = "Verify seasons & limits at WDFW"

    private func launch(detail: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-uiTestingDetail", detail]
        app.launch()
        return app
    }

    private static func labels(_ app: XCUIApplication) -> String {
        app.staticTexts.allElementsBoundByIndex.map(\.label).joined(separator: " | ")
    }

    private func element(_ app: XCUIApplication, _ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    private func assertGuidance(detail: String, file: StaticString = #filePath, line: UInt = #line) {
        let app = launch(detail: detail)
        let shield = element(app, "wdfwShieldButton")
        guard shield.waitForExistence(timeout: 120) else {
            XCTFail("No \(detail) card with a shield button. On screen: \(Self.labels(app))",
                    file: file, line: line)
            return
        }
        shield.tap()

        let link = element(app, "wdfwLink")
        XCTAssertTrue(link.waitForExistence(timeout: 10),
                      "No WDFW link on the \(detail) card. On screen: \(Self.labels(app))", file: file, line: line)
        XCTAssertEqual(link.label, Self.linkLabel, file: file, line: line)

        let disclaimer = element(app, "guidanceDisclaimer")
        XCTAssertTrue(disclaimer.exists, "No disclaimer on the \(detail) card. On screen: \(Self.labels(app))",
                      file: file, line: line)
        XCTAssertFalse(disclaimer.label.isEmpty, "Empty disclaimer on the \(detail) card", file: file, line: line)
    }

    func testSiteCardCarriesDisclaimerAndWDFWLink() {
        assertGuidance(detail: "site")
    }

    func testPierCardCarriesDisclaimerAndWDFWLink() {
        assertGuidance(detail: "pier")
    }

    func testRiverCardCarriesDisclaimerAndWDFWLink() {
        assertGuidance(detail: "river")
    }

    func testInfoPopoverCarriesWDFWLink() {
        let app = launch(detail: "site")
        // The launch opens a card, which takes the top bar off the screen.
        let close = element(app, "closeCardButton")
        guard close.waitForExistence(timeout: 120) else {
            XCTFail("The card never came up. On screen: \(Self.labels(app))")
            return
        }
        close.tap()
        let button = element(app, "guidanceInfoButton")
        XCTAssertTrue(button.waitForExistence(timeout: 10), "Info button never came back. On screen: \(Self.labels(app))")
        for _ in 0..<20 where !button.isHittable {
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        button.tap()

        let link = element(app, "wdfwLink")
        XCTAssertTrue(link.waitForExistence(timeout: 10),
                      "Popover has no WDFW link. On screen: \(Self.labels(app)). Tree: \(app.debugDescription)")
        XCTAssertEqual(link.label, Self.linkLabel)
    }
}
