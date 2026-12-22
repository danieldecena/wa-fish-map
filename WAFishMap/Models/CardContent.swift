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

/// One page of the card. The card never scrolls through content: it turns pages.
enum CardPage: Hashable {
    case glance([String], isFirst: Bool)
    case species(String)
    case protectedArea, flow, access, directions, lakeFacts, daylight, tides, buoy, weather, key, rules

    /// What's biting first, `rowsPerPage` at a time, then a page per species,
    /// then `extras`. The colour key and Rules and sources are always there,
    /// rules last.
    static func pages(species: [String], rowsPerPage: Int, extras: [CardPage]) -> [CardPage] {
        let size = max(rowsPerPage, 1)
        let glance = stride(from: 0, to: max(species.count, 1), by: size).map { start in
            CardPage.glance(Array(species.dropFirst(start).prefix(size)), isFirst: start == 0)
        }
        return glance + species.map { .species($0) } + extras + [.key, .rules]
    }
}
