import Foundation
import Testing
@testable import WAFishMap

struct CardContentTests {
    @Test func pagesRunGlanceThenSpeciesThenExtrasThenRules() {
        let pages = CardPage.pages(species: ["Coho", "Chum"], rowsPerPage: 4, extras: [.tides, .weather])
        #expect(pages == [.glance(["Coho", "Chum"], isFirst: true), .species("Coho"), .species("Chum"),
                          .tides, .weather, .key, .rules])
    }

    @Test func aCardWithNothingToSayStillHasItsGlanceAndRules() {
        #expect(CardPage.pages(species: [], rowsPerPage: 4, extras: []) == [.glance([], isFirst: true), .key, .rules])
    }

    @Test func aLongGlanceIsSplitAndNothingIsDropped() {
        let names = ["a", "b", "c", "d", "e"]
        let pages = CardPage.pages(species: names, rowsPerPage: 2, extras: [])
        #expect(Array(pages.prefix(3)) == [.glance(["a", "b"], isFirst: true), .glance(["c", "d"], isFirst: false),
                                           .glance(["e"], isFirst: false)])
        #expect(pages.filter { if case .species = $0 { true } else { false } }.count == 5)
    }

    @Test func eachSectionsPagesSitTogetherInTheSectionOrder() {
        let pages = CardPage.pages(
            species: ["Coho"], rowsPerPage: 3,
            extras: [.protectedArea, .access, .directions, .lakeFacts, .daylight, .tides, .buoy, .weather])
        let runs = pages.map(\.section).reduce(into: [CardSection]()) { runs, section in
            if runs.last != section { runs.append(section) }
        }
        #expect(runs == CardSection.allCases)
    }

    @Test func theCardFollowsTheSelectionAndAPinTappedInsideIt() {
        #expect(CardSubject.of(selection: nil, focusedPinID: "p") == nil)
        #expect(CardSubject.of(selection: .area("9"), focusedPinID: nil) == .selection(.area("9")))
        #expect(CardSubject.of(selection: .area("9"), focusedPinID: "p") == .site("p", parent: .area("9")))
        #expect(CardSubject.of(selection: .pin("p"), focusedPinID: "p") == .selection(.pin("p")))
    }
}
