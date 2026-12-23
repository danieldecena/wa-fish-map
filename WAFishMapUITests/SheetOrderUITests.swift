import XCTest

/// The card opens on "What's biting". It is the one thing no other app has, so
/// it has to be on the first page rather than behind the arrows (design
/// critique, 2026-10-14).
@MainActor
final class SheetOrderUITests: XCTestCase {
    private func launch(detail: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-uiTestingDetail", detail]
        app.launch()
        return app
    }

    private func element(_ app: XCUIApplication, _ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    private static func labels(_ app: XCUIApplication) -> String {
        app.staticTexts.allElementsBoundByIndex.map(\.label).joined(separator: " | ")
    }

    private func assertBitingLeads(detail: String, file: StaticString = #filePath, line: UInt = #line) {
        let app = launch(detail: detail)
        let card = element(app, "selectionCard")
        guard card.waitForExistence(timeout: 120) else {
            XCTFail("The \(detail) card never came up. On screen: \(Self.labels(app))", file: file, line: line)
            return
        }
        let biting = element(app, "whatsBitingHeading")
        XCTAssertTrue(biting.waitForExistence(timeout: 10) && biting.isHittable,
                      "What's biting is not on the first page of the \(detail) card. On screen: \(Self.labels(app))",
                      file: file, line: line)
    }

    /// Turning pages must not resize the card: the arrows would move out from
    /// under the finger.
    func testTheCardKeepsItsSizeAcrossPages() {
        let app = launch(detail: "site")
        let card = element(app, "selectionCard")
        guard card.waitForExistence(timeout: 120) else {
            XCTFail("The card never came up. On screen: \(Self.labels(app))")
            return
        }
        let opened = card.frame
        let next = element(app, "cardNextButton")
        for page in 2...6 {
            next.tap()
            // Past the 0.2 s page turn.
            RunLoop.current.run(until: Date().addingTimeInterval(1))
            XCTAssertEqual(card.frame.height, opened.height, accuracy: 1, "Page \(page) changed the card's height.")
        }
    }

    func testTheCardsButtonsAreFortyFourPoints() {
        let app = launch(detail: "site")
        guard element(app, "selectionCard").waitForExistence(timeout: 120) else {
            XCTFail("The card never came up. On screen: \(Self.labels(app))")
            return
        }
        for id in ["wdfwShieldButton", "closeCardButton", "cardPreviousButton", "cardNextButton"] {
            let size = element(app, id).frame.size
            // Frames come back as 43.999…, hence the half point.
            XCTAssertGreaterThanOrEqual(size.width, 43.5, "\(id) is \(size.width) wide.")
            XCTAssertGreaterThanOrEqual(size.height, 43.5, "\(id) is \(size.height) tall.")
        }
    }

    func testSiteCardLeadsWithWhatsBiting() {
        assertBitingLeads(detail: "site")
    }

    func testPierCardLeadsWithWhatsBiting() {
        assertBitingLeads(detail: "pier")
    }
}
