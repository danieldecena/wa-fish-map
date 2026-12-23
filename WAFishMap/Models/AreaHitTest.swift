import Foundation

/// Which marine area a tap landed in. Containment only, with no shore snap
/// (`MarineArea.matching` snaps): a pier belongs to the water beside it, but a
/// tap on land is not a tap on water.
enum AreaHitTest {
    /// The first area that contains `point`, as `matching` does when two areas
    /// overlap. A hole in an area is not a hit.
    static func area(at point: LonLat, in areas: [MarineArea]) -> MarineArea? {
        areas.first { $0.contains(point) }
    }
}

/// What a tap on empty map does. The gesture handler converts the touch to a
/// coordinate and a metre tolerance, then asks here; a pin or cluster under the
/// finger never reaches this, because MapKit owns that tap.
enum MapTapOutcome: Equatable {
    case ignore
    case dismiss
    case select(SpotlightSelection)
}

enum MapTapRouting {
    static func outcome(at point: LonLat, toleranceMeters: Double, spotlight: SpotlightState?,
                        showRivers: Bool, rivers: [River], areas: [MarineArea]) -> MapTapOutcome {
        if let spotlight {
            return isInside(spotlight.shape, point, toleranceMeters: toleranceMeters) ? .ignore : .dismiss
        }
        if showRivers, let river = River.nearest(to: point, within: toleranceMeters, in: rivers) {
            return .select(.river(river.id))
        }
        if let area = AreaHitTest.area(at: point, in: areas) {
            return .select(.area(area.id))
        }
        return .ignore
    }

    /// Rings test the outer boundaries only, because that is what the shape
    /// carries. A river is a line, so it gets the finger tolerance a river tap
    /// always had.
    static func isInside(_ shape: LitShape, _ point: LonLat, toleranceMeters: Double) -> Bool {
        switch shape {
        case .rings(let rings):
            return rings.contains { LonLat.polygon($0, contains: point) }
        case .line(let lines):
            return lines.contains { line in
                zip(line, line.dropFirst()).contains {
                    LonLat.distanceMeters(from: point, toSegment: $0, $1) <= toleranceMeters
                }
            }
        case .circle(let center, let radiusMeters):
            return LonLat.distanceMeters(from: point, toSegment: center, center) <= radiusMeters
        }
    }
}
