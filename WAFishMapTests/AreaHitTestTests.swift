import Foundation
import Testing
@testable import WAFishMap

struct AreaHitTestTests {
    private static func square(_ name: String, lon: Double, lat: Double, size: Double = 0.1) -> MarineArea {
        MarineArea(areaName: name, areaTitle: name, wac: "", coordinates: [
            LonLat(longitude: lon, latitude: lat),
            LonLat(longitude: lon + size, latitude: lat),
            LonLat(longitude: lon + size, latitude: lat + size),
            LonLat(longitude: lon, latitude: lat + size)
        ])
    }

    private static func point(_ lon: Double, _ lat: Double) -> LonLat {
        LonLat(longitude: lon, latitude: lat)
    }

    // MARK: AreaHitTest

    @Test func aPointInsideAnAreaReturnsIt() {
        let areas = [Self.square("10", lon: -122.5, lat: 47.5)]
        #expect(AreaHitTest.area(at: Self.point(-122.45, 47.55), in: areas)?.id == "10")
    }

    @Test func aPointOnLandOutsideEveryAreaReturnsNil() {
        let areas = [Self.square("10", lon: -122.5, lat: 47.5)]
        #expect(AreaHitTest.area(at: Self.point(-121.0, 47.55), in: areas) == nil)
    }

    /// Unlike `MarineArea.matching`, a point 50 m off an edge is not water: a
    /// pier snaps to the shore, a tap on the beach does not.
    @Test func aPointJustOutsideAnEdgeDoesNotSnapToTheArea() {
        let areas = [Self.square("10", lon: -122.5, lat: 47.5)]
        let justWest = Self.point(-122.5 - 50 / (111_320 * cos(47.55 * .pi / 180)), 47.55)
        #expect(MarineArea.matching(justWest, in: areas)?.id == "10")
        #expect(AreaHitTest.area(at: justWest, in: areas) == nil)
    }

    /// Where two areas overlap the first in the list wins, which is what
    /// `MarineArea.matching` does for containment.
    @Test func overlappingAreasReturnTheFirstInTheList() {
        let first = Self.square("first", lon: -122.5, lat: 47.5)
        let second = Self.square("second", lon: -122.46, lat: 47.5)
        let overlap = Self.point(-122.44, 47.55)
        #expect(AreaHitTest.area(at: overlap, in: [first, second])?.id == "first")
        #expect(AreaHitTest.area(at: overlap, in: [second, first])?.id == "second")
    }

    /// An island or inlet cut out of an area is not water in that area.
    @Test func theHoleOfAnAreaIsNotAHit() {
        let outer = [Self.point(-122.6, 47.4), Self.point(-122.4, 47.4),
                     Self.point(-122.4, 47.6), Self.point(-122.6, 47.6)]
        let hole = [Self.point(-122.52, 47.48), Self.point(-122.48, 47.48),
                    Self.point(-122.48, 47.52), Self.point(-122.52, 47.52)]
        let area = MarineArea(areaName: "ring", areaTitle: "ring", wac: "", rings: [outer, hole])
        #expect(area.ringGroups.first?.holes.count == 1)
        #expect(AreaHitTest.area(at: Self.point(-122.5, 47.5), in: [area]) == nil)
        #expect(AreaHitTest.area(at: Self.point(-122.55, 47.45), in: [area])?.id == "ring")
    }

    // MARK: MapTapRouting, selection closed

    private static let area10 = square("10", lon: -122.5, lat: 47.5)
    /// Runs corner to corner of `area10`, so its midpoint is inside the area.
    private static let skagit = River(name: "Skagit River", streamOrder: 6, lengthKm: 40, lines: [[
        LonLat(longitude: -122.5, latitude: 47.5), LonLat(longitude: -122.4, latitude: 47.6)
    ]])
    private static let onTheRiver = point(-122.45, 47.55)
    private static let tolerance = 100.0

    private static func route(
        _ at: LonLat, spotlight: SpotlightState? = nil, showRivers: Bool = true,
        rivers: [River] = [skagit], areas: [MarineArea] = [area10]
    ) -> MapTapOutcome {
        MapTapRouting.outcome(at: at, toleranceMeters: tolerance, spotlight: spotlight,
                              showRivers: showRivers, rivers: rivers, areas: areas)
    }

    @Test func aRiverAndAnAreaUnderTheSamePointSelectTheRiver() {
        #expect(Self.route(Self.onTheRiver) == .select(.river("Skagit River")))
    }

    @Test func withRiversOffTheSamePointSelectsTheArea() {
        #expect(Self.route(Self.onTheRiver, showRivers: false) == .select(.area("10")))
    }

    @Test func aTapBeyondTheRiverToleranceFallsThroughToTheArea() {
        let offRiver = Self.point(-122.46, 47.55)
        #expect(Self.route(offRiver) == .select(.area("10")))
    }

    @Test func aTapOnLandWithNoRiverNearbySelectsNothing() {
        #expect(Self.route(Self.point(-121.0, 47.55)) == .ignore)
    }

    // MARK: MapTapRouting, selection open

    private static func lit(_ shape: LitShape) -> SpotlightState {
        SpotlightState(shape: shape, memberIDs: [])
    }

    @Test func aTapInsideTheLitRingsDoesNothing() {
        let state = Self.lit(.rings(Self.area10.ringGroups.map(\.outer)))
        #expect(Self.route(Self.point(-122.46, 47.55), spotlight: state) == .ignore)
    }

    @Test func aTapOutsideTheLitRingsDismisses() {
        let state = Self.lit(.rings(Self.area10.ringGroups.map(\.outer)))
        #expect(Self.route(Self.point(-121.0, 47.55), spotlight: state) == .dismiss)
    }

    /// With a selection open a river tap must not open a second selection: the
    /// first tap off the lit shape closes the first one.
    @Test func withASelectionOpenARiverOutsideTheLitShapeStillOnlyDismisses() {
        let state = Self.lit(.circle(center: Self.point(-122.0, 47.0), radiusMeters: 500))
        #expect(Self.route(Self.onTheRiver, spotlight: state) == .dismiss)
    }

    @Test func aTapWithinFingerToleranceOfTheLitRiverDoesNothing() {
        let state = Self.lit(.line(Self.skagit.lines))
        let nearby = Self.point(-122.45 + 60 / (111_320 * cos(47.55 * .pi / 180)), 47.55)
        #expect(Self.route(nearby, spotlight: state) == .ignore)
    }

    @Test func aTapBeyondFingerToleranceOfTheLitRiverDismisses() {
        let state = Self.lit(.line(Self.skagit.lines))
        let away = Self.point(-122.45 + 1_000 / (111_320 * cos(47.55 * .pi / 180)), 47.55)
        #expect(Self.route(away, spotlight: state) == .dismiss)
    }

    @Test func aTapInsideTheLitCircleDoesNothingAndOutsideDismisses() {
        let center = Self.point(-122.45, 47.55)
        let state = Self.lit(.circle(center: center, radiusMeters: 500))
        let inside = Self.point(-122.45, 47.55 + 300 / 111_320)
        let outside = Self.point(-122.45, 47.55 + 700 / 111_320)
        #expect(Self.route(inside, spotlight: state) == .ignore)
        #expect(Self.route(outside, spotlight: state) == .dismiss)
    }
}
