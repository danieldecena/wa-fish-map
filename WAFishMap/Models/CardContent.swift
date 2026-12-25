import Foundation

/// What the docked card is about.
enum CardSubject: Hashable {
    case selection(SpotlightSelection)
    /// A member pin tapped inside a lit area, river or lake.
    case site(String, parent: SpotlightSelection)

    static func of(selection: SpotlightSelection?, focusedPinID: String?) -> CardSubject? {
        guard let selection else { return nil }
        if case .pin = selection { return .selection(selection) }
        guard let focusedPinID else { return .selection(selection) }
        return .site(focusedPinID, parent: selection)
    }
}

/// The named groups a card's pages fall into, in page order.
enum CardSection: String, CaseIterable {
    case fishing = "Fishing", spot = "Spot", conditions = "Conditions", rules = "Rules"
}

/// One page of the card. The card never scrolls through content: it turns pages.
enum CardPage: Hashable {
    case glance([String], isFirst: Bool)
    case species(String)
    case protectedArea, flow, access, lakeFacts, tides, buoy, weather, rules

    var section: CardSection {
        switch self {
        case .glance, .species: .fishing
        case .protectedArea, .access, .lakeFacts: .spot
        case .flow, .tides, .buoy, .weather: .conditions
        case .rules: .rules
        }
    }

    /// What's biting first, `rowsPerPage` at a time, then a page per species,
    /// then `extras`. Rules and sources is always there, last.
    static func pages(species: [String], rowsPerPage: Int, extras: [CardPage]) -> [CardPage] {
        let size = max(rowsPerPage, 1)
        let glance = stride(from: 0, to: max(species.count, 1), by: size).map { start in
            CardPage.glance(Array(species.dropFirst(start).prefix(size)), isFirst: start == 0)
        }
        return glance + species.map { .species($0) } + extras + [.rules]
    }
}
