import Foundation

/// Everything one card shows, resolved from the model the way the detail
/// sheets resolved it, so the pin colour and the card cannot disagree.
@MainActor
struct CardData {
    let title: String
    let subtitle: String
    var rating: FishingRating?
    /// Where a river's flow sits against its own history. Rivers only.
    var flowNote: String?
    var isClosed = false
    var fishery: AreaFishery?
    /// What the card lists and gives a page each.
    var species: [SpeciesSeason] = []
    var hiddenSpeciesCount = 0
    /// Said when the pin's colour is not the best listed fish's own rating.
    var ratingNote: String?
    /// Said on the first page when there is no species to list.
    var emptyMessage = ""
    var extras: [CardPage] = []
    var coordinate: LonLat?
    var isMarine = false
    var site: AccessSite?
    var pier: FishingPier?
    var river: River?
    var lake: Lake?
    var protectedArea: ProtectedAreaCheck = .clear

    var directionsName: String? { site?.facilityName ?? pier?.name }

    private static let noGuidance = "No seasonal guidance for this spot's area yet. Marker shown neutral."
    private static let nothingPeaking =
        "Nothing is peaking here this month. Check back closer to a run, and confirm openings with WDFW."

    static func make(_ subject: CardSubject, members: Set<String>, model: FishingMapModel,
                     planDate: Date, filter: String?) -> CardData? {
        let month = PlanClock.month(for: planDate)
        switch subject {
        case .site(let id, _), .selection(.pin(let id)):
            if let site = model.accessSites.first(where: { $0.id == id }) {
                return self.site(site, model: model, month: month, filter: filter)
            }
            guard let pier = model.piers.first(where: { $0.id == id }) else { return nil }
            return self.pier(pier, model: model, month: month, filter: filter)
        case .selection(.area(let id)):
            guard let area = model.marineAreas.first(where: { $0.id == id }) else { return nil }
            let shore = model.accessSites.filter { members.contains($0.id) }
            let counts = [
                count(shore.filter(\.hasLaunch).count, "launch", "launches"),
                count(model.piers.filter { members.contains($0.id) }.count, "pier", "piers"),
                count(shore.filter { !$0.hasLaunch }.count, "shore site", "shore sites"),
            ].compactMap { $0 }.joined(separator: ", ")
            var data = CardData(title: "Marine Area \(area.areaName)",
                                subtitle: [area.areaTitle, counts].filter { !$0.isEmpty }.joined(separator: " · "))
            data.fill(model.guide?.area(named: area.areaName), month: month, filter: filter)
            data.coordinate = LonLat(longitude: area.center.longitude, latitude: area.center.latitude)
            data.isMarine = true
            data.extras = [.tides]
            return data
        case .selection(.river(let id)):
            guard let river = model.rivers.first(where: { $0.id == id }) else { return nil }
            var data = CardData(title: river.name,
                                subtitle: String(format: "%.0f km in Washington", river.lengthKm))
            data.river = river
            // Only rows curated for this exact waterbody: a county row is not true of one river.
            data.species = river.resolvesWaterbody
                ? model.guide?.freshwater?.byWaterbody?[river.name] ?? [] : []
            if let stats = model.stats(for: river), let discharge = model.flow(for: river)?.discharge {
                let day = PlanClock.day(for: planDate)
                data.rating = stats.rating(discharge: discharge, month: month, day: day)
                data.flowNote = stats.summary(discharge: discharge, month: month, day: day)
                    .map { "Water flow: \($0.prefix(1).lowercased())\($0.dropFirst())" }
            }
            data.flowNote = data.flowNote ?? "Water flow: no reading to compare"
            data.extras = [.flow]
            return data
        case .selection(.lake(let id)):
            guard let lake = model.lakes.first(where: { $0.id == id }) else { return nil }
            var data = CardData(title: lake.name, subtitle: "\(lake.county) County lake")
            let fishery = model.accessSites.first { members.contains($0.id) }.flatMap { model.fishery(for: $0) }
                ?? model.guide?.freshwater?.fishery(county: lake.county, waterbody: nil, lakeSpecies: lake.species)
            data.fill(fishery, month: month, filter: filter)
            data.lake = lake
            data.extras = [.lakeFacts]
            return data
        }
    }

    private static func count(_ n: Int, _ one: String, _ many: String) -> String? {
        n == 0 ? nil : "\(n) \(n == 1 ? one : many)"
    }

    private mutating func fill(_ fishery: AreaFishery?, month: Int, filter: String?) {
        self.fishery = fishery
        rating = fishery?.rating(inMonth: month, species: filter)
        species = fishery?.inSeason(month: month) ?? []
        if filter == nil, let fishery, let rating, let best = species.first, best.rating(inMonth: month) != rating {
            let verb = fishery.areaName == "freshwater" ? "averages" : "weighs"
            let fish = fishery.species.count < 3 ? "the fish" : "the best three fish"
            ratingNote = "\(rating.label) overall. The colour \(verb) \(fish) here."
        }
        hiddenSpeciesCount = (fishery?.species.count ?? 0) - species.count
        emptyMessage = fishery == nil ? Self.noGuidance : Self.nothingPeaking
    }

    private static func site(_ site: AccessSite, model: FishingMapModel, month: Int, filter: String?) -> CardData {
        let kind = site.hasLaunch ? "Boat launch" : "Shore access"
        var data = CardData(title: site.facilityName,
                            subtitle: site.countyName.isEmpty ? kind : "\(kind) · \(site.countyName) County")
        data.fill(model.fishery(for: site), month: month, filter: filter)
        data.site = site
        data.lake = model.lake(for: site)
        data.coordinate = site.coordinate
        data.isMarine = model.isMarine(site)
        data.protectedArea = model.protectedAreaCheck(for: site)
        data.extras = data.protectedPages + [.access]
            + (site.directions.isEmpty ? [] : [.directions])
            + (data.lake == nil ? [] : [.lakeFacts])
            + data.conditionPages
        return data
    }

    private static func pier(_ pier: FishingPier, model: FishingMapModel, month: Int, filter: String?) -> CardData {
        var data = CardData(title: pier.name, subtitle: "Public fishing pier · \(pier.countyName) County")
        data.fill(model.fishery(for: pier), month: month, filter: filter)
        data.isClosed = pier.isClosed
        if pier.isClosed {
            data.rating = nil
            data.ratingNote = nil
        }
        data.pier = pier
        data.coordinate = pier.coordinate
        data.isMarine = model.isMarine(pier)
        data.protectedArea = model.protectedAreaCheck(for: pier)
        data.extras = data.protectedPages + [.access] + data.conditionPages
        return data
    }

    private var protectedPages: [CardPage] {
        if case .clear = protectedArea { [] } else { [.protectedArea] }
    }

    private var conditionPages: [CardPage] {
        [.daylight] + (isMarine ? [.tides, .buoy] : []) + [.weather]
    }
}
