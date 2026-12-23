import Foundation
import Testing
@testable import WAFishMap

/// What a card says, resolved against the bundled sample.
@MainActor
struct CardDataTests {
    private func model() throws -> FishingMapModel {
        let model = FishingMapModel()
        try model.loadFromBundle(bundle: .main)
        model.piers = try WDFWLayerLoader.piers(from: FishingMapModel.data(.piers, in: .main))
        model.indexPiersToAreas()
        return model
    }

    private func card(_ subject: CardSubject, _ model: FishingMapModel,
                      members: Set<String> = []) -> CardData? {
        CardData.make(subject, members: members, model: model, planDate: Date(), filter: nil)
    }

    @Test func anAreaCardCountsItsSitesAndShowsTides() throws {
        let model = try model()
        let members = Set(model.accessSites.map(\.id))
        let data = try #require(card(.selection(.area("13")), model, members: members))
        #expect(data.title == "Marine Area 13")
        #expect(data.subtitle.hasPrefix("South Puget Sound · "))
        #expect(data.subtitle.contains("launch"))
        #expect(data.extras == [.tides])
    }

    @Test func aLaunchCardHasItsFactsAndForecast() throws {
        let model = try model()
        let site = try #require(model.accessSites.first)
        let data = try #require(card(.selection(.pin(site.id)), model))
        #expect(data.title == site.facilityName)
        #expect(data.extras.contains(.access))
        #expect(data.extras.contains(.daylight) && data.extras.contains(.weather))
        // The sample has no protected-area layer, and that must be said.
        #expect(data.extras.first == .protectedArea)
    }

    @Test func aClosedPierIsNeverRated() throws {
        let model = try model()
        let pier = try #require(model.piers.first { $0.isClosed })
        let data = try #require(card(.selection(.pin(pier.id)), model))
        #expect(data.isClosed && data.rating == nil)
    }

    @Test func aTappedSiteInsideAnAreaGetsTheSiteCard() throws {
        let model = try model()
        let site = try #require(model.accessSites.first)
        let data = try #require(card(.site(site.id, parent: .area("13")), model))
        #expect(data.title == site.facilityName)
    }

    @Test func aRiverCardCarriesItsFlowPageAndOnlyItsOwnRows() throws {
        let model = try model()
        let river = try #require(model.rivers.first)
        let data = try #require(card(.selection(.river(river.id)), model))
        #expect(data.extras == [.flow])
        #expect(data.flowNote?.hasPrefix("Water flow: ") == true)
        #expect(data.species.count == (model.guide?.freshwater?.byWaterbody?[river.name]?.count ?? 0))
    }

    @Test func nothingIsShownForAnIdThatIsNotThere() throws {
        #expect(card(.selection(.area("nope")), try model()) == nil)
    }
}
