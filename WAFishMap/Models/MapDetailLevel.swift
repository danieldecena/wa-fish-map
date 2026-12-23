import Foundation

/// What the map draws at a given camera distance.
///
/// MapKit's `clusteringIdentifier` declutters badges that collide, but it has no
/// notion of a badge being *unreadable*: pulled back to a continental view the
/// 477 access sites collapse into a solid mass of pins whose "+N more" labels
/// overlap each other, and the map says less than an empty one would. Past that
/// distance the density overlay carries the state-wide picture instead, which is
/// what it was built for. While the overlay is switched off (`MapLayers`) there is
/// nothing to hand over to, so the pins stay.
///
/// Extracted as a pure predicate rather than an inline comparison so it can be
/// asserted directly — the same reason `Coordinator.isCameraMove(_:)` exists.
enum MapDetailLevel {
    /// Where individual pins stop being legible. Matches the distance at which
    /// `heatCellDegrees` switches to its coarsest bucket, so pins hand over to
    /// the overlay at exactly the point the overlay starts painting broadly.
    static let pinMaxDistance: Double = 400_000

    static func showsPins(atCameraDistance distance: Double,
                          heatEnabled: Bool = MapLayers.heatEnabled) -> Bool {
        !heatEnabled || distance < pinMaxDistance
    }

    /// The overlay is forced on wherever it replaces the pins, so pulling back
    /// never yields a blank map. The user's own toggle still wins everywhere else.
    /// `enabled` is the app-wide switch: off hides it at every distance,
    /// including the forced-on far view.
    static func showsHeat(userEnabled: Bool, atCameraDistance distance: Double,
                          enabled: Bool = MapLayers.heatEnabled) -> Bool {
        enabled && (userEnabled || !showsPins(atCameraDistance: distance, heatEnabled: enabled))
    }
}
