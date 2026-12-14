import MapKit
import SwiftUI

/// An `MKPolygon` that carries the colour it should be drawn in. The renderer is
/// a delegate callback with no access to the model, so the tint rides along.
final class RatedPolygon: MKPolygon {
    var color: Color = .gray
    /// Heat cells are a solid density fill; marine areas are a translucent fill
    /// with a hairline stroke. One flag keeps both in a single overlay class.
    var isHeat = false
}

/// Every river reach that shares a tint and a weight, as one overlay. Lines, not
/// fills, so it needs its own class and its own renderer branch — everything
/// else on this map is a polygon. Carries its tint and weight for the same
/// reason `RatedPolygon` does: the renderer is a delegate callback with no
/// model access.
///
/// Grouped rather than one overlay per reach because the count is what costs:
/// 1,319 rivers hold 18,287 reaches, `MKMapView.addOverlays` does per-overlay
/// bookkeeping in an `NSMapTable`, and adding them individually held the main
/// thread past the 10-second scene-update watchdog — iOS killed the app with
/// `0x8BADF00D` on a real iPhone (2026-09-17). The same 49,693 coordinates in a
/// dozen `MKMultiPolyline`s draw identically and return at once. Style is the
/// only thing a group must share, and a rating gives only a handful of tints
/// against three stream-order widths.
final class RiverMultiPolyline: MKMultiPolyline {
    var color: Color = .gray
    var width: CGFloat = 1.0
}

/// A Marine Protected Area boundary. Geography, not a rating — its own class so
/// the renderer can draw it as a dashed outline rather than a rated fill. The
/// name rides on `MKShape.title`, which is what MapKit reads out.
final class ProtectedAreaPolygon: MKPolygon {}

/// SPIKE (not for merge): the whole world with the selected marine area cut
/// out, drawn dark, so everything but the selection dims.
final class SpotlightDimPolygon: MKPolygon {}
/// SPIKE: the member pin tapped inside a spotlight, and where it is on screen.
struct SpotlightPin: Equatable {
    let id: String
    let title: String
    let detail: String
    var point: CGPoint
    /// Screen rectangles of every other visible pin and cluster.
    var obstacles: [CGRect] = []
}
/// SPIKE (not for merge): the selection's outline, drawn twice (dark casing
/// under a white line).
final class SpotlightOutlinePolygon: MKPolygon { var isCasing = false }
/// SPIKE: draws a drop shadow outside the shape only, then a faint brightening
/// fill, so the selection reads as lifted off the dimmed map.
final class SpotlightShadowRenderer: MKPolygonRenderer {
    override func draw(_ mapRect: MKMapRect, zoomScale: MKZoomScale, in context: CGContext) {
        guard let path else { return }
        context.saveGState()
        context.addRect(rect(for: mapRect).insetBy(dx: -1, dy: -1))
        context.addPath(path)
        context.clip(using: .evenOdd)
        context.setShadow(offset: .zero, blur: 18,
                          color: UIColor.white.withAlphaComponent(0.5).cgColor)
        context.addPath(path)
        context.setFillColor(UIColor.black.cgColor)
        context.fillPath()
        context.restoreGState()
        context.addPath(path)
        context.setFillColor(UIColor.white.withAlphaComponent(0.09).cgColor)
        context.fillPath()
    }
}

/// Hosts `MKMapView` so MapKit can do collision-based clustering, which SwiftUI's
/// `Map` does not expose. Everything the `Map {}` block drew is reproduced here:
/// marine-area polygons, "MA n" labels, heat cells, site/pier pins, the user dot.
struct FishingMapRepresentable: UIViewRepresentable {
    let annotations: [SiteAnnotation]
    /// Every site, drawn or not. The opening camera frames these: at the far
    /// zoom the map starts at, the detail level hides all pins, so `annotations`
    /// is empty exactly when the fit is needed.
    let fitAnnotations: [SiteAnnotation]
    let areas: [MarineArea]
    /// Rating colour per `MarineArea.id`; the polygon fill/stroke.
    let areaColors: [String: Color]
    /// WDFW Marine Protected Area boundaries; drawn under the marine-area fills.
    let protectedAreas: [ProtectedArea]
    let heatZones: [HeatZone]
    let rivers: [River]
    /// Rating colour per `River.id`. Empty in the geometry-only build, so every
    /// river falls to neutral gray — the colour that already means "no rating
    /// available" on an inland launch, not a placeholder.
    let riverColors: [String: Color]
    let showRivers: Bool
    let showHeat: Bool
    let showAreaLabels: Bool
    let pointsOfInterest: [MKPointOfInterestCategory]
    @Binding var selectedID: String?
    /// The tapped river, by name. Overlays are not selectable the way
    /// annotations are, so this is driven by an explicit hit test.
    @Binding var selectedRiverID: River.ID?
    @Binding var cameraDistance: Double
    @Binding var cameraCenter: LonLat
    @Binding var userMovedCamera: Bool
    /// A one-shot camera move requested by the view (the recentre-on-fix ease).
    /// The coordinator applies it and clears it.
    @Binding var focusRegion: MKCoordinateRegion?
    /// Set by the recentre button. The coordinator resolves where to go (the
    /// map's live user location, else `locationFix`) and clears it.
    @Binding var recenterRequested: Bool
    /// The one-shot CoreLocation fix. Only a fallback for the recentre button,
    /// because it is never refreshed after launch.
    let locationFix: CLLocationCoordinate2D?
    /// SPIKE: the marine area in the spotlight, or nil.
    var spotlightAreaID: String? = nil
    var onSpotlightDismiss: () -> Void = {}
    var onSpotlightPin: (SpotlightPin?) -> Void = { _ in }
    /// SPIKE: bumped by the card's back arrow to deselect the open pin.
    var spotlightDeselectTick = 0

    /// Washington's bounding box (45.5-49.1 N, 124.9-116.9 W), the same box
    /// `FishingMapView` uses to decide whether a location fix is in the state.
    static let washington = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 47.3, longitude: -120.9),
        span: MKCoordinateSpan(latitudeDelta: 3.6, longitudeDelta: 8.0))
    /// Camera altitude, in metres, at which the whole state still fits a phone
    /// held upright. Tuned by eye on an iPhone 17 Pro simulator.
    static let maxCameraDistance: CLLocationDistance = 3_200_000

    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        mapView.showsUserLocation = true
        // The location dot takes the view's tint. Left on the app accent it
        // reads as a clay "Good" pin, and system blue is the Slow rating, so
        // it gets the one hue no rating uses: plain ink.
        mapView.tintColor = .label
        mapView.showsCompass = true
        mapView.showsScale = false
        // The data is Washington only, so the camera is too: it cannot centre
        // outside the state or pull back past a statewide view. Zooming in is
        // unrestricted. The region is set first: MapKit's default world camera
        // sits outside the boundary and gets clamped to the box's corner, which
        // opened the app on the Idaho line.
        mapView.setRegion(Self.washington, animated: false)
        mapView.cameraBoundary = MKMapView.CameraBoundary(coordinateRegion: Self.washington)
        mapView.setCameraZoomRange(
            MKMapView.CameraZoomRange(maxCenterCoordinateDistance: Self.maxCameraDistance), animated: false)
        mapView.register(SiteMarkerView.self,
                         forAnnotationViewWithReuseIdentifier: MKMapViewDefaultAnnotationViewReuseIdentifier)
        mapView.register(SiteClusterView.self,
                         forAnnotationViewWithReuseIdentifier: MKMapViewDefaultClusterAnnotationViewReuseIdentifier)
        mapView.register(AreaLabelView.self,
                         forAnnotationViewWithReuseIdentifier: Coordinator.areaLabelReuseID)

        // A real touch is the only reliable "the user moved the camera" signal;
        // `regionDidChangeAnimated` cannot tell a gesture from a programmatic fit.
        // Double-tap (zoom in) and two-finger tap (zoom out) are camera moves too;
        // without them a user who zoomed by tapping was still yanked by a late fix.
        let doubleTap = UITapGestureRecognizer(target: context.coordinator,
                                               action: #selector(Coordinator.userGesture))
        doubleTap.numberOfTapsRequired = 2

        // A river is an overlay, and MapKit only selects annotations, so
        // tap-to-open is hand-rolled. Deliberately NOT wired to `userGesture`:
        // selecting a river is not a camera move, and marking it as one would
        // suppress the recentre-on-fix the user has not opted out of.
        let riverTap = UITapGestureRecognizer(target: context.coordinator,
                                              action: #selector(Coordinator.riverTap(_:)))
        riverTap.delegate = context.coordinator
        riverTap.require(toFail: doubleTap)
        mapView.addGestureRecognizer(riverTap)
        let twoFingerTap = UITapGestureRecognizer(target: context.coordinator,
                                                  action: #selector(Coordinator.userGesture))
        twoFingerTap.numberOfTouchesRequired = 2
        for recognizer in [UIPanGestureRecognizer(target: context.coordinator,
                                                  action: #selector(Coordinator.userGesture)),
                           UIPinchGestureRecognizer(target: context.coordinator,
                                                    action: #selector(Coordinator.userGesture)),
                           doubleTap,
                           twoFingerTap] as [UIGestureRecognizer] {
            // Recognize alongside MapKit's own so the zoom itself still happens.
            recognizer.delegate = context.coordinator
            mapView.addGestureRecognizer(recognizer)
        }
        return mapView
    }

    func updateUIView(_ mapView: MKMapView, context: Context) {
        context.coordinator.parent = self
        context.coordinator.syncConfiguration(mapView)
        context.coordinator.syncOverlays(mapView)
        context.coordinator.syncRivers(mapView)
        context.coordinator.syncAnnotations(mapView)
        context.coordinator.syncSelection(mapView)
        context.coordinator.spikeSyncDeselect(mapView)
        context.coordinator.applyFocusRegionIfNeeded(mapView)
        context.coordinator.applyRecenterIfNeeded(mapView)
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, MKMapViewDelegate, UIGestureRecognizerDelegate {
        static let areaLabelReuseID = "areaLabel"
        var parent: FishingMapRepresentable
        private var areaSignature: String?
        private var heatSignature: String?
        private var areaOverlays: [MKOverlay] = []
        private var mpaSignature: String?
        private var mpaOverlays: [MKOverlay] = []
        private var heatOverlays: [MKOverlay] = []
        private var spikeOverlays: [MKOverlay] = []
        private var spikeKey = ""
        private var spikeCutouts: [MKPolygonRenderer] = []

        private var spikeMember: [String: Bool] = [:]
        private var spikePin: SiteAnnotation?
        private var spikeTick = 0

        func spikeSyncDeselect(_ mapView: MKMapView) {
            guard parent.spotlightDeselectTick != spikeTick else { return }
            spikeTick = parent.spotlightDeselectTick
            if let open = spikePin { mapView.deselectAnnotation(open, animated: true) }
        }

        /// SPIKE: tell the view which member pin is open and where it sits.
        private func spikeReportPin(_ mapView: MKMapView) {
            let pin = spikePin.map { site in
                let others = mapView.annotations.compactMap { other -> CGRect? in
                    guard other !== site, !(other is MKUserLocation),
                          other is SiteAnnotation || other is MKClusterAnnotation,
                          let view = mapView.view(for: other), view.alpha > 0 else { return nil }
                    let frame = view.convert(view.bounds, to: mapView)
                    return mapView.bounds.intersects(frame) ? frame : nil
                }
                return SpotlightPin(id: site.id, title: site.title ?? "",
                                    detail: "\(site.kind.spokenName) · \(site.rating?.label ?? "No data")",
                                    point: mapView.convert(site.coordinate, toPointTo: mapView),
                                    obstacles: others)
            }
            let report = parent.onSpotlightPin
            DispatchQueue.main.async { report(pin) }
        }

        func mapViewDidChangeVisibleRegion(_ mapView: MKMapView) {
            if spikePin != nil { spikeReportPin(mapView) }
        }
        private var spikeRestoreRect: MKMapRect?

        /// SPIKE: fade every pin, cluster and label that is not part of the lit
        /// area, and hide the faded pins' names. A site belongs by the app's own
        /// rule (`MarineArea.matching`), so shoreline sites on land still count.
        func spikeDimPins(_ mapView: MKMapView) {
            let open = !spikeKey.isEmpty
            for annotation in mapView.annotations {
                guard let view = mapView.view(for: annotation) else { continue }
                let lit = !open || spikeBelongs(annotation)
                view.alpha = lit ? 1 : 0.22
                if let marker = view as? MKMarkerAnnotationView {
                    marker.titleVisibility = lit ? .adaptive : .hidden
                }
            }
        }

        private func spikeInside(_ coordinate: CLLocationCoordinate2D) -> Bool {
            let p = MKMapPoint(coordinate)
            return spikeCutouts.contains { $0.path?.contains($0.point(for: p)) ?? false }
        }

        private func spikeBelongs(_ annotation: MKAnnotation) -> Bool {
            if annotation is MKUserLocation { return true }
            if let cluster = annotation as? MKClusterAnnotation {
                return cluster.memberAnnotations.contains(where: spikeBelongs)
            }
            if let site = annotation as? SiteAnnotation {
                if let known = spikeMember[site.id] { return known }
                let point = LonLat(longitude: site.coordinate.longitude, latitude: site.coordinate.latitude)
                let hit = MarineArea.matching(point, in: parent.areas)?.id == spikeKey
                spikeMember[site.id] = hit
                return hit
            }
            return spikeInside(annotation.coordinate)
        }

        func mapView(_ mapView: MKMapView, didAdd views: [MKAnnotationView]) {
            spikeDimPins(mapView)
        }
        private var riverSignature: String?
        private var riverOverlays: [MKOverlay] = []
        private var annotationSignature: String?
        private var labelSignature: String?
        private var emphasisIsMuted: Bool?
        private var hasDoneInitialFit = false
        /// The selection id this coordinator last pushed into the map. Reading it
        /// back off `selectedAnnotations` does not work: a clustered member is not
        /// in that array, so the guard never held and every update churned.
        private var appliedSelectionID: String?
        /// Set once a requested camera move has been handed to MapKit. The initial
        /// auto-fit is skipped from then on.
        private(set) var hasAppliedFocusRegion = false
        /// Guards the selection round-trip: applying the binding to the map must
        /// not read back as a fresh user selection.
        private var isSyncingSelection = false

        init(_ parent: FishingMapRepresentable) { self.parent = parent }

        // MARK: Configuration

        func syncConfiguration(_ mapView: MKMapView) {
            // Two layers want the basemap drained, for two reasons. The heat cells
            // are translucent fills that took their apparent colour from whatever
            // sat under them — one density band read as three colours. Rivers want
            // it so fresh water is the brightest thing on screen rather than
            // competing with Apple's own blue.
            let muted = parent.showHeat || parent.showRivers
            guard emphasisIsMuted != muted else { return }
            emphasisIsMuted = muted
            let config = MKStandardMapConfiguration(
                emphasisStyle: muted ? .muted : .default
            )
            config.pointOfInterestFilter = MKPointOfInterestFilter(including: parent.pointsOfInterest)
            mapView.preferredConfiguration = config
        }

        // MARK: Overlays

        /// The pieces a ring group needs to build an `MKPolygon` with
        /// `interiorPolygons` wired in, so a genuine hole renders as a cutout
        /// rather than an opaque fill. `nil` when the outer ring is degenerate.
        /// Shared by the marine-area and protected-area overlay builders below —
        /// they differ only in the concrete `MKPolygon` subclass they construct.
        private static func overlayGeometry(
            for group: LonLat.RingGroup
        ) -> (outer: [CLLocationCoordinate2D], holes: [MKPolygon])? {
            guard group.outer.count > 2 else { return nil }
            let interior = group.holes.compactMap { hole -> MKPolygon? in
                guard hole.count > 2 else { return nil }
                let coords = hole.map(\.clLocationCoordinate)
                return MKPolygon(coordinates: coords, count: coords.count)
            }
            return (group.outer.map(\.clLocationCoordinate), interior)
        }

        /// Two independent overlay sets. They were one, and because the heat
        /// zones are recomputed at every camera-distance band, a zoom that
        /// crossed a band tore down and re-added the marine-area polygons too —
        /// a visible flash of the fills mid-zoom.
        func syncOverlays(_ mapView: MKMapView) {
            // Protected areas are geography and sit under the rated fills.
            let mpaKey = parent.protectedAreas.map(\.id).joined(separator: "|")
            var mpaRebuilt = false
            if mpaKey != mpaSignature {
                mpaSignature = mpaKey
                mpaRebuilt = true
                mapView.removeOverlays(mpaOverlays)
                // One polygon per outer ring, not just the largest, so a
                // multi-part protected area (islands, disjoint pieces) actually
                // all draws — with its holes cut out rather than filled solid.
                mpaOverlays = parent.protectedAreas.flatMap { mpa in
                    mpa.ringGroups.compactMap { group -> ProtectedAreaPolygon? in
                        guard let geometry = Self.overlayGeometry(for: group) else { return nil }
                        let polygon = ProtectedAreaPolygon(coordinates: geometry.outer, count: geometry.outer.count,
                                                            interiorPolygons: geometry.holes.isEmpty ? nil : geometry.holes)
                        polygon.title = mpa.name
                        return polygon
                    }
                }
                mapView.addOverlays(mpaOverlays, level: .aboveRoads)
            }

            let areaKey = parent.areas
                .map { "\($0.id):\(parent.areaColors[$0.id].map(String.init(describing:)) ?? "-")" }
                .joined(separator: "|")
            // Within a level MapKit draws in add order, so an MPA set that arrived
            // after the fills would cover them. Re-adding the fills restores the
            // stack without touching the heat cells (a level above).
            if areaKey != areaSignature || (mpaRebuilt && !areaOverlays.isEmpty) {
                if areaKey != areaSignature {
                    areaSignature = areaKey
                    mapView.removeOverlays(areaOverlays)
                    // One polygon per outer ring, not just the largest — a
                    // marine area packs every island and disjoint part into
                    // extra rings, with its holes cut out rather than filled solid.
                    areaOverlays = parent.areas.flatMap { area in
                        area.ringGroups.compactMap { group -> RatedPolygon? in
                            guard let geometry = Self.overlayGeometry(for: group) else { return nil }
                            let polygon = RatedPolygon(coordinates: geometry.outer, count: geometry.outer.count,
                                                       interiorPolygons: geometry.holes.isEmpty ? nil : geometry.holes)
                            polygon.color = parent.areaColors[area.id] ?? DS.Rating.unrated
                            return polygon
                        }
                    }
                } else {
                    mapView.removeOverlays(areaOverlays)
                }
                mapView.addOverlays(areaOverlays, level: .aboveRoads)
            }

            // SPIKE: dim everything but the area in the spotlight.
            let wanted = parent.spotlightAreaID.flatMap { id in parent.areas.first { $0.id == id } }
            if (wanted?.id ?? "") != spikeKey {
                mapView.removeOverlays(spikeOverlays)
                spikeOverlays = []
                spikeCutouts = []
                spikeMember = [:]
                spikeKey = wanted?.id ?? ""
                if let open = spikePin { spikePin = nil; mapView.deselectAnnotation(open, animated: false); spikeReportPin(mapView) }
                if let area = wanted {
                    let rings = area.ringGroups.compactMap { Self.overlayGeometry(for: $0)?.outer }
                    let cutouts = rings.map { MKPolygon(coordinates: $0, count: $0.count) }
                    let w = MKMapRect.world
                    let corners = [MKMapPoint(x: w.minX, y: w.minY), MKMapPoint(x: w.maxX, y: w.minY),
                                   MKMapPoint(x: w.maxX, y: w.maxY), MKMapPoint(x: w.minX, y: w.maxY)]
                    let dim = SpotlightDimPolygon(points: corners, count: 4, interiorPolygons: cutouts)
                    var outlines: [SpotlightOutlinePolygon] = []
                    for casing in [true, false] {
                        for ring in rings {
                            let o = SpotlightOutlinePolygon(coordinates: ring, count: ring.count)
                            o.isCasing = casing
                            outlines.append(o)
                        }
                    }
                    spikeOverlays = [dim] + outlines
                    spikeCutouts = cutouts.map { let r = MKPolygonRenderer(polygon: $0); r.createPath(); return r }
                    mapView.addOverlays(spikeOverlays, level: .aboveLabels)
                    let fit = cutouts.reduce(MKMapRect.null) { $0.union($1.boundingMapRect) }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak self] in
                        guard let self, self.spikeKey == area.id else { return }
                        if self.spikeRestoreRect == nil { self.spikeRestoreRect = mapView.visibleMapRect }
                        mapView.setVisibleMapRect(
                            fit, edgePadding: UIEdgeInsets(top: 70, left: 28, bottom: 230, right: 28), animated: true)
                    }
                } else if let back = spikeRestoreRect {
                    spikeRestoreRect = nil
                    mapView.setVisibleMapRect(back, animated: true)
                }
                spikeDimPins(mapView)
            }

            let heatKey = parent.heatZones.map { "\($0.id):\($0.intensity)" }.joined(separator: ",")
            if heatKey != heatSignature {
                heatSignature = heatKey
                mapView.removeOverlays(heatOverlays)
                heatOverlays = parent.heatZones.map { zone in
                    let coords = zone.corners.map(\.clLocationCoordinate)
                    let polygon = RatedPolygon(coordinates: coords, count: coords.count)
                    polygon.color = ColorRamp.densityFill(zone.intensity)
                    polygon.isHeat = true
                    return polygon
                }
                // A level of its own: order inside a level is add order, so at the
                // same level a recolour of the fills re-added them over the heat.
                mapView.addOverlays(heatOverlays, level: .aboveLabels)
            }
        }

        /// Separate from `syncOverlays` for the same reason the heat cells are:
        /// rivers change only when the toggle or the colouring does, and folding
        /// them in would rebuild them on every camera-distance band change.
        /// Fingertip tolerance. Points, converted to metres at the current zoom
        /// so the target stays the same size on screen however far out the
        /// camera is — a fixed metre radius is untappable statewide and
        /// swallows the whole basin up close.
        private static let tapTolerancePoints: CGFloat = 22

        @objc func riverTap(_ recognizer: UITapGestureRecognizer) {
            // SPIKE: a tap on the dimmed map closes the spotlight.
            if !spikeKey.isEmpty, let mapView = recognizer.view as? MKMapView {
                let at = recognizer.location(in: mapView)
                if let hit = mapView.hitTest(at, with: nil),
                   hit is MKAnnotationView || hit.superview is MKAnnotationView { return }
                if !spikeInside(mapView.convert(at, toCoordinateFrom: mapView)) { parent.onSpotlightDismiss() }
                return
            }
            guard parent.showRivers, !parent.rivers.isEmpty,
                  let mapView = recognizer.view as? MKMapView else { return }
            let point = recognizer.location(in: mapView)

            // A pin on top of a river belongs to the pin. MapKit's own selection
            // handles that, and stealing the tap would make pins unopenable
            // wherever they sit near water — which is everywhere here.
            if let hit = mapView.hitTest(point, with: nil),
               hit is MKAnnotationView || hit.superview is MKAnnotationView { return }

            let tapped = mapView.convert(point, toCoordinateFrom: mapView)
            let offset = mapView.convert(
                CGPoint(x: point.x + Self.tapTolerancePoints, y: point.y),
                toCoordinateFrom: mapView
            )
            let tolerance = MKMapPoint(tapped).distance(to: MKMapPoint(offset))
            let target = LonLat(longitude: tapped.longitude, latitude: tapped.latitude)

            let nearest = parent.rivers
                .compactMap { river -> (String, Double)? in
                    guard let distance = river.distanceMeters(to: target) else { return nil }
                    return (river.id, distance)
                }
                .min { $0.1 < $1.1 }

            guard let nearest, nearest.1 <= tolerance else { return }
            parent.selectedRiverID = nearest.0
        }

        static let unratedRiverColor = Color.gray.opacity(0.75)

        func syncRivers(_ mapView: MKMapView) {
            let key = parent.showRivers
                ? parent.rivers
                    .map { "\($0.id):\(String(describing: parent.riverColors[$0.id] ?? .gray))" }
                    .joined(separator: "|")
                : ""
            guard key != riverSignature else { return }
            riverSignature = key
            mapView.removeOverlays(riverOverlays)
            guard parent.showRivers else {
                riverOverlays = []
                return
            }
            riverOverlays = Self.groupedRivers(parent.rivers, colors: parent.riverColors)
            // Above the marine fills, below the heat cells at `.aboveLabels`.
            mapView.addOverlays(riverOverlays, level: .aboveRoads)
        }

        /// How a reach is drawn. Rivers sharing one of these share an overlay.
        struct RiverStyle: Hashable {
            let color: Color
            let width: CGFloat
        }

        /// An ungauged river recedes: same neutral, but lighter and thinner, so
        /// it reads as hydrography while the gauged mainstems carry the signal.
        /// Recedes, not vanishes: at 45% opacity and 0.6 pt, creeks on the muted
        /// basemap were invisible, which read as missing data (2026-09-16).
        static func style(for river: River, colors: [String: Color]) -> RiverStyle {
            let rated = colors[river.id]
            return RiverStyle(color: rated ?? unratedRiverColor,
                              width: rated == nil ? max(river.lineWidth * 0.6, 1.2) : river.lineWidth)
        }

        /// Pure, so the overlay count this fix exists to bound can be asserted
        /// without a map view.
        static func groupedRivers(_ rivers: [River], colors: [String: Color]) -> [MKOverlay] {
            var grouped: [RiverStyle: [MKPolyline]] = [:]
            for river in rivers {
                let style = style(for: river, colors: colors)
                for coords in river.mapLines where coords.count >= 2 {
                    grouped[style, default: []].append(MKPolyline(coordinates: coords, count: coords.count))
                }
            }
            return grouped.map { style, lines in
                let overlay = RiverMultiPolyline(lines)
                overlay.color = style.color
                overlay.width = style.width
                return overlay
            }
        }

        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let river = overlay as? RiverMultiPolyline {
                let line = MKMultiPolylineRenderer(multiPolyline: river)
                line.strokeColor = UIColor(river.color)
                line.lineWidth = river.width
                line.lineCap = .round
                line.lineJoin = .round
                return line
            }
            let r = MKPolygonRenderer(overlay: overlay)
            if overlay is SpotlightDimPolygon {
                r.fillColor = UIColor.black.withAlphaComponent(0.62)
                r.strokeColor = .clear
                return r
            }
            if let outline = overlay as? SpotlightOutlinePolygon {
                if outline.isCasing { return SpotlightShadowRenderer(overlay: overlay) }
                r.fillColor = .clear
                r.strokeColor = outline.isCasing ? UIColor.black.withAlphaComponent(0.6) : .white
                r.lineWidth = 1.5
                r.lineJoin = .round
                return r
            }
            if overlay is ProtectedAreaPolygon {
                // Deliberately unlike the rated fills: a hatched grey boundary
                // states where the area is, and claims nothing about fishing.
                r.fillColor = UIColor.systemGray.withAlphaComponent(0.10)
                r.strokeColor = UIColor.systemGray.withAlphaComponent(0.85)
                r.lineWidth = 1.2
                r.lineDashPattern = [4, 3]
            } else if let tagged = overlay as? RatedPolygon {
                if tagged.isHeat {
                    r.fillColor = UIColor(tagged.color)
                    r.strokeColor = .clear
                    r.lineWidth = 0
                } else {
                    r.fillColor = UIColor(tagged.color.opacity(0.12))
                    r.strokeColor = UIColor(tagged.color.opacity(0.35))
                    r.lineWidth = 0.75
                }
            }
            return r
        }

        // MARK: Annotations

        func syncAnnotations(_ mapView: MKMapView) {
            let signature = parent.annotations
                .map { "\($0.id):\($0.rating?.rawValue ?? -1)" }
                .joined(separator: ",")
            let labels = parent.showAreaLabels ? parent.areas.map(\.id).joined(separator: ",") : ""
            // The camera opened statewide with `position = .automatic`; do that
            // once, as soon as there is anything to frame — but never over the
            // top of a camera the user or a location fix has already claimed.
            // CoreLocation regularly answers before the WDFW fetch, and the fit
            // used to erase the recentre with no second chance to reapply it.
            // It sits ahead of the signature guard: sites that land while pins
            // are hidden leave the drawn list empty, the signature unchanged, and
            // an early return would skip the fit for good.
            // Framed from coordinates rather than `showAnnotations`, which would
            // add every pin to a map zoomed out past the level that hides them.
            if !hasDoneInitialFit && !parent.fitAnnotations.isEmpty
                && !parent.userMovedCamera && parent.focusRegion == nil && !hasAppliedFocusRegion {
                hasDoneInitialFit = true
                let rect = parent.fitAnnotations
                    .map { MKMapRect(origin: MKMapPoint($0.coordinate), size: MKMapSize(width: 0, height: 0)) }
                    .reduce(MKMapRect.null) { $0.union($1) }
                mapView.setVisibleMapRect(rect, edgePadding: UIEdgeInsets(top: 40, left: 40, bottom: 40, right: 40),
                                          animated: false)
            }

            guard signature != annotationSignature || labels != labelSignature else { return }

            if signature != annotationSignature {
                annotationSignature = signature
                // Removing the selected annotation makes MapKit fire `didDeselect`,
                // which would nil `selectedSiteID` and dismiss an open sheet. Any
                // rating change rebuilds the whole list, so a month or species
                // change closed the sheet under the user. Suppress the round-trip
                // and put the selection back on the replacement annotation.
                let previouslySelected = parent.selectedID
                isSyncingSelection = true
                mapView.removeAnnotations(mapView.annotations.compactMap { $0 as? SiteAnnotation })
                mapView.addAnnotations(parent.annotations)
                if let id = previouslySelected,
                   let match = parent.annotations.first(where: { $0.id == id }) {
                    mapView.selectAnnotation(match, animated: false)
                }
                isSyncingSelection = false
            }
            if labels != labelSignature {
                labelSignature = labels
                mapView.removeAnnotations(mapView.annotations.compactMap { $0 as? AreaLabelAnnotation })
                if parent.showAreaLabels {
                    mapView.addAnnotations(parent.areas.map(AreaLabelAnnotation.init(area:)))
                }
            }
        }

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if annotation is MKUserLocation { return nil }
            if annotation is AreaLabelAnnotation {
                return mapView.dequeueReusableAnnotationView(
                    withIdentifier: Self.areaLabelReuseID, for: annotation)
            }
            return nil // the registered default/cluster classes handle the rest
        }

        // MARK: Selection

        func syncSelection(_ mapView: MKMapView) {
            guard appliedSelectionID != parent.selectedID else { return }
            appliedSelectionID = parent.selectedID
            isSyncingSelection = true
            defer { isSyncingSelection = false }
            for annotation in mapView.selectedAnnotations {
                mapView.deselectAnnotation(annotation, animated: false)
            }
            if let id = parent.selectedID,
               let match = mapView.annotations.compactMap({ $0 as? SiteAnnotation }).first(where: { $0.id == id }) {
                mapView.selectAnnotation(match, animated: false)
            }
        }

        /// Names a cluster after its lead member and nothing else.
        ///
        /// Left to itself MapKit titles a cluster "<first member> +N more",
        /// which draws under a badge that already reads N. "Ross Point +12
        /// more" beneath a balloon showing 13 is the same fact twice, and the
        /// label is the half that costs map.
        ///
        /// The count is not dropped -- the badge carries it, and
        /// `SiteClusterView` puts "N fishing spots" plus the best rating on the
        /// accessibility value, so VoiceOver still hears it.
        func mapView(_ mapView: MKMapView,
                     clusterAnnotationForMemberAnnotations memberAnnotations: [MKAnnotation]) -> MKClusterAnnotation {
            let cluster = MKClusterAnnotation(memberAnnotations: memberAnnotations)
            cluster.title = Coordinator.clusterTitle(for: memberAnnotations)
            cluster.subtitle = nil
            return cluster
        }

        /// The lead member's own title, or nil when there isn't one. Nil is a
        /// real answer here: an unnamed cluster draws no label, which is better
        /// than inventing one.
        static func clusterTitle(for members: [MKAnnotation]) -> String? {
            members.compactMap { ($0 as? SiteAnnotation)?.title }.first
        }

        func mapView(_ mapView: MKMapView, didSelect view: MKAnnotationView) {
            if let cluster = view.annotation as? MKClusterAnnotation {
                mapView.deselectAnnotation(cluster, animated: false)
                mapView.setRegion(boundingRegion(of: cluster, padding: 1.4), animated: true)
                parent.userMovedCamera = true
                return
            }
            guard !isSyncingSelection else { return }
            // SPIKE: inside a spotlight a pin opens a tooltip beside it, not the sheet.
            if !spikeKey.isEmpty, let site = view.annotation as? SiteAnnotation {
                spikePin = site
                spikeReportPin(mapView)
                return
            }
            if let site = view.annotation as? SiteAnnotation {
                appliedSelectionID = site.id
                parent.selectedID = site.id
            }
        }

        func mapView(_ mapView: MKMapView, didDeselect view: MKAnnotationView) {
            guard !isSyncingSelection, let site = view.annotation as? SiteAnnotation else { return }
            if spikePin?.id == site.id {
                spikePin = nil
                spikeReportPin(mapView)
                return
            }
            // MapKit also deselects when it recycles the view of a pin that has
            // scrolled off screen. Panning the selected pin out of frame is not
            // the user closing the sheet, so only an on-screen deselect counts.
            // MapKit has genuinely dropped the selection either way, so forget
            // that we applied it — otherwise syncSelection's guard holds and the
            // pin never re-highlights when it is panned back into view.
            appliedSelectionID = nil
            guard mapView.visibleMapRect.contains(MKMapPoint(site.coordinate)) else { return }
            parent.selectedID = nil
        }

        /// The cluster's real members frame the zoom, so it lands on the actual
        /// sites rather than on a grid cell.
        private func boundingRegion(of cluster: MKClusterAnnotation, padding: Double) -> MKCoordinateRegion {
            let coords = cluster.memberAnnotations.map(\.coordinate)
            let lats = coords.map(\.latitude), lons = coords.map(\.longitude)
            guard let minLat = lats.min(), let maxLat = lats.max(),
                  let minLon = lons.min(), let maxLon = lons.max() else {
                return MKCoordinateRegion(center: cluster.coordinate,
                                          span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1))
            }
            return MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: (minLat + maxLat) / 2,
                                               longitude: (minLon + maxLon) / 2),
                span: MKCoordinateSpan(latitudeDelta: max(maxLat - minLat, 0.01) * padding,
                                       longitudeDelta: max(maxLon - minLon, 0.01) * padding)
            )
        }

        // MARK: Camera

        func applyFocusRegionIfNeeded(_ mapView: MKMapView) {
            guard let region = parent.focusRegion else { return }
            hasAppliedFocusRegion = true
            DispatchQueue.main.async {
                self.parent.focusRegion = nil
                mapView.setRegion(region, animated: true)
            }
        }

        /// Recentre on where the user is now. `requestLocation()` delivers one fix
        /// and stops, so `locationFix` is wherever the app launched; the map keeps
        /// `userLocation` current for as long as `showsUserLocation` is on.
        func applyRecenterIfNeeded(_ mapView: MKMapView) {
            guard parent.recenterRequested else { return }
            let center = Self.recenterCoordinate(live: mapView.userLocation.location?.coordinate,
                                                 fix: parent.locationFix)
            if center != nil { hasAppliedFocusRegion = true }
            DispatchQueue.main.async {
                self.parent.recenterRequested = false
                guard let center else { return }
                self.parent.userMovedCamera = true
                mapView.setRegion(MKCoordinateRegion(
                    center: center,
                    span: MKCoordinateSpan(latitudeDelta: 0.2, longitudeDelta: 0.2)
                ), animated: true)
            }
        }

        /// The live map location wins; the launch fix is only for before the map
        /// has one. Nil when neither exists, and the button does nothing.
        static func recenterCoordinate(live: CLLocationCoordinate2D?,
                                       fix: CLLocationCoordinate2D?) -> CLLocationCoordinate2D? {
            live ?? fix
        }

        func mapView(_ mapView: MKMapView, regionDidChangeAnimated animated: Bool) {
            spikeDimPins(mapView)
            let center = mapView.centerCoordinate
            let distance = mapView.camera.centerCoordinateDistance
            DispatchQueue.main.async {
                self.parent.cameraDistance = distance
                self.parent.cameraCenter = LonLat(longitude: center.longitude, latitude: center.latitude)
            }
        }

        /// Pan and pinch are continuous and report `.began`/`.changed`; the tap
        /// recognizers are discrete and only ever reach `.ended`. A guard on the
        /// continuous states alone silently ignores every tap zoom, which is how
        /// double-tap stopped counting as a user camera move.
        static func isCameraMove(_ state: UIGestureRecognizer.State) -> Bool {
            switch state {
            case .began, .changed, .ended: true
            default: false
            }
        }

        /// Written synchronously, unlike `regionDidChangeAnimated` above. Every
        /// reader of this flag is synchronous — the `onChange` that eases to a
        /// location fix, and the initial fit — so deferring it by a runloop turn
        /// left a window where a fix delivered in the same turn as the touch read
        /// `false` and yanked a camera the user had just moved. UIKit dispatches a
        /// gesture action outside SwiftUI's update pass, so there is nothing here
        /// to hop off; the region callback needs the hop because MapKit can raise
        /// it from inside `updateUIView`'s own `setRegion`.
        @objc func userGesture(_ recognizer: UIGestureRecognizer) {
            guard Coordinator.isCameraMove(recognizer.state) else { return }
            guard !parent.userMovedCamera else { return }
            parent.userMovedCamera = true
        }

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
            true
        }
    }
}
