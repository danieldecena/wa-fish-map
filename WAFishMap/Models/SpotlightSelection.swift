import Foundation

enum SpotlightSelection: Equatable {
    case area(MarineArea.ID), river(River.ID), lake(Lake.ID), pin(String)
}

struct SpotlightSite: Equatable {
    let id: String
    let coordinate: LonLat
    let lakeID: Lake.ID?
}

enum LitShape: Equatable {
    /// An area: outer rings, cut out of the dim.
    case rings([[LonLat]])
    /// A river: no hole, redrawn above the dim.
    case line([[LonLat]])
    /// A lake; also a pin's small clear circle.
    case circle(center: LonLat, radiusMeters: Double)
}

struct SpotlightState: Equatable {
    let shape: LitShape
    let memberIDs: Set<String>
    /// What was tapped. The camera moves when this changes, not when a zoom
    /// resizes a pin's circle.
    var selection: SpotlightSelection? = nil

    func isLit(siteID: String) -> Bool {
        memberIDs.contains(siteID)
    }

    /// A cluster annotation stays lit while any site inside it is.
    func isLit(clusterMemberIDs: [String]) -> Bool {
        clusterMemberIDs.contains(where: memberIDs.contains)
    }
}

/// What a tap lights, as pure data: the shape to cut out of the dim and the
/// sites that stay bright. Views and overlays only draw what this returns.
enum SpotlightModel {
    static func resolve(_ s: SpotlightSelection, areas: [MarineArea], rivers: [River], lakes: [Lake],
                        sites: [SpotlightSite], pinRadiusMeters: Double) -> SpotlightState? {
        switch s {
        case .area(let id):
            guard let area = areas.first(where: { $0.id == id }) else { return nil }
            // Same matching as the rating index, so a pier snapped to the
            // shoreline by 100 m is lit and one 200 m off is not.
            let members = sites.filter { MarineArea.matching($0.coordinate, in: areas)?.id == area.id }
            return SpotlightState(shape: .rings(area.ringGroups.map(\.outer)), memberIDs: Set(members.map(\.id)))

        case .river(let id):
            guard let river = rivers.first(where: { $0.id == id }) else { return nil }
            // Distance to this river alone, not River.nearest over all rivers:
            // a ramp between two rivers belongs to the one the user selected.
            let members = sites.filter {
                River.nearest(to: $0.coordinate, within: River.waterbodyMatchMeters, in: [river]) != nil
            }
            return SpotlightState(shape: .line(river.lines), memberIDs: Set(members.map(\.id)))

        case .lake(let id):
            guard let lake = lakes.first(where: { $0.id == id }) else { return nil }
            let members = sites.filter { $0.lakeID == lake.id }
            let farthest = members.map { metres(lake.coordinate, $0.coordinate) }.max() ?? 0
            // WDFW gives a lake as a point, so a ramp on a long lake can sit
            // past the area-equivalent radius; grow the circle to hold it, with
            // room so the farthest marker is inside the clear area and not
            // centred on its edge. With neither acreage nor members there is
            // nothing to size by.
            let radius = max(lake.radiusMeters ?? 0, farthest * lakeMemberClearance)
            return SpotlightState(
                shape: .circle(center: lake.coordinate, radiusMeters: radius > 0 ? radius : pinRadiusMeters),
                memberIDs: Set(members.map(\.id)))

        case .pin(let id):
            guard let site = sites.first(where: { $0.id == id }) else { return nil }
            return SpotlightState(shape: .circle(center: site.coordinate, radiusMeters: pinRadiusMeters),
                                  memberIDs: [site.id])
        }
    }

    /// How much larger than its farthest member a lake's circle grows.
    static let lakeMemberClearance = 1.25

    /// A pin's clear circle is a size on screen, not on the ground: a metre
    /// radius is a speck statewide and swallows the basin up close.
    static let pinClearRadiusPoints = 40.0

    /// Used until the map has reported its scale; the circle is redrawn once it has.
    static let fallbackPinRadiusMeters = 120.0

    static func pinRadiusMeters(metersPerPoint: Double?) -> Double {
        guard let metersPerPoint, metersPerPoint > 0 else { return fallbackPinRadiusMeters }
        return metersPerPoint * pinClearRadiusPoints
    }

    /// `segments` points on a circle, for drawing a circle as a polygon. Flat
    /// projection like `River` and `MarineArea`; the error is far below a pixel
    /// at lake scale.
    static func ring(center: LonLat, radiusMeters: Double, segments: Int) -> [LonLat] {
        let lonScale = cos(center.latitude * .pi / 180)
        return (0..<segments).map { index in
            let angle = 2 * Double.pi * Double(index) / Double(segments)
            return LonLat(
                longitude: center.longitude + radiusMeters * sin(angle) / (LonLat.metresPerDegree * lonScale),
                latitude: center.latitude + radiusMeters * cos(angle) / LonLat.metresPerDegree)
        }
    }

    private static func metres(_ a: LonLat, _ b: LonLat) -> Double {
        LonLat.distanceMeters(from: a, toSegment: b, b)
    }
}
