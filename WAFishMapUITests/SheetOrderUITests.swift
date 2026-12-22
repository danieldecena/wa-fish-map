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

    func testSiteCardLeadsWithWhatsBiting() {
        assertBitingLeads(detail: "site")
    }

    func testPierCardLeadsWithWhatsBiting() {
        assertBitingLeads(detail: "pier")
    }
}
