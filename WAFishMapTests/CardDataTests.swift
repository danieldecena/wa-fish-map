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

    /// June: one fish at its peak. May: the same fish on its shoulder.
    /// September: two good fish, and the card agrees with the pin.
    private func noteModel() throws -> FishingMapModel {
        let model = try model()
        let rows = [
            SpeciesSeason(species: "A", bestMonths: [6]),
            SpeciesSeason(species: "B", bestMonths: [1], goodMonths: [9]),
            SpeciesSeason(species: "C", bestMonths: [1], goodMonths: [9]),
        ]
        model.guide = FisheryGuide(updated: "", disclaimer: "", wdfwURL: "",
                                   areas: [AreaFishery(areaName: "13", species: rows)],
                                   freshwater: FreshwaterGuide(species: rows), seasonRisk: [])
        return model
    }

    private func note(_ subject: CardSubject, _ model: FishingMapModel, month: Int,
                      filter: String? = nil) throws -> String? {
        let date = try #require(DateComponents(calendar: .current, year: 2026, month: month, day: 15).date)
        return try #require(CardData.make(subject, members: [], model: model, planDate: date, filter: filter)).ratingNote
    }

    @Test func aCardSaysWhyItsPinDiffersFromItsBestFish() throws {
        let model = try noteModel()
        let pin = CardSubject.selection(.pin(try #require(model.accessSites.first).id))
        #expect(try note(pin, model, month: 6) == "Good overall. The colour weighs the best three fish here.")
        #expect(try note(pin, model, month: 5) == "Slow overall. The colour weighs the best three fish here.")
        let lake = CardSubject.selection(.lake(try #require(model.lakes.first).id))
        #expect(try note(lake, model, month: 6) == "Fair overall. The colour averages the best three fish here.")
    }

    @Test func theColourIsNotExplainedWhenThereIsNothingToExplain() throws {
        let model = try noteModel()
        let pin = CardSubject.selection(.pin(try #require(model.accessSites.first).id))
        #expect(try note(pin, model, month: 9) == nil, "the pin and its best fish agree")
        #expect(try note(pin, model, month: 3) == nil, "no fish is listed")
        #expect(try note(pin, model, month: 6, filter: "A") == nil, "one species sets the colour")
        let closed = try #require(model.piers.first { $0.isClosed })
        #expect(try note(.selection(.pin(closed.id)), model, month: 6) == nil, "a closed pier is not rated")
        let river = try #require(model.rivers.first)
        #expect(try note(.selection(.river(river.id)), model, month: 6) == nil, "a river's colour is its flow")
    }

    @Test func nothingIsShownForAnIdThatIsNotThere() throws {
        #expect(card(.selection(.area("nope")), try model()) == nil)
    }
}
