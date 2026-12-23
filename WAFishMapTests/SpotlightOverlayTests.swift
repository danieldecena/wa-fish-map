import MapKit
import Testing
@testable import WAFishMap

@MainActor
struct SpotlightOverlayTests {
    // MARK: Style

    @Test func theDimIsTheMockupStrengthInEachAppearance() {
        #expect(SpotlightStyle.dimAlpha(dark: true, increasedContrast: false) == 0.58)
        #expect(SpotlightStyle.dimAlpha(dark: false, increasedContrast: false) == 0.40)
    }

    @Test func increaseContrastIsNeverWeakerThanTheDefault() {
        for dark in [true, false] {
            let normal = SpotlightStyle.dimAlpha(dark: dark, increasedContrast: false)
            let strong = SpotlightStyle.dimAlpha(dark: dark, increasedContrast: true)
            #expect(strong > normal)
            #expect(strong <= 1)
        }
        let thin = SpotlightStyle.outlineWidth(increasedContrast: false)
        let thick = SpotlightStyle.outlineWidth(increasedContrast: true)
        #expect(thin == 1.5)
        #expect(thick > thin)
    }

    // MARK: Geometry

    private static let square: [LonLat] = [
        LonLat(longitude: -122.51, latitude: 47.49), LonLat(longitude: -122.49, latitude: 47.49),
        LonLat(longitude: -122.49, latitude: 47.51), LonLat(longitude: -122.51, latitude: 47.51),
    ]
    private static let island: [LonLat] = [
        LonLat(longitude: -122.40, latitude: 47.49), LonLat(longitude: -122.39, latitude: 47.49),
        LonLat(longitude: -122.39, latitude: 47.50), LonLat(longitude: -122.40, latitude: 47.50),
    ]

    private static func count<T: MKOverlay>(_ type: T.Type, in overlays: [MKOverlay]) -> Int {
        overlays.filter { $0 is T }.count
    }

    @Test func anAreaCutsEveryOuterRingOutOfTheDimAndOutlinesEachOnce() throws {
        let state = SpotlightState(shape: .rings([Self.square, Self.island]), memberIDs: [])
        let overlays = SpotlightOverlays.overlays(for: state)

        let dim = try #require(overlays.first as? SpotlightDimPolygon)
        #expect(dim.interiorPolygons?.count == 2)
        // The dim covers the whole world, so no part of the map escapes it.
        #expect(dim.boundingMapRect.size.width == MKMapRect.world.size.width)

        let outlines = overlays.compactMap { $0 as? SpotlightOutlinePolygon }
        #expect(outlines.count == 6)
        #expect(Set(outlines.map(\.layer)) == [.glow, .casing, .line])
        // Glow under casing under line, so the white line is never covered.
        #expect(outlines.map(\.layer) == [.glow, .glow, .casing, .casing, .line, .line])
    }

    @Test func aRiverHasNoHoleAndItsLineSitsAboveTheDim() throws {
        let line = [LonLat(longitude: -122.0, latitude: 47.5), LonLat(longitude: -121.9, latitude: 47.6)]
        let state = SpotlightState(shape: .line([line]), memberIDs: [])
        let overlays = SpotlightOverlays.overlays(for: state)

        let dim = try #require(overlays.first as? SpotlightDimPolygon)
        #expect(dim.interiorPolygons == nil)
        let lines = overlays.compactMap { $0 as? SpotlightLine }
        #expect(lines.map(\.isCasing) == [true, false])
        #expect(Self.count(SpotlightOutlinePolygon.self, in: overlays) == 0)
    }

    @Test func aCircleIsASixtyFourSegmentHoleWithAnOutline() throws {
        let centre = LonLat(longitude: -122.0, latitude: 47.5)
        let state = SpotlightState(shape: .circle(center: centre, radiusMeters: 500), memberIDs: [])
        let overlays = SpotlightOverlays.overlays(for: state)

        let dim = try #require(overlays.first as? SpotlightDimPolygon)
        let hole = try #require(dim.interiorPolygons?.first)
        #expect(dim.interiorPolygons?.count == 1)
        #expect(hole.pointCount == 64)
        #expect(Self.count(SpotlightOutlinePolygon.self, in: overlays) == 3)
    }

    @Test func aDegenerateRingIsLeftOutRatherThanDrawnAsASliver() throws {
        let sliver = [LonLat(longitude: -122.0, latitude: 47.5), LonLat(longitude: -122.1, latitude: 47.5)]
        let state = SpotlightState(shape: .rings([sliver, Self.square]), memberIDs: [])
        let dim = try #require(SpotlightOverlays.overlays(for: state).first as? SpotlightDimPolygon)
        #expect(dim.interiorPolygons?.count == 1)
    }

    @Test func anIslandHoleInALitAreaIsDrawnLitAndTheTapTestCountsItInside() throws {
        let island: [LonLat] = [
            LonLat(longitude: -122.505, latitude: 47.495), LonLat(longitude: -122.495, latitude: 47.495),
            LonLat(longitude: -122.495, latitude: 47.505), LonLat(longitude: -122.505, latitude: 47.505),
        ]
        let area = MarineArea(areaName: "T", areaTitle: "Test", wac: "", rings: [Self.square, island])
        #expect(area.ringGroups.count == 1 && area.ringGroups[0].holes.count == 1)
        let state = try #require(SpotlightModel.resolve(
            .area("T"), areas: [area], rivers: [], lakes: [], sites: [], pinRadiusMeters: 100))

        // Only the outer ring is cut from the dim, so the island is not dimmed...
        let dim = try #require(SpotlightOverlays.overlays(for: state).first as? SpotlightDimPolygon)
        #expect(dim.interiorPolygons?.count == 1)
        // ...and a tap on it is inside the lit shape, as drawn.
        let onIsland = LonLat(longitude: -122.50, latitude: 47.50)
        #expect(MapTapRouting.isInside(state.shape, onIsland, toleranceMeters: 0))
        // A point past the outer ring is dimmed and dismisses.
        let outside = LonLat(longitude: -122.40, latitude: 47.50)
        #expect(!MapTapRouting.isInside(state.shape, outside, toleranceMeters: 0))
    }

    // MARK: Renderers

    @Test func theGlowOverlayReachesPastTheShapeSoTheGlowIsNotClipped() {
        let state = SpotlightState(shape: .rings([Self.square]), memberIDs: [])
        let outlines = SpotlightOverlays.overlays(for: state).compactMap { $0 as? SpotlightOutlinePolygon }
        let glow = outlines.first { $0.layer == .glow }
        let line = outlines.first { $0.layer == .line }
        #expect(glow != nil && line != nil)
        #expect(glow!.boundingMapRect.size.width > line!.boundingMapRect.size.width)
        #expect(glow!.boundingMapRect.contains(line!.boundingMapRect))
    }

    @Test func theRendererFollowsTheAppearanceItIsGiven() throws {
        let state = SpotlightState(shape: .rings([Self.square]), memberIDs: [])
        let overlays = SpotlightOverlays.overlays(for: state)
        let dim = try #require(overlays.first)

        func fillAlpha(dark: Bool, contrast: Bool) throws -> CGFloat {
            let renderer = try #require(SpotlightOverlays.renderer(for: dim, dark: dark, increasedContrast: contrast)
                as? MKPolygonRenderer)
            return try #require(renderer.fillColor).cgColor.alpha
        }
        #expect(try fillAlpha(dark: true, contrast: false) == 0.58)
        #expect(try fillAlpha(dark: false, contrast: false) == 0.40)
        #expect(try fillAlpha(dark: true, contrast: true) > 0.58)

        let line = try #require(overlays.last)
        let lineRenderer = try #require(SpotlightOverlays.renderer(for: line, dark: false, increasedContrast: true)
            as? MKPolygonRenderer)
        #expect(lineRenderer.lineWidth == SpotlightStyle.outlineWidth(increasedContrast: true))
        #expect(lineRenderer.strokeColor == .white)
    }

    @Test func theOutlineIsWhiteOverADarkCasingAndNeverARatingColour() throws {
        let state = SpotlightState(shape: .rings([Self.square]), memberIDs: [])
        let outlines = SpotlightOverlays.overlays(for: state).compactMap { $0 as? SpotlightOutlinePolygon }
        let casing = try #require(outlines.first { $0.layer == .casing })
        let casingRenderer = try #require(SpotlightOverlays.renderer(for: casing, dark: true, increasedContrast: false)
            as? MKPolygonRenderer)
        var white: CGFloat = 0, alpha: CGFloat = 0
        #expect(casingRenderer.strokeColor?.getWhite(&white, alpha: &alpha) == true)
        #expect(white == 0)
        #expect(casingRenderer.lineWidth > SpotlightStyle.outlineWidth(increasedContrast: false))
    }
}
