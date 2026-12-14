import Foundation

/// The map view's selection: what is open, and which pin inside it is picked.
/// Pure, so the rules for each kind of tap are asserted without a map.
///
/// `focusedPinID` exists only under an area, river or lake selection: a pin
/// selection is already that one pin.
struct SpotlightSelectionState: Equatable {
    var selection: SpotlightSelection?
    var focusedPinID: String?

    /// The pin MapKit should draw as selected.
    var mapPinID: String? {
        if case .pin(let id)? = selection { return id }
        return focusedPinID
    }

    /// A pin tapped inside a lit selection is focused when it is a member and
    /// otherwise takes over the selection ("tapping one switches the selection").
    /// A selection that resolved to nothing lights nothing, so no pin is a member.
    func afterPinTap(_ id: String, spotlight: SpotlightState?) -> SpotlightSelectionState {
        switch selection {
        case .area?, .river?, .lake?:
            if spotlight?.isLit(siteID: id) == true {
                return SpotlightSelectionState(selection: selection, focusedPinID: id)
            }
            return SpotlightSelectionState(selection: .pin(id), focusedPinID: nil)
        case .pin?, nil:
            return SpotlightSelectionState(selection: .pin(id), focusedPinID: nil)
        }
    }

    /// MapKit reporting its own pin selection. A selection goes through the pin
    /// tap rules. A deselect changes nothing: MapKit sends one for every tap on
    /// empty map, and that tap is decided by `MapTapRouting` alone (inside the
    /// lit shape it does nothing, outside it dismisses). Letting the deselect
    /// act too would close a pin selection on a tap the router ignored.
    func afterMapKitPin(_ id: String?, spotlight: SpotlightState?) -> SpotlightSelectionState {
        guard let id else { return self }
        return afterPinTap(id, spotlight: spotlight)
    }

    /// A tap on the map that selected an area or a river.
    func afterSelect(_ selection: SpotlightSelection) -> SpotlightSelectionState {
        SpotlightSelectionState(selection: selection, focusedPinID: nil)
    }

    func afterDismiss() -> SpotlightSelectionState {
        SpotlightSelectionState()
    }
}
