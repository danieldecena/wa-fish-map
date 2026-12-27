import XCTest

/// What each kind of selection puts on screen. The guidance rule binds every
/// card (CLAUDE.md): the WDFW shield on every page, and a Rules and sources
/// page with the disclaimer and the link.
///
/// The test data holds one marine area, 13.
@MainActor
final class SpotlightUITests: XCTestCase {
    private func launch(select: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-uiTestingSelect", select]
        app.launch()
        return app
    }

    private func element(_ app: XCUIApplication, _ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    private static func labels(_ app: XCUIApplication) -> String {
        app.staticTexts.allElementsBoundByIndex.map(\.label).joined(separator: " | ")
    }

    private func assertGuidanceOnEveryPage(select: String, file: StaticString = #filePath, line: UInt = #line) {
        let app = launch(select: select)
        let pageLabel = element(app, "cardPageLabel")
        guard pageLabel.waitForExistence(timeout: 120),
              let count = pageLabel.label.split(separator: " ").last.flatMap({ Int($0) }) else {
            XCTFail("No paged card for \(select). On screen: \(Self.labels(app))", file: file, line: line)
            return
        }
        let shield = element(app, "wdfwShieldButton")
        let next = element(app, "cardNextButton")
        for page in 1...count {
            XCTAssertTrue(shield.exists && shield.isHittable,
                          "No shield on page \(page) of \(count) for \(select). On screen: \(Self.labels(app))",
                          file: file, line: line)
            next.tap()
            // Past the 0.2 s page turn.
            RunLoop.current.run(until: Date().addingTimeInterval(0.4))
        }
        guard shield.exists else { return }
        shield.tap()

        let link = element(app, "wdfwLink")
        XCTAssertTrue(link.waitForExistence(timeout: 10),
                      "No WDFW link for \(select). On screen: \(Self.labels(app))", file: file, line: line)
        let disclaimer = element(app, "guidanceDisclaimer")
        XCTAssertTrue(disclaimer.exists && !disclaimer.label.isEmpty,
                      "No disclaimer for \(select). On screen: \(Self.labels(app))", file: file, line: line)
    }

    func testAnAreaCardCarriesGuidanceOnEveryPage() {
        assertGuidanceOnEveryPage(select: "area:13")
    }

    func testALakeCardCarriesGuidanceOnEveryPage() {
        assertGuidanceOnEveryPage(select: "lake")
    }

    func testAPinCardCarriesGuidanceOnEveryPage() {
        assertGuidanceOnEveryPage(select: "pin")
    }

    func testACardForAPinInsideAnAreaCarriesGuidanceOnEveryPage() {
        assertGuidanceOnEveryPage(select: "pinInArea:13")
    }

    func testTappingASectionNameJumpsToIt() {
        let app = launch(select: "area:13")
        let rules = element(app, "cardSectionRules")
        guard rules.waitForExistence(timeout: 120) else {
            XCTFail("No section names on the card. On screen: \(Self.labels(app))")
            return
        }
        XCTAssertFalse(rules.isSelected, "Rules is marked current on the first page.")
        rules.tap()
        XCTAssertTrue(element(app, "cardSectionRules").isSelected, "Rules is not marked current after the tap.")
        XCTAssertTrue(element(app, "wdfwLink").waitForExistence(timeout: 10),
                      "Rules did not lead to the rules page. On screen: \(Self.labels(app))")
    }

    /// The key is the last thing on Rules, so it shows whether the page fits.
    func testTheColourKeyShowsOnRulesWithoutScrolling() {
        let app = launch(select: "pin")
        let shield = element(app, "wdfwShieldButton")
        guard shield.waitForExistence(timeout: 120) else {
            XCTFail("No card. On screen: \(Self.labels(app))")
            return
        }
        shield.tap()
        let key = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH 'Map key:'")).firstMatch
        XCTAssertTrue(key.waitForExistence(timeout: 10), "No colour key. On screen: \(Self.labels(app))")
        RunLoop.current.run(until: Date().addingTimeInterval(0.4))
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "rules"
        shot.lifetime = .keepAlways
        add(shot)
        let pager = element(app, "cardNextButton")
        print("RULES card \(element(app, "selectionCard").frame) key \(key.frame) pager \(pager.frame)")
        XCTAssertLessThanOrEqual(key.frame.maxY, pager.frame.minY, "The key is below the fold.")
    }

    func testDirectionsSitsWithTheSpotNotTheRules() {
        let app = launch(select: "pin")
        let spot = element(app, "cardSectionSpot")
        guard spot.waitForExistence(timeout: 120) else {
            XCTFail("No Spot section on the card. On screen: \(Self.labels(app))")
            return
        }
        spot.tap()
        // A protected-area page, when there is one, comes before the launch facts.
        if !element(app, "directionsButton").waitForExistence(timeout: 5) {
            element(app, "cardNextButton").tap()
        }
        XCTAssertTrue(element(app, "directionsButton").waitForExistence(timeout: 10),
                      "No Directions with the launch facts. On screen: \(Self.labels(app))")
        element(app, "cardSectionRules").tap()
        XCTAssertTrue(element(app, "wdfwLink").waitForExistence(timeout: 10))
        XCTAssertFalse(element(app, "directionsButton").exists, "Directions is still under Rules.")
    }

    func testAPinInsideALitAreaGetsALabelAndAWayBack() {
        let app = launch(select: "pinInArea:13")
        let label = element(app, "pinTooltip")
        guard label.waitForExistence(timeout: 120) else {
            XCTFail("No label beside the pin. On screen: \(Self.labels(app))")
            return
        }
        let words = ["Prime", "Good", "Fair", "Slow", "No data", "Closed"]
        XCTAssertTrue(words.contains { label.label.contains($0) }, "No rating word in \"\(label.label)\".")

        let back = element(app, "cardBackButton")
        XCTAssertEqual(back.label, "Back to Marine Area 13")
        back.tap()
        XCTAssertTrue(label.waitForNonExistence(timeout: 10), "The pin's label stayed after going back.")
        XCTAssertTrue(element(app, "selectionCard").exists, "Going back closed the card.")
        XCTAssertFalse(back.exists, "The area's own card has a back arrow.")
    }
}
