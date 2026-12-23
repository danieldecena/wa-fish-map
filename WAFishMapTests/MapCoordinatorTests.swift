import MapKit
import SwiftUI
import Testing
@testable import WAFishMap

/// The `MKMapView` coordinator's own bookkeeping: what it is allowed to do to
/// the camera, and how it stacks its overlays.
@MainActor
struct MapCoordinatorTests {
    private static func area(_ name: String, lon: Double, lat: Double) -> MarineArea {
        MarineArea(areaName: name, areaTitle: name, wac: "", coordinates: [
            LonLat(longitude: lon, latitude: lat),
            LonLat(longitude: lon + 0.1, latitude: lat),
            LonLat(longitude: lon + 0.1, latitude: lat + 0.1),
            LonLat(longitude: lon, latitude: lat + 0.1)
        ])
    }

    private static func site(_ name: String, lon: Double, lat: Double) -> AccessSite {
        AccessSite(facilityName: name, countyName: "King", hasLaunch: true,
                   launchSurface: .gravel, hasRestrooms: false, directions: "",
                   coordinate: LonLat(longitude: lon, latitude: lat))
    }

    private static func representable(
        annotations: [SiteAnnotation] = [],
        fitAnnotations: [SiteAnnotation]? = nil,
        areas: [MarineArea] = [],
        areaColors: [String: Color] = [:],
        protectedAreas: [ProtectedArea] = [],
        heatZones: [HeatZone] = [],
        rivers: [River] = [],
        riverColors: [String: Color] = [:],
        userMovedCamera: Bool = false,
        focusRegion: MKCoordinateRegion? = nil,
        showRivers: Bool? = nil,
        spotlight: SpotlightState? = nil,
        selectedID: Binding<String?> = .constant(nil),
        onSelect: @escaping (SpotlightSelection) -> Void = { _ in },
        onDismissSelection: @escaping () -> Void = {}
    ) -> FishingMapRepresentable {
        FishingMapRepresentable(
            annotations: annotations,
            fitAnnotations: fitAnnotations ?? annotations,
            areas: areas,
            areaColors: areaColors,
            protectedAreas: protectedAreas,
            heatZones: heatZones,
            rivers: rivers,
            riverColors: riverColors,
            showRivers: showRivers ?? !rivers.isEmpty,
            showHeat: !heatZones.isEmpty,
            showAreaLabels: false,
            pointsOfInterest: [],
            selectedID: selectedID,
            cameraDistance: .constant(0),
            cameraCenter: .constant(LonLat(longitude: -122.5, latitude: 47.5)),
            userMovedCamera: .constant(userMovedCamera),
            focusRegion: .constant(focusRegion),
            recenterRequested: .constant(false),
            locationFix: nil,
            spotlight: spotlight,
            onSelect: onSelect,
            onDismissSelection: onDismissSelection
        )
    }

    private static func river(_ name: String, order: Int, lon: Double, lat: Double) -> River {
        River(name: name, streamOrder: order, lengthKm: 40, lines: [[
            LonLat(longitude: lon, latitude: lat),
            LonLat(longitude: lon + 0.2, latitude: lat + 0.2)
        ]])
    }

    /// A representable whose camera flag writes somewhere a test can read back,
    /// rather than into `.constant`. Everything the gesture guard does is a
    /// write, so a constant binding cannot observe it at all.
    private static func representable(
        userMovedCamera: Binding<Bool>
    ) -> FishingMapRepresentable {
        FishingMapRepresentable(
            annotations: [], fitAnnotations: [], areas: [], areaColors: [:], protectedAreas: [],
            heatZones: [], rivers: [], riverColors: [:],
            showRivers: false, showHeat: false, showAreaLabels: false,
            pointsOfInterest: [],
            selectedID: .constant(nil),
            cameraDistance: .constant(0),
            cameraCenter: .constant(LonLat(longitude: -122.5, latitude: 47.5)),
            userMovedCamera: userMovedCamera,
            focusRegion: .constant(nil),
            recenterRequested: .constant(false),
            locationFix: nil
        )
    }

    /// `UIGestureRecognizer.state` is set by UIKit as a real touch progresses,
    /// so a test has to supply it.
    private final class StubGesture: UIGestureRecognizer {
        private var stubbed: UIGestureRecognizer.State
        init(_ state: UIGestureRecognizer.State) {
            stubbed = state
            super.init(target: nil, action: nil)
        }
        override var state: UIGestureRecognizer.State {
            get { stubbed }
            set { stubbed = newValue }
        }
    }

    private static func flagBinding(_ store: FlagBox) -> Binding<Bool> {
        Binding(get: { store.value }, set: { store.value = $0 })
    }

    private final class FlagBox {
        var value = false
    }

    private static let parked = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 47.60, longitude: -122.33),
        span: MKCoordinateSpan(latitudeDelta: 0.5, longitudeDelta: 0.5)
    )

    /// Far from `parked`, so an initial fit that runs is unmistakable.
    private static var farAnnotations: [SiteAnnotation] {
        [SiteAnnotation(site: site("Far", lon: -117.4, lat: 46.0), rating: nil)]
    }

    // MARK: Finding 1 — the initial fit must not clobber a claimed camera

    @Test func theInitialFitRunsWhenNobodyHasClaimedTheCamera() {
        let mapView = MKMapView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        mapView.setRegion(Self.parked, animated: false)
        let coordinator = FishingMapRepresentable.Coordinator(
            Self.representable(annotations: Self.farAnnotations))
        coordinator.syncAnnotations(mapView)
        // Control: without this the two tests below could pass by never fitting.
        #expect(abs(mapView.centerCoordinate.longitude - Self.parked.center.longitude) > 1.0)
    }

    @Test func theInitialFitIsSkippedAfterTheUserMovedTheCamera() {
        let mapView = MKMapView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        mapView.setRegion(Self.parked, animated: false)
        let coordinator = FishingMapRepresentable.Coordinator(
            Self.representable(annotations: Self.farAnnotations, userMovedCamera: true))
        coordinator.syncAnnotations(mapView)
        #expect(abs(mapView.centerCoordinate.longitude - Self.parked.center.longitude) < 0.05)
    }

    /// The camera opens far out, where the detail level hides every pin, so the
    /// drawn annotations stay empty. Fitting to those meant the fit never ran and
    /// the map sat on MapKit's whole-country default whenever no Washington fix
    /// zoomed it in. The fit has to frame the sites whether or not they are drawn,
    /// and must not draw them to do it.
    @Test func theInitialFitFramesTheSitesEvenWhilePinsAreHidden() {
        let mapView = MKMapView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        mapView.setRegion(Self.parked, animated: false)
        let coordinator = FishingMapRepresentable.Coordinator(
            Self.representable(annotations: [], fitAnnotations: Self.farAnnotations))
        coordinator.syncAnnotations(mapView)
        #expect(abs(mapView.centerCoordinate.longitude - Self.parked.center.longitude) > 1.0)
        #expect(!mapView.annotations.contains { $0 is SiteAnnotation })
    }

    /// The real app's order: the first update runs before the WDFW fetch, with
    /// nothing drawn and nothing to fit. The sites then land while pins are still
    /// hidden, so the drawn list is empty both times and its signature does not
    /// change. The fit sat behind that signature check and never ran, leaving the
    /// map on MapKit's continent default whenever no Washington fix arrived.
    @Test func theInitialFitRunsWhenSitesArriveAfterAnEmptyUpdateWithPinsHidden() {
        let mapView = MKMapView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        mapView.setRegion(Self.parked, animated: false)
        let coordinator = FishingMapRepresentable.Coordinator(Self.representable())
        coordinator.syncAnnotations(mapView)
        coordinator.parent = Self.representable(annotations: [], fitAnnotations: Self.farAnnotations)
        coordinator.syncAnnotations(mapView)
        #expect(abs(mapView.centerCoordinate.longitude - Self.parked.center.longitude) > 1.0)
    }

    /// The regression: CoreLocation answers first, the coordinator eases to the
    /// fix, then the WDFW annotations land. The fit must not re-frame statewide.
    @Test func aRecentreThatAlreadyLandedSurvivesTheAnnotationsArriving() {
        let mapView = MKMapView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let withFocus = FishingMapRepresentable.Coordinator(
            Self.representable(focusRegion: Self.parked))
        withFocus.applyFocusRegionIfNeeded(mapView)
        #expect(withFocus.hasAppliedFocusRegion)

        withFocus.parent = Self.representable(annotations: Self.farAnnotations)
        mapView.setRegion(Self.parked, animated: false)
        withFocus.syncAnnotations(mapView)
        #expect(abs(mapView.centerCoordinate.longitude - Self.parked.center.longitude) < 0.05)
    }

    // MARK: Finding 4 — overlay z-order

    @Test func heatSitsAboveTheAreaFillsEvenAfterARecolour() {
        let mapView = MKMapView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let areas = [Self.area("10", lon: -122.5, lat: 47.5)]
        let heat = [HeatZone(id: 1, center: LonLat(longitude: -122.5, latitude: 47.5),
                             cellDegrees: 0.1, intensity: 0.8)]
        let coordinator = FishingMapRepresentable.Coordinator(
            Self.representable(areas: areas, areaColors: ["10": .blue], heatZones: heat))
        coordinator.syncOverlays(mapView)

        // A month scrub recolours the areas and re-adds them.
        coordinator.parent = Self.representable(areas: areas, areaColors: ["10": .red], heatZones: heat)
        coordinator.syncOverlays(mapView)

        #expect(mapView.overlays(in: .aboveRoads).count == 1)
        #expect(mapView.overlays(in: .aboveLabels).count == 1)
        #expect(mapView.overlays(in: .aboveLabels).first is RatedPolygon)
        #expect((mapView.overlays(in: .aboveLabels).first as? RatedPolygon)?.isHeat == true)
    }

    /// Rivers share `.aboveRoads` with the fills and must not disturb the heat
    /// cells a level up. Asserted rather than trusted: order inside a level is
    /// add order, which is exactly what bit the fills when the MPAs arrived.
    @Test func riversDrawOverTheFillsAndUnderTheHeat() {
        let mapView = MKMapView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let areas = [Self.area("10", lon: -122.5, lat: 47.5)]
        let heat = [HeatZone(id: 1, center: LonLat(longitude: -122.5, latitude: 47.5),
                             cellDegrees: 0.1, intensity: 0.8)]
        let rivers = [Self.river("Skagit River", order: 6, lon: -121.8, lat: 48.4)]
        let coordinator = FishingMapRepresentable.Coordinator(
            Self.representable(areas: areas, areaColors: ["10": .blue],
                               heatZones: heat, rivers: rivers))
        coordinator.syncOverlays(mapView)
        coordinator.syncRivers(mapView)

        let low = mapView.overlays(in: .aboveRoads)
        #expect(low.count == 2)
        #expect(low.last is RiverMultiPolyline)
        #expect(mapView.overlays(in: .aboveLabels).count == 1)
        #expect(mapView.overlays(in: .aboveLabels).first is RatedPolygon)
    }

    /// The toggle is what removes them; a stale signature would leave the lines
    /// on the map after the user switched the layer off.
    @Test func turningRiversOffRemovesTheirOverlays() {
        let mapView = MKMapView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let rivers = [Self.river("Skagit River", order: 6, lon: -121.8, lat: 48.4)]
        let coordinator = FishingMapRepresentable.Coordinator(Self.representable(rivers: rivers))
        coordinator.syncRivers(mapView)
        #expect(mapView.overlays(in: .aboveRoads).count == 1)

        coordinator.parent = Self.representable(rivers: [])
        coordinator.syncRivers(mapView)
        #expect(mapView.overlays(in: .aboveRoads).isEmpty)
    }

    /// The overlay *count* is what killed the app, not the geometry. Shipped
    /// 1.0 added one overlay per reach — 18,287 of them — and `addOverlays` held
    /// the main thread past the 10-second scene-update watchdog, so iOS killed
    /// the process with `0x8BADF00D` the moment Rivers was tapped on a real
    /// iPhone (2026-09-17). Grouping by style bounds the count by the number of
    /// distinct styles, which no amount of data can grow.
    ///
    /// Both inputs: 200 reaches must collapse to 2 overlays, and the same call
    /// must still carry every one of those reaches, or "few overlays" would be
    /// satisfied by dropping the rivers on the floor.
    @Test func riversGroupByStyleSoTheOverlayCountCannotFollowTheReachCount() {
        let rated = (0..<100).map { Self.river("Rated \($0)", order: 6, lon: -121.8, lat: 48.0) }
        let unrated = (0..<100).map { Self.river("Unrated \($0)", order: 6, lon: -122.3, lat: 47.2) }
        let colors = Dictionary(uniqueKeysWithValues: rated.map { ($0.id, Color.red) })

        let overlays = FishingMapRepresentable.Coordinator
            .groupedRivers(rated + unrated, colors: colors)
            .compactMap { $0 as? RiverMultiPolyline }

        #expect(overlays.count == 2)
        #expect(overlays.flatMap(\.polylines).count == 200)
        #expect(overlays.contains { $0.color == .red })
        #expect(overlays.contains { $0.color == FishingMapRepresentable.Coordinator.unratedRiverColor })
    }

    /// A river with no gauge reading recedes: same neutral hue, but lighter and
    /// thinner, so the gauged mainstems carry the signal.
    @Test func aRatedRiverTakesItsColourAndAnUnratedOneStaysNeutral() {
        let mapView = MKMapView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let rivers = [Self.river("Skagit River", order: 6, lon: -121.8, lat: 48.4),
                      Self.river("Sauk River", order: 4, lon: -121.5, lat: 48.2)]
        let coordinator = FishingMapRepresentable.Coordinator(
            Self.representable(rivers: rivers, riverColors: ["Skagit River": .red]))
        coordinator.syncRivers(mapView)

        // Rivers group by style, so the two differ by overlay rather than by
        // title: a rated river cannot share one with an unrated one.
        let lines = mapView.overlays(in: .aboveRoads).compactMap { $0 as? RiverMultiPolyline }
        #expect(lines.count == 2)
        let skagit = try? #require(lines.first { $0.color == .red })
        let sauk = try? #require(lines.first {
            $0.color == FishingMapRepresentable.Coordinator.unratedRiverColor
        })
        #expect(skagit?.polylines.count == 1)
        #expect(sauk?.polylines.count == 1)
        // The recessive treatment is a width change too, not just a tint.
        #expect((sauk?.width ?? 0) < (skagit?.width ?? 0))
    }

    /// MPAs load after the marine areas, and within one level MapKit draws in add
    /// order — so the fills have to be lifted back on top.
    @Test func protectedAreasStayUnderTheMarineAreaFills() {
        let mapView = MKMapView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let areas = [Self.area("10", lon: -122.5, lat: 47.5)]
        let coordinator = FishingMapRepresentable.Coordinator(
            Self.representable(areas: areas, areaColors: ["10": .blue]))
        coordinator.syncOverlays(mapView)

        let mpa = ProtectedArea(name: "Golden Gardens", type: "Marine Preserve", wac: "",
                                detailURL: nil, polygon: [
                                    LonLat(longitude: -122.5, latitude: 47.5),
                                    LonLat(longitude: -122.4, latitude: 47.5),
                                    LonLat(longitude: -122.4, latitude: 47.6)
                                ])
        coordinator.parent = Self.representable(areas: areas, areaColors: ["10": .blue],
                                                protectedAreas: [mpa])
        coordinator.syncOverlays(mapView)

        let stack = mapView.overlays(in: .aboveRoads)
        #expect(stack.count == 2)
        #expect(stack.first is ProtectedAreaPolygon)
        #expect(stack.last is RatedPolygon)
    }

    // MARK: The pre-load residual — a gesture has to claim the camera at once

    /// `userGesture` used to defer the flag by a runloop turn. Every reader of
    /// it is synchronous — the `onChange` that eases to a location fix, and the
    /// initial fit — so a fix delivered in the same turn as the gesture read
    /// `false` and yanked a camera the user had just moved. That window is what
    /// "the pre-load residual" actually was, and it is not specific to the load
    /// at all: any fix arriving inside one turn of a touch hit it.
    @Test func aGestureClaimsTheCameraBeforeTheCallReturns() {
        let flag = FlagBox()
        let coordinator = FishingMapRepresentable.Coordinator(
            Self.representable(userMovedCamera: Self.flagBinding(flag)))
        coordinator.userGesture(StubGesture(.began))
        #expect(flag.value, "a reader in this same runloop turn must see the claim")
    }

    /// Discrete recognizers only ever reach `.ended`, so the tap zooms have to
    /// land through the same door as the pan.
    @Test func aTapZoomClaimsTheCameraToo() {
        let flag = FlagBox()
        let coordinator = FishingMapRepresentable.Coordinator(
            Self.representable(userMovedCamera: Self.flagBinding(flag)))
        coordinator.userGesture(StubGesture(.ended))
        #expect(flag.value)
    }

    /// The control. Without it, "claims the camera synchronously" could not be
    /// told from "claims the camera for any recognizer at all" — and a guard
    /// that always fires would suppress the recentre nobody asked to lose.
    @Test func aRecognizerThatIsNotMovingTheCameraClaimsNothing() {
        let flag = FlagBox()
        let coordinator = FishingMapRepresentable.Coordinator(
            Self.representable(userMovedCamera: Self.flagBinding(flag)))
        for state in [UIGestureRecognizer.State.possible, .cancelled, .failed] {
            coordinator.userGesture(StubGesture(state))
            #expect(!flag.value, "\(state) is not a camera move")
        }
    }


    // MARK: Map taps route through one gesture

    private final class TapLog {
        var selections: [SpotlightSelection] = []
        var dismissals = 0
    }

    /// The tap's point on screen for a coordinate, on a map framed around the
    /// fixture area, so the 22 pt tolerance converts at a known zoom.
    private static func tappableMap() -> MKMapView {
        let mapView = MKMapView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        mapView.setRegion(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 47.55, longitude: -122.45),
            span: MKCoordinateSpan(latitudeDelta: 0.4, longitudeDelta: 0.4)), animated: false)
        return mapView
    }

    private static func screenPoint(_ mapView: MKMapView, lon: Double, lat: Double) -> CGPoint {
        mapView.convert(CLLocationCoordinate2D(latitude: lat, longitude: lon), toPointTo: mapView)
    }

    private static func tapCoordinator(
        _ log: TapLog, areas: [MarineArea], rivers: [River], showRivers: Bool, spotlight: SpotlightState? = nil
    ) -> FishingMapRepresentable.Coordinator {
        FishingMapRepresentable.Coordinator(Self.representable(
            areas: areas, rivers: rivers, showRivers: showRivers, spotlight: spotlight,
            onSelect: { log.selections.append($0) },
            onDismissSelection: { log.dismissals += 1 }))
    }

    /// Runs corner to corner of the fixture area, so its midpoint is under both.
    private static let tapRiver = river("Skagit River", order: 6, lon: -122.5, lat: 47.5)
    private static let tapArea = area("10", lon: -122.5, lat: 47.5)

    @Test func aRiverAndAnAreaUnderTheSamePointSelectTheRiver() {
        let mapView = Self.tappableMap()
        let log = TapLog()
        let coordinator = Self.tapCoordinator(log, areas: [Self.tapArea], rivers: [Self.tapRiver], showRivers: true)
        // The fixture river rises 0.2 deg east and north; the area spans 0.1.
        coordinator.route(tapAt: Self.screenPoint(mapView, lon: -122.45, lat: 47.55), in: mapView)
        #expect(log.selections == [.river("Skagit River")])
        #expect(log.dismissals == 0)
    }

    @Test func withRiversOffTheSamePointSelectsTheArea() {
        let mapView = Self.tappableMap()
        let log = TapLog()
        let coordinator = Self.tapCoordinator(log, areas: [Self.tapArea], rivers: [Self.tapRiver], showRivers: false)
        coordinator.route(tapAt: Self.screenPoint(mapView, lon: -122.45, lat: 47.55), in: mapView)
        #expect(log.selections == [.area("10")])
    }

    @Test func aTapOnLandSelectsNothing() {
        let mapView = Self.tappableMap()
        let log = TapLog()
        let coordinator = Self.tapCoordinator(log, areas: [Self.tapArea], rivers: [], showRivers: false)
        coordinator.route(tapAt: Self.screenPoint(mapView, lon: -122.3, lat: 47.7), in: mapView)
        #expect(log.selections.isEmpty && log.dismissals == 0)
    }

    @Test func withASelectionOpenATapOnTheDimmedMapDismissesAndOneInsideTheLitShapeDoesNothing() {
        let mapView = Self.tappableMap()
        let log = TapLog()
        let state = SpotlightState(shape: .rings(Self.tapArea.ringGroups.map(\.outer)), memberIDs: [])
        let coordinator = Self.tapCoordinator(log, areas: [Self.tapArea], rivers: [Self.tapRiver],
                                              showRivers: true, spotlight: state)
        coordinator.route(tapAt: Self.screenPoint(mapView, lon: -122.45, lat: 47.55), in: mapView)
        #expect(log.selections.isEmpty && log.dismissals == 0)

        coordinator.route(tapAt: Self.screenPoint(mapView, lon: -122.3, lat: 47.7), in: mapView)
        #expect(log.dismissals == 1)
        #expect(log.selections.isEmpty)
    }

    // MARK: The spotlight overlays

    private static func spotlightOverlays(in mapView: MKMapView) -> [MKOverlay] {
        mapView.overlays.filter {
            $0 is SpotlightDimPolygon || $0 is SpotlightOutlinePolygon || $0 is SpotlightLine
        }
    }

    @Test func aSelectionAddsItsOverlaysAndClosingItRemovesThem() {
        let mapView = MKMapView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let coordinator = FishingMapRepresentable.Coordinator(Self.representable())
        coordinator.syncSpotlight(mapView)
        #expect(Self.spotlightOverlays(in: mapView).isEmpty)

        let state = SpotlightState(shape: .rings(Self.tapArea.ringGroups.map(\.outer)), memberIDs: [])
        coordinator.parent = Self.representable(spotlight: state)
        coordinator.syncSpotlight(mapView)
        let drawn = Self.spotlightOverlays(in: mapView)
        #expect(drawn.contains { $0 is SpotlightDimPolygon })
        #expect(drawn.count == 4)

        coordinator.parent = Self.representable()
        coordinator.syncSpotlight(mapView)
        #expect(Self.spotlightOverlays(in: mapView).isEmpty)
    }

    @Test func aRatingChangeDoesNotRebuildTheDim() throws {
        let mapView = MKMapView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let state = SpotlightState(shape: .rings(Self.tapArea.ringGroups.map(\.outer)), memberIDs: ["a"])
        let coordinator = FishingMapRepresentable.Coordinator(Self.representable(spotlight: state))
        coordinator.syncSpotlight(mapView)
        let before = Self.spotlightOverlays(in: mapView)

        coordinator.parent = Self.representable(areaColors: ["10": .red], spotlight: state)
        coordinator.syncSpotlight(mapView)
        let after = Self.spotlightOverlays(in: mapView)
        #expect(before.count == after.count)
        #expect(zip(before, after).allSatisfy { $0.0 === $0.1 })
    }

    @Test func anAppearanceChangeRebuildsTheOverlaysSoTheyTakeTheNewColours() {
        let mapView = MKMapView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let state = SpotlightState(shape: .rings(Self.tapArea.ringGroups.map(\.outer)), memberIDs: [])
        let coordinator = FishingMapRepresentable.Coordinator(Self.representable(spotlight: state))
        coordinator.syncSpotlight(mapView)
        let before = Self.spotlightOverlays(in: mapView)

        coordinator.rebuildSpotlight(mapView)
        let after = Self.spotlightOverlays(in: mapView)
        #expect(after.count == before.count)
        #expect(zip(before, after).allSatisfy { $0.0 !== $0.1 })
    }

    /// Hosts the real representable in a window, so `makeUIView` runs and the
    /// trait registration it makes is the one under test. A direct call to
    /// `rebuildSpotlight` would stay green with the registration deleted.
    private static func hostedMap(spotlight: SpotlightState, heatZones: [HeatZone] = [],
                                  annotations: [SiteAnnotation] = []) -> (UIWindow, MKMapView)? {
        let host = UIHostingController(rootView: representable(
            annotations: annotations, heatZones: heatZones, spotlight: spotlight))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = host
        window.makeKeyAndVisible()
        host.view.layoutIfNeeded()
        func find(in view: UIView) -> MKMapView? {
            if let map = view as? MKMapView { return map }
            return view.subviews.lazy.compactMap(find(in:)).first
        }
        return find(in: host.view).map { (window, $0) }
    }

    /// Polls the run loop until `condition` holds or `seconds` pass; the caller
    /// asserts, so a timeout is a failed expectation and not a silent pass.
    private static func wait(upTo seconds: Double, _ condition: () -> Bool) async {
        let deadline = Date().addingTimeInterval(seconds)
        while !condition() && Date() < deadline {
            try? await Task.sleep(for: .milliseconds(50))
        }
    }

    /// The real update pass, not a hand-made call order: the dim has to be added
    /// after the heat cells at their level, or it would not cover them.
    @Test func theRealUpdatePassAddsTheDimAfterTheHeatCells() async throws {
        let zone = HeatZone(id: 1, center: LonLat(longitude: -122.45, latitude: 47.55), cellDegrees: 0.05, intensity: 0.5)
        let state = SpotlightState(shape: .rings(Self.tapArea.ringGroups.map(\.outer)), memberIDs: [])
        let (window, mapView) = try #require(Self.hostedMap(spotlight: state, heatZones: [zone]))
        defer { window.isHidden = true }
        await Self.wait(upTo: 2) { !Self.spotlightOverlays(in: mapView).isEmpty }

        let overlays = mapView.overlays(in: .aboveLabels)
        let heat = overlays.firstIndex { ($0 as? RatedPolygon)?.isHeat == true }
        let dim = overlays.firstIndex { $0 is SpotlightDimPolygon }
        try #require(heat != nil && dim != nil)
        #expect(try #require(dim) > (try #require(heat)))
    }

    @Test func anAppearanceSwitchOnTheLiveMapRebuildsTheSpotlightOverlays() async throws {
        let state = SpotlightState(shape: .rings(Self.tapArea.ringGroups.map(\.outer)), memberIDs: [])
        let (window, mapView) = try #require(Self.hostedMap(spotlight: state))
        defer { window.isHidden = true }
        // Hosting, layout and the first update arrive over a few run-loop turns.
        await Self.wait(upTo: 2) { !Self.spotlightOverlays(in: mapView).isEmpty }
        let before = Self.spotlightOverlays(in: mapView)
        // Control: without overlays to replace, the check below could not fail.
        try #require(!before.isEmpty)

        mapView.overrideUserInterfaceStyle = mapView.traitCollection.userInterfaceStyle == .dark ? .light : .dark
        window.layoutIfNeeded()
        await Self.wait(upTo: 2) {
            let now = Self.spotlightOverlays(in: mapView)
            return now.count == before.count && zip(before, now).allSatisfy { $0.0 !== $0.1 }
        }
        let after = Self.spotlightOverlays(in: mapView)
        #expect(after.count == before.count)
        #expect(zip(before, after).allSatisfy { $0.0 !== $0.1 })
    }

    @Test func switchingTheSelectionReplacesTheOldOverlays() {
        let mapView = MKMapView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let ring = SpotlightState(shape: .rings(Self.tapArea.ringGroups.map(\.outer)), memberIDs: [])
        let line = SpotlightState(shape: .line([Self.tapRiver.lines[0]]), memberIDs: [])
        let coordinator = FishingMapRepresentable.Coordinator(Self.representable(spotlight: ring))
        coordinator.syncSpotlight(mapView)
        coordinator.parent = Self.representable(spotlight: line)
        coordinator.syncSpotlight(mapView)

        let drawn = Self.spotlightOverlays(in: mapView)
        #expect(drawn.count == 3)
        #expect(!drawn.contains { $0 is SpotlightOutlinePolygon })
    }

    @Test func theSpotlightIsAddedAboveTheHeatCellsAtTheirLevel() {
        let mapView = MKMapView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let zone = HeatZone(id: 1, center: LonLat(longitude: -122.45, latitude: 47.55), cellDegrees: 0.05, intensity: 0.5)
        let state = SpotlightState(shape: .rings(Self.tapArea.ringGroups.map(\.outer)), memberIDs: [])
        let coordinator = FishingMapRepresentable.Coordinator(
            Self.representable(heatZones: [zone], spotlight: state))
        coordinator.syncOverlays(mapView)
        coordinator.syncSpotlight(mapView)

        let overlays = mapView.overlays(in: .aboveLabels)
        let heat = overlays.firstIndex { ($0 as? RatedPolygon)?.isHeat == true }
        let dim = overlays.firstIndex { $0 is SpotlightDimPolygon }
        #expect(heat != nil && dim != nil)
        if let heat, let dim { #expect(dim > heat) }
    }

    @Test func theMapReportsItsScaleInMetresPerPoint() throws {
        let mapView = MKMapView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        mapView.setRegion(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 47.5, longitude: -122.3),
            span: MKCoordinateSpan(latitudeDelta: 0.2, longitudeDelta: 0.2)), animated: false)
        let near = try #require(FishingMapRepresentable.Coordinator.metersPerPoint(of: mapView))
        mapView.setRegion(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 47.5, longitude: -122.3),
            span: MKCoordinateSpan(latitudeDelta: 2, longitudeDelta: 2)), animated: false)
        let far = try #require(FishingMapRepresentable.Coordinator.metersPerPoint(of: mapView))
        #expect(near > 0)
        #expect(far > near * 5)
        #expect(FishingMapRepresentable.Coordinator.metersPerPoint(of: MKMapView(frame: .zero)) == nil)
    }

    // MARK: The recentre button goes to where the user is now

    /// `requestLocation()` answers once, so the launch fix goes stale as soon as
    /// the user moves. The map's live location has to win whenever it exists.
    @Test func theRecentreUsesTheLiveMapLocationOverTheLaunchFix() {
        let launch = CLLocationCoordinate2D(latitude: 47.60, longitude: -122.33)
        let now = CLLocationCoordinate2D(latitude: 48.75, longitude: -122.48)
        let center = FishingMapRepresentable.Coordinator.recenterCoordinate(live: now, fix: launch)
        #expect(center?.latitude == now.latitude && center?.longitude == now.longitude)
    }

    /// Before the map has placed the blue dot, the launch fix is still better
    /// than a button that does nothing.
    @Test func theRecentreFallsBackToTheLaunchFixBeforeTheMapHasALocation() {
        let launch = CLLocationCoordinate2D(latitude: 47.60, longitude: -122.33)
        let center = FishingMapRepresentable.Coordinator.recenterCoordinate(live: nil, fix: launch)
        #expect(center?.latitude == launch.latitude && center?.longitude == launch.longitude)
    }

    @Test func theRecentreHasNowhereToGoWithNoLocationAtAll() {
        #expect(FishingMapRepresentable.Coordinator.recenterCoordinate(live: nil, fix: nil) == nil)
    }

    // MARK: A deselect is not a decision

    private final class PinBox {
        var id: String?
        var writes = 0
        init(_ id: String?) { self.id = id }
        var binding: Binding<String?> {
            Binding(get: { self.id }, set: { self.id = $0; self.writes += 1 })
        }
    }

    /// A map with one selected pin on screen, and a coordinator holding it.
    private static func selectedPin(_ box: PinBox)
        -> (map: MKMapView, pin: SiteAnnotation, coordinator: FishingMapRepresentable.Coordinator) {
        let mapView = tappableMap()
        let pin = SiteAnnotation(site: site("A", lon: -122.45, lat: 47.55), rating: nil)
        mapView.addAnnotation(pin)
        box.id = pin.id
        let coordinator = FishingMapRepresentable.Coordinator(
            representable(annotations: [pin], selectedID: box.binding))
        coordinator.syncSelection(mapView)
        return (mapView, pin, coordinator)
    }

    /// Lets the main-queue work a delegate callback scheduled run first.
    private static func settle() async {
        await withCheckedContinuation { continuation in
            DispatchQueue.main.async { continuation.resume() }
        }
    }

    @Test func aDeselectOfAVisiblePinNeverWritesTheSelection() {
        let box = PinBox(nil)
        let (mapView, pin, coordinator) = Self.selectedPin(box)
        mapView.deselectAnnotation(pin, animated: false)
        coordinator.mapView(mapView, didDeselect: MKAnnotationView(annotation: pin, reuseIdentifier: nil))
        #expect(box.writes == 0 && box.id == pin.id)
    }

    @Test func aPinMapKitDroppedIsSelectedAgainOnceTheTapHasSettled() async {
        let box = PinBox(nil)
        let (mapView, pin, coordinator) = Self.selectedPin(box)
        mapView.deselectAnnotation(pin, animated: false)
        coordinator.mapView(mapView, didDeselect: MKAnnotationView(annotation: pin, reuseIdentifier: nil))
        await Self.settle()
        #expect(mapView.selectedAnnotations.contains { $0 === pin })
        // Re-selecting is the map following the view, not a new user selection.
        #expect(box.writes == 0 && box.id == pin.id)
    }

    @Test func aPinTheTapRouterDismissedStaysDeselected() async {
        let box = PinBox(nil)
        let (mapView, pin, coordinator) = Self.selectedPin(box)
        mapView.deselectAnnotation(pin, animated: false)
        coordinator.mapView(mapView, didDeselect: MKAnnotationView(annotation: pin, reuseIdentifier: nil))
        box.id = nil // what `onDismissSelection` does to the view's state
        await Self.settle()
        #expect(mapView.selectedAnnotations.isEmpty)
    }

    @Test func aPinScrolledOutOfViewIsNotSelectedAgainByItsDeselect() async {
        let box = PinBox(nil)
        let (mapView, pin, coordinator) = Self.selectedPin(box)
        mapView.deselectAnnotation(pin, animated: false)
        mapView.setRegion(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 48.9, longitude: -121.0),
            span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)), animated: false)
        coordinator.mapView(mapView, didDeselect: MKAnnotationView(annotation: pin, reuseIdentifier: nil))
        await Self.settle()
        #expect(mapView.selectedAnnotations.isEmpty)
        #expect(box.writes == 0 && box.id == pin.id)
    }

    // MARK: Spotlight dimming

    private static func pin(_ name: String, rating: FishingRating? = nil, lon: Double = -122.45) -> SiteAnnotation {
        SiteAnnotation(site: site(name, lon: lon, lat: 47.55), rating: rating)
    }

    private static func lit(_ pins: [SiteAnnotation]) -> SpotlightState {
        SpotlightState(shape: .rings(tapArea.ringGroups.map(\.outer)), memberIDs: Set(pins.map(\.id)))
    }

    private static func coordinator(_ spotlight: SpotlightState?) -> FishingMapRepresentable.Coordinator {
        FishingMapRepresentable.Coordinator(representable(spotlight: spotlight))
    }

    @Test func aDimmedMarkerIsFaintButStillFindable() {
        #expect(MarkerMetrics.spotlightAlpha(lit: true) == 1)
        let dimmed = MarkerMetrics.spotlightAlpha(lit: false)
        #expect(dimmed < 0.5 && dimmed > 0.1)
    }

    @Test func aPinOutsideTheSelectionFadesAndLosesItsNameUntilItCloses() {
        let member = Self.pin("Member"), other = Self.pin("Other")
        let memberView = SiteMarkerView(annotation: member, reuseIdentifier: nil)
        let otherView = SiteMarkerView(annotation: other, reuseIdentifier: nil)
        let mapView = Self.tappableMap()
        let open = Self.coordinator(Self.lit([member]))
        open.applySpotlight(to: memberView, in: mapView)
        open.applySpotlight(to: otherView, in: mapView)
        #expect(memberView.alpha == 1 && memberView.titleVisibility == .adaptive)
        #expect(otherView.alpha == MarkerMetrics.spotlightAlpha(lit: false))
        #expect(otherView.titleVisibility == .hidden)
        #expect(otherView.accessibilityLabel == other.spokenSummary)

        Self.coordinator(nil).applySpotlight(to: otherView, in: mapView)
        #expect(otherView.alpha == 1 && otherView.titleVisibility == .adaptive)
        #expect(otherView.displayPriority == .defaultLow)
    }

    @Test func aClosedPierStaysFaintWhenLitAndFainterWhenNot() {
        let closed = SiteAnnotation(pier: FishingPier(
            name: "Dock (CLOSED)", countyName: "King", websiteURL: "",
            coordinate: LonLat(longitude: -122.45, latitude: 47.55)))
        #expect(closed.isClosed)
        let view = SiteMarkerView(annotation: closed, reuseIdentifier: nil)
        let base = view.alpha
        #expect(base < 1)
        let mapView = Self.tappableMap()
        Self.coordinator(Self.lit([closed])).applySpotlight(to: view, in: mapView)
        #expect(view.alpha == base)
        Self.coordinator(Self.lit([])).applySpotlight(to: view, in: mapView)
        #expect(abs(view.alpha - base * MarkerMetrics.spotlightAlpha(lit: false)) < 0.001)
    }

    @Test func aClusterStaysLitForOneMemberAndIsNamedAfterIt() {
        let other = Self.pin("Other"), member = Self.pin("Member")
        let cluster = MKClusterAnnotation(memberAnnotations: [other, member])
        cluster.title = "Other"
        let view = SiteClusterView(annotation: cluster, reuseIdentifier: nil)
        let mapView = Self.tappableMap()
        Self.coordinator(Self.lit([member])).applySpotlight(to: view, in: mapView)
        #expect(view.alpha == 1 && view.titleVisibility == .adaptive)
        #expect(cluster.title == "Member")
        Self.coordinator(Self.lit([])).applySpotlight(to: view, in: mapView)
        #expect(view.alpha == MarkerMetrics.spotlightAlpha(lit: false))
        #expect(view.titleVisibility == .hidden)
    }

    @Test func aBetterRatedMemberOutranksAWorseOneForItsName() {
        let good = Self.pin("Good", rating: .excellent), poor = Self.pin("Poor", rating: .poor)
        let goodView = SiteMarkerView(annotation: good, reuseIdentifier: nil)
        let poorView = SiteMarkerView(annotation: poor, reuseIdentifier: nil)
        let mapView = Self.tappableMap()
        let open = Self.coordinator(Self.lit([good, poor]))
        open.applySpotlight(to: goodView, in: mapView)
        open.applySpotlight(to: poorView, in: mapView)
        #expect(goodView.displayPriority.rawValue > poorView.displayPriority.rawValue)
        #expect(poorView.displayPriority.rawValue > MKFeatureDisplayPriority.defaultLow.rawValue)
        #expect(goodView.displayPriority.rawValue < MKFeatureDisplayPriority.required.rawValue)
    }

    @Test func anAreaCapsuleDimsOutsideTheLitShape() {
        let inside = AreaLabelView(annotation: AreaLabelAnnotation(area: Self.tapArea), reuseIdentifier: nil)
        let outside = AreaLabelView(
            annotation: AreaLabelAnnotation(area: Self.area("9", lon: -123.5, lat: 48.5)), reuseIdentifier: nil)
        let mapView = Self.tappableMap()
        let open = Self.coordinator(Self.lit([]))
        open.applySpotlight(to: inside, in: mapView)
        open.applySpotlight(to: outside, in: mapView)
        #expect(inside.alpha == 1)
        #expect(outside.alpha == MarkerMetrics.spotlightAlpha(lit: false))
    }

    /// Through the live map: closing a selection restyles the views that are
    /// already on screen.
    @Test func theMapFadesTheViewsItAlreadyShows() async throws {
        let other = Self.pin("Other")
        let (window, mapView) = try #require(Self.hostedMap(spotlight: Self.lit([]), annotations: [other]))
        defer { window.isHidden = true }
        let faded = MarkerMetrics.spotlightAlpha(lit: false)
        await Self.wait(upTo: 5) { mapView.view(for: other)?.alpha == faded }
        #expect(mapView.view(for: other)?.alpha == faded)

        let host = try #require(window.rootViewController as? UIHostingController<FishingMapRepresentable>)
        host.rootView = Self.representable(annotations: [other])
        await Self.wait(upTo: 5) { mapView.view(for: other)?.alpha == 1 }
        #expect(mapView.view(for: other)?.alpha == 1)
    }

    // MARK: Spotlight camera

    private static func circle(lon: Double, lat: Double, selection: SpotlightSelection) -> SpotlightState {
        SpotlightState(shape: .circle(center: LonLat(longitude: lon, latitude: lat), radiusMeters: 1000),
                       memberIDs: [], selection: selection)
    }

    @Test func openingASelectionOffScreenMovesTheCameraAndClosingPutsItBack() {
        let mapView = Self.tappableMap()
        let start = mapView.visibleMapRect
        let far = Self.circle(lon: -120.0, lat: 47.0, selection: .lake("far"))
        let coordinator = Self.coordinator(far)
        coordinator.syncCamera(mapView)
        let lake = MKMapPoint(CLLocationCoordinate2D(latitude: 47.0, longitude: -120.0))
        #expect(mapView.visibleMapRect.contains(lake))

        coordinator.parent = Self.representable()
        coordinator.syncCamera(mapView)
        #expect(abs(mapView.visibleMapRect.midX - start.midX) < start.width * 0.01)
        #expect(abs(mapView.visibleMapRect.width - start.width) < start.width * 0.01)
    }

    @Test func aPinAlreadyInViewLeavesTheCameraAlone() {
        let mapView = Self.tappableMap()
        let start = mapView.visibleMapRect
        Self.coordinator(Self.circle(lon: -122.45, lat: 47.55, selection: .pin("near"))).syncCamera(mapView)
        #expect(MKMapRectEqualToRect(mapView.visibleMapRect, start))
    }

    @Test func theSameSelectionResizedDoesNotPullTheCameraBack() {
        let mapView = Self.tappableMap()
        let coordinator = Self.coordinator(Self.circle(lon: -120.0, lat: 47.0, selection: .pin("a")))
        coordinator.syncCamera(mapView)
        // The user pans away, then a zoom resolves the pin's circle again.
        mapView.setRegion(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 48.5, longitude: -123),
            span: MKCoordinateSpan(latitudeDelta: 0.4, longitudeDelta: 0.4)), animated: false)
        let panned = mapView.visibleMapRect
        coordinator.parent = Self.representable(
            spotlight: Self.circle(lon: -120.0, lat: 47.01, selection: .pin("a")))
        coordinator.syncCamera(mapView)
        #expect(MKMapRectEqualToRect(mapView.visibleMapRect, panned))
    }

    @Test func tappingADimmedClusterClosesTheSelectionAndStaysZoomedThere() {
        var dismissed = 0
        let mapView = Self.tappableMap()
        let coordinator = FishingMapRepresentable.Coordinator(Self.representable(
            spotlight: Self.circle(lon: -120.0, lat: 47.0, selection: .lake("far")),
            onDismissSelection: { dismissed += 1 }))
        let start = mapView.visibleMapRect
        coordinator.syncCamera(mapView)
        let cluster = MKClusterAnnotation(
            memberAnnotations: [Self.pin("A"), Self.pin("B", lon: -122.44)])
        coordinator.mapView(mapView, didSelect: SiteClusterView(annotation: cluster, reuseIdentifier: nil))
        #expect(dismissed == 1)

        // The dismissal must not pull the camera back from the cluster.
        coordinator.parent = Self.representable()
        coordinator.syncCamera(mapView)
        #expect(abs(mapView.visibleMapRect.midX - start.midX) < start.width)
    }

    @Test func tappingALitClusterKeepsTheSelection() {
        var dismissed = 0
        let member = Self.pin("A"), other = Self.pin("B", lon: -122.44)
        let coordinator = FishingMapRepresentable.Coordinator(Self.representable(
            spotlight: Self.lit([member]), onDismissSelection: { dismissed += 1 }))
        let cluster = MKClusterAnnotation(memberAnnotations: [member, other])
        coordinator.mapView(Self.tappableMap(),
                            didSelect: SiteClusterView(annotation: cluster, reuseIdentifier: nil))
        #expect(dismissed == 0)
    }

    /// The map also keeps the card's height as a layout margin (for the Legal
    /// link), so the fit must not allow for the card a second time.
    @Test func aFittedSelectionFillsTheMapAboveTheCard() {
        let mapView = Self.tappableMap()
        mapView.layoutMargins.bottom = 200
        var representable = Self.representable(
            spotlight: Self.circle(lon: -120.0, lat: 47.0, selection: .lake("far")))
        representable.bottomInset = 200
        FishingMapRepresentable.Coordinator(representable).syncCamera(mapView)
        let top = mapView.convert(CLLocationCoordinate2D(latitude: 47.0 + 1000 / LonLat.metresPerDegree,
                                                         longitude: -120.0), toPointTo: mapView)
        let bottom = mapView.convert(CLLocationCoordinate2D(latitude: 47.0 - 1000 / LonLat.metresPerDegree,
                                                            longitude: -120.0), toPointTo: mapView)
        // 480 tall, less the card and 24 above and below: 232 clear.
        #expect(bottom.y <= 280)
        #expect(bottom.y - top.y > 185 && bottom.y - top.y <= 234)
    }

    /// The camera clears a pin's circle, not its balloon, which stands about 62
    /// points above the coordinate. The circle's 40 points plus the 24 of
    /// padding are enough that it need not. 40 starts with the balloon off the
    /// top and has to pan; 70 already clears and stays.
    @Test(arguments: [40.0, 70.0])
    func aSelectedPinNearTheTopKeepsItsBalloonOnScreen(startingY: Double) {
        let mapView = Self.tappableMap()
        let pin = mapView.convert(CGPoint(x: 160, y: startingY), toCoordinateFrom: mapView)
        let edge = mapView.convert(CGPoint(x: 160 + SpotlightModel.pinClearRadiusPoints, y: startingY),
                                   toCoordinateFrom: mapView)
        let state = SpotlightState(
            shape: .circle(center: LonLat(longitude: pin.longitude, latitude: pin.latitude),
                           radiusMeters: MKMapPoint(pin).distance(to: MKMapPoint(edge))),
            memberIDs: ["A"], selection: .pin("A"))
        FishingMapRepresentable.Coordinator(Self.representable(spotlight: state)).syncCamera(mapView)
        #expect(mapView.convert(pin, toPointTo: mapView).y - 62 >= 0)
    }

    /// `layoutMargins` reads with the safe area added, so writing one side back
    /// bakes it into the others, again on every change of the card. Only a map
    /// that reaches the screen's edges has a safe area to bake.
    @Test func changingTheCardsHeightNeverGrowsTheOtherMargins() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = UIViewController()
        window.makeKeyAndVisible()
        defer { window.isHidden = true }
        let mapView = MKMapView(frame: window.bounds)
        window.rootViewController?.view.addSubview(mapView)
        window.layoutIfNeeded()
        #expect(mapView.safeAreaInsets.top > 0, "No safe area, so this would prove nothing.")

        let coordinator = Self.coordinator(nil)
        coordinator.parent.bottomInset = 100
        coordinator.syncMargins(mapView)
        mapView.layoutIfNeeded()
        let top = mapView.layoutMargins.top
        for inset in [200.0, 100, 300, 100] {
            coordinator.parent.bottomInset = inset
            coordinator.syncMargins(mapView)
            mapView.layoutIfNeeded()
        }
        #expect(mapView.layoutMargins.top == top)
    }

    // MARK: A tap near a pin

    /// A map with one pin, a coordinator over the fixture area, and the tap
    /// point a little below the pin: the reach MapKit gives the pin.
    private static func besideAPin(_ log: TapLog, spotlight: SpotlightState? = nil)
        -> (map: MKMapView, pin: SiteAnnotation, coordinator: FishingMapRepresentable.Coordinator, tap: CGPoint) {
        let mapView = tappableMap()
        let pin = SiteAnnotation(site: site("A", lon: -122.45, lat: 47.55), rating: nil)
        mapView.addAnnotation(pin)
        let coordinator = tapCoordinator(log, areas: [tapArea], rivers: [], showRivers: false, spotlight: spotlight)
        let centre = screenPoint(mapView, lon: -122.45, lat: 47.55)
        return (mapView, pin, coordinator, CGPoint(x: centre.x, y: centre.y + 19))
    }

    private static func pinView(_ pin: SiteAnnotation) -> SiteMarkerView {
        SiteMarkerView(annotation: pin, reuseIdentifier: nil)
    }

    /// Past the wait for MapKit's own pick.
    private static func waitForTheTap() async {
        try? await Task.sleep(for: .seconds(1))
    }

    @Test func aTapThePinTakesDoesNotAlsoSelectTheWater() async {
        let log = TapLog()
        let (mapView, pin, coordinator, tap) = Self.besideAPin(log)
        coordinator.route(tapAt: tap, in: mapView)
        coordinator.mapView(mapView, didSelect: Self.pinView(pin))
        await Self.waitForTheTap()
        #expect(log.selections.isEmpty)
    }

    @Test func aPinPickedJustBeforeTheTapIsRoutedAlsoWins() async {
        let log = TapLog()
        let (mapView, pin, coordinator, tap) = Self.besideAPin(log)
        coordinator.mapView(mapView, didSelect: Self.pinView(pin))
        coordinator.route(tapAt: tap, in: mapView)
        await Self.waitForTheTap()
        #expect(log.selections.isEmpty)
    }

    @Test func aTapNearAPinThatMapKitIgnoresStillSelectsTheWater() async {
        let log = TapLog()
        let (mapView, _, coordinator, tap) = Self.besideAPin(log)
        coordinator.route(tapAt: tap, in: mapView)
        await Self.waitForTheTap()
        #expect(log.selections == [.area("10")])
    }

    @Test func aTapThePinTakesDoesNotCloseTheOpenSelection() async {
        let log = TapLog()
        let elsewhere = Self.circle(lon: -120.0, lat: 47.0, selection: .lake("far"))
        let (mapView, pin, coordinator, tap) = Self.besideAPin(log, spotlight: elsewhere)
        coordinator.route(tapAt: tap, in: mapView)
        coordinator.mapView(mapView, didSelect: Self.pinView(pin))
        await Self.waitForTheTap()
        #expect(log.dismissals == 0)
    }

    @Test func aTapAwayFromEveryPinIsNotHeldBack() {
        let log = TapLog()
        let mapView = Self.tappableMap()
        // About 120 points east of the tap.
        mapView.addAnnotation(SiteAnnotation(site: Self.site("A", lon: -122.3, lat: 47.55), rating: nil))
        let coordinator = Self.tapCoordinator(log, areas: [Self.tapArea], rivers: [], showRivers: false)
        coordinator.route(tapAt: Self.screenPoint(mapView, lon: -122.45, lat: 47.55), in: mapView)
        #expect(log.selections == [.area("10")])
    }
}
