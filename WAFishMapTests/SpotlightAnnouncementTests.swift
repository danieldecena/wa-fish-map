import Testing
@testable import WAFishMap

struct SpotlightAnnouncementTests {
    @Test func anAreaSaysItsNameAndHowManySites() {
        #expect(SpotlightAnnouncement.text(name: "Marine Area 9", selection: .area("9"), sites: 7)
                == "Marine Area 9 selected, 7 sites")
    }

    @Test func oneSiteIsSingular() {
        #expect(SpotlightAnnouncement.text(name: "Skagit River", selection: .river("Skagit River"), sites: 1)
                == "Skagit River selected, 1 site")
    }

    @Test func aPlaceWithNoSitesSaysSo() {
        #expect(SpotlightAnnouncement.text(name: "Lake Lenice", selection: .lake("lenice"), sites: 0)
                == "Lake Lenice selected, no sites")
    }

    /// A pin is one site, so a count would only be noise.
    @Test func aPinSaysOnlyItsName() {
        #expect(SpotlightAnnouncement.text(name: "Boston Harbor", selection: .pin("1"), sites: 1)
                == "Boston Harbor selected")
    }
}
