import Foundation
import Testing
@testable import WAFishMap

struct SpotlightSelectionTests {
    private static let pinRadius = 120.0

    /// Metres between two points, by the same flat projection the model uses.
    private static func metres(_ a: LonLat, _ b: LonLat) -> Double {
        LonLat.distanceMeters(from: a, toSegment: b, b)
    }

    private static func site(_ id: String, _ lon: Double, _ lat: Double, lakeID: String? = nil) -> SpotlightSite {
        SpotlightSite(id: id, coordinate: LonLat(longitude: lon, latitude: lat), lakeID: lakeID)
    }

    private static func resolve(
        _ selection: SpotlightSelection,
        areas: [MarineArea] = [], rivers: [River] = [], lakes: [Lake] = [], sites: [SpotlightSite] = []
    ) -> SpotlightState? {
        SpotlightModel.resolve(selection, areas: areas, rivers: rivers, lakes: lakes,
                               sites: sites, pinRadiusMeters: pinRadius)
    }

    // MARK: Area

    /// A 0.02-degree square (about 1.5 km by 2.2 km); its east edge is at lon -122.49.
    private static let square = MarineArea(
        areaName: "T", areaTitle: "Test", wac: "",
        coordinates: [
            LonLat(longitude: -122.51, latitude: 47.49),
            LonLat(longitude: -122.49, latitude: 47.49),
            LonLat(longitude: -122.49, latitude: 47.51),
            LonLat(longitude: -122.51, latitude: 47.51),
        ]
    )

    // A pier recorded at the landward end is just outside the polygon; 100 m
    // is snapped to the area, 200 m is not. East of the edge, 1 m of longitude
    // at this latitude is 1 / (111320 * cos(47.5 deg)) degrees.
    private static let degreesPerMetre = 1 / (LonLat.metresPerDegree * cos(47.5 * .pi / 180))

    @Test func anAreaLightsItsSitesAndTheShoreSnapMatchesMarineArea() throws {
        let inside = Self.site("inside", -122.50, 47.50)
        let snapped = Self.site("snapped", -122.49 + 100 * Self.degreesPerMetre, 47.50)
        let beyond = Self.site("beyond", -122.49 + 200 * Self.degreesPerMetre, 47.50)
        let sites = [inside, snapped, beyond]

        let state = try #require(Self.resolve(.area("T"), areas: [Self.square], sites: sites))
        #expect(state.memberIDs == ["inside", "snapped"])
        #expect(state.memberIDs == Set(sites.filter {
            MarineArea.matching($0.coordinate, in: [Self.square])?.id == "T"
        }.map(\.id)))
        #expect(state.isLit(siteID: "snapped"))
        #expect(!state.isLit(siteID: "beyond"))
    }

    @Test func aSiteBelongsToTheAreaMarineAreaMatchesNotEveryNearbyArea() throws {
        let neighbour = MarineArea(
            areaName: "N", areaTitle: "Neighbour", wac: "",
            coordinates: [
                LonLat(longitude: -122.49, latitude: 47.49),
                LonLat(longitude: -122.47, latitude: 47.49),
                LonLat(longitude: -122.47, latitude: 47.51),
                LonLat(longitude: -122.49, latitude: 47.51),
            ]
        )
        let inNeighbour = Self.site("n", -122.48, 47.50)
        let state = try #require(Self.resolve(.area("T"), areas: [Self.square, neighbour], sites: [inNeighbour]))
        #expect(state.memberIDs.isEmpty)
    }

    @Test func anAreaShapeIsItsOuterRingsWithoutItsHoles() throws {
        let outer = [LonLat(longitude: -10, latitude: -10), LonLat(longitude: 10, latitude: -10),
                     LonLat(longitude: 10, latitude: 10), LonLat(longitude: -10, latitude: 10)]
        let hole = [LonLat(longitude: -2, latitude: -2), LonLat(longitude: 2, latitude: -2),
                    LonLat(longitude: 2, latitude: 2), LonLat(longitude: -2, latitude: 2)]
        let island = [LonLat(longitude: 20, latitude: 20), LonLat(longitude: 22, latitude: 20),
                      LonLat(longitude: 22, latitude: 22), LonLat(longitude: 20, latitude: 22)]
        let area = MarineArea(areaName: "H", areaTitle: "Holed", wac: "", rings: [outer, hole, island])

        let state = try #require(Self.resolve(.area("H"), areas: [area]))
        #expect(state.shape == .rings([outer, island]))
    }

    // MARK: River

    private static let reach = River(
        name: "Test River", streamOrder: 4, lengthKm: 1,
        lines: [[LonLat(longitude: -122.000, latitude: 47.5000),
                 LonLat(longitude: -121.990, latitude: 47.5000)]]
    )

    @Test func aRiverLightsSitesWithin150MetresOfItsLine() throws {
        // About 55 m north of the line, then about 1 km north (the control).
        let ramp = Self.site("ramp", -121.995, 47.5005)
        let far = Self.site("far", -121.995, 47.509)

        let state = try #require(Self.resolve(.river("Test River"), rivers: [Self.reach], sites: [ramp, far]))
        #expect(state.memberIDs == ["ramp"])
        #expect(state.shape == .line(Self.reach.lines))
    }

    @Test func aCreekCanBeSelectedEvenThoughItResolvesNoWaterbody() throws {
        let creek = River(
            name: "Rock Creek", streamOrder: 3, lengthKm: 1,
            lines: [[LonLat(longitude: -122.000, latitude: 47.5000),
                     LonLat(longitude: -121.990, latitude: 47.5000)]],
            id: "Rock Creek@-122.000,47.500", kind: .creek
        )
        #expect(!creek.resolvesWaterbody)
        let pier = Self.site("pier", -121.995, 47.5005)

        let state = try #require(Self.resolve(.river(creek.id), rivers: [creek], sites: [pier]))
        #expect(state.memberIDs == ["pier"])
    }

    /// River.nearest gives a confluence site to the nearer river only; a
    /// spotlight on the farther river must still light it.
    @Test func aSiteBetweenTwoRiversIsLitByBoth() throws {
        let other = River(
            name: "Other River", streamOrder: 3, lengthKm: 1,
            lines: [[LonLat(longitude: -122.000, latitude: 47.5015),
                     LonLat(longitude: -121.990, latitude: 47.5015)]]
        )
        // About 55 m from Test River and 110 m from Other River.
        let between = Self.site("between", -121.995, 47.5005)
        #expect(River.nearest(to: between.coordinate, within: 150, in: [Self.reach, other])?.id == "Test River")

        let nearer = try #require(Self.resolve(.river("Test River"), rivers: [Self.reach, other], sites: [between]))
        let farther = try #require(Self.resolve(.river("Other River"), rivers: [Self.reach, other], sites: [between]))
        #expect(nearer.isLit(siteID: "between"))
        #expect(farther.isLit(siteID: "between"))
    }

    // MARK: Lake

    private static func lake(acres: Double?) -> Lake {
        LakeTests.lake("Test Lake", -122.0, 47.5, acres: acres)
    }

    @Test func aLakeCircleIsAtLeastItsAreaAndEnclosesEveryMember() throws {
        let lake = Self.lake(acres: 100)
        let radius = try #require(lake.radiusMeters)
        let centre = lake.coordinate
        // The ramp sits 600 m east, past the area-equivalent radius (about 359 m).
        let ramp = Self.site("ramp", -122.0 + 600 * Self.degreesPerMetre, 47.5, lakeID: lake.id)
        let dock = Self.site("dock", -122.0, 47.5 - 100 / LonLat.metresPerDegree, lakeID: lake.id)
        let stranger = Self.site("stranger", -122.0, 47.5, lakeID: "Other Lake|-122.0|47.5")
        let unlinked = Self.site("unlinked", -122.0, 47.5)

        let state = try #require(Self.resolve(.lake(lake.id), lakes: [lake], sites: [ramp, dock, stranger, unlinked]))
        #expect(state.memberIDs == ["ramp", "dock"])
        guard case .circle(let center, let circleRadius) = state.shape else {
            Issue.record("expected a circle, got \(state.shape)")
            return
        }
        #expect(center == centre)
        #expect(circleRadius >= radius)
        for member in [ramp, dock] {
            #expect(Self.metres(center, member.coordinate) <= circleRadius)
        }
        #expect(circleRadius >= Self.metres(centre, ramp.coordinate))
    }

    @Test func aLakeCircleHoldsTheFarthestMemberStrictlyInside() throws {
        let lake = Self.lake(acres: 100)
        // Past the area-equivalent radius, so the member decides the size: the
        // marker is a few dozen points wide and must not sit on the edge.
        let ramp = Self.site("ramp", -122.0 + 600 * Self.degreesPerMetre, 47.5, lakeID: lake.id)

        let state = try #require(Self.resolve(.lake(lake.id), lakes: [lake], sites: [ramp]))
        guard case .circle(let center, let radius) = state.shape else {
            Issue.record("expected a circle, got \(state.shape)")
            return
        }
        let distance = Self.metres(center, ramp.coordinate)
        #expect(distance < radius)
        #expect(radius >= distance * SpotlightModel.lakeMemberClearance)
    }

    @Test func aLakeWithNoAcresStillGetsACircleFromItsMembers() throws {
        let lake = Self.lake(acres: nil)
        let ramp = Self.site("ramp", -122.0 + 300 * Self.degreesPerMetre, 47.5, lakeID: lake.id)

        let state = try #require(Self.resolve(.lake(lake.id), lakes: [lake], sites: [ramp]))
        guard case .circle(let center, let radius) = state.shape else {
            Issue.record("expected a circle, got \(state.shape)")
            return
        }
        #expect(center == lake.coordinate)
        #expect(radius >= Self.metres(center, ramp.coordinate))
        #expect(radius > 0)
    }

    @Test func aLakeWithNoAcresAndNoMembersFallsBackToThePinRadius() throws {
        let state = try #require(Self.resolve(.lake(Self.lake(acres: nil).id), lakes: [Self.lake(acres: nil)]))
        #expect(state.memberIDs.isEmpty)
        #expect(state.shape == .circle(center: Self.lake(acres: nil).coordinate, radiusMeters: Self.pinRadius))
    }

    // MARK: Pin

    @Test func aPinIsItsOwnOnlyMemberWithASmallClearCircle() throws {
        let pier = Self.site("pier", -122.50, 47.50)
        let neighbour = Self.site("neighbour", -122.5001, 47.5001)

        let state = try #require(Self.resolve(.pin("pier"), sites: [pier, neighbour]))
        #expect(state.memberIDs == ["pier"])
        #expect(state.shape == .circle(center: pier.coordinate, radiusMeters: Self.pinRadius))
        #expect(state.isLit(siteID: "pier"))
        #expect(!state.isLit(siteID: "neighbour"))
    }

    @Test func aPinsClearCircleIsAFixedNumberOfPointsAtTheCurrentZoom() {
        let near = SpotlightModel.pinRadiusMeters(metersPerPoint: 2)
        let far = SpotlightModel.pinRadiusMeters(metersPerPoint: 200)
        #expect(near == 2 * SpotlightModel.pinClearRadiusPoints)
        #expect(far == 200 * SpotlightModel.pinClearRadiusPoints)
        #expect(far > near)
    }

    @Test func aPinsClearCircleFallsBackBeforeTheMapHasReportedItsScale() {
        #expect(SpotlightModel.pinRadiusMeters(metersPerPoint: nil) == SpotlightModel.fallbackPinRadiusMeters)
        #expect(SpotlightModel.pinRadiusMeters(metersPerPoint: 0) == SpotlightModel.fallbackPinRadiusMeters)
    }

    // MARK: Unknown ids

    @Test func anUnknownIdResolvesToNil() {
        let sites = [Self.site("pier", -122.50, 47.50)]
        let lake = Self.lake(acres: 100)
        #expect(Self.resolve(.area("nope"), areas: [Self.square], sites: sites) == nil)
        #expect(Self.resolve(.river("nope"), rivers: [Self.reach], sites: sites) == nil)
        #expect(Self.resolve(.lake("nope"), lakes: [lake], sites: sites) == nil)
        #expect(Self.resolve(.pin("nope"), sites: sites) == nil)
    }

    // MARK: ring

    @Test func ringHasTheRequestedPointsAllAtTheRadius() {
        let centre = LonLat(longitude: -122.3, latitude: 47.6)
        let ring = SpotlightModel.ring(center: centre, radiusMeters: 2_000, segments: 36)
        #expect(ring.count == 36)
        for point in ring {
            #expect(abs(Self.metres(centre, point) - 2_000) < 10)
        }
        #expect(Set(ring).count == 36)
    }

    // MARK: Cluster lighting

    @Test func aClusterIsLitWhenAnyMemberIsLit() throws {
        let state = try #require(Self.resolve(.pin("a"), sites: [Self.site("a", -122.5, 47.5)]))
        #expect(state.isLit(clusterMemberIDs: ["x", "a", "y"]))
        #expect(!state.isLit(clusterMemberIDs: ["x", "y"]))
        #expect(!state.isLit(clusterMemberIDs: []))
    }
}
