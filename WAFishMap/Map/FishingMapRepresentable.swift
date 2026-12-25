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
    /// What the open selection lights, or nil when nothing is selected. It decides
    /// whether a tap on empty map selects or dismisses.
    var spotlight: SpotlightState? = nil
    /// The map's scale after each camera move, in metres per point. A pin's clear
    /// circle is sized in points, so the view re-resolves it from this.
    var onMetersPerPoint: (Double) -> Void = { _ in }
    /// Height the docked card covers, so Apple's Legal link and a fitted
    /// selection stay above it.
    var bottomInset: CGFloat = 0
    /// A tap on the lit shape itself: it leaves a tapped site for its area.
    var onTapLit: () -> Void = {}
    /// Where the pins are while one is picked inside a lit area, or nil.
    var onViewport: (SpotlightViewport?) -> Void = { _ in }
    var onSelect: (SpotlightSelection) -> Void = { _ in }
    var onDismissSelection: () -> Void = {}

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
        // A renderer keeps the colour it was built with, so a light/dark or
        // Increase Contrast switch while a selection is open (observed on the
        // simulator, 2026-12-14) left the old dim strength on screen.
        mapView.registerForTraitChanges(
            [UITraitUserInterfaceStyle.self, UITraitAccessibilityContrast.self]
        ) { [weak coordinator = context.coordinator] (view: MKMapView, _) in
            coordinator?.rebuildSpotlight(view)
        }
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

        // A river or a marine area is an overlay, and MapKit only selects
        // annotations, so tap-to-open is hand-rolled. Deliberately NOT wired to
        // `userGesture`: selecting is not a camera move, and marking it as one
        // would suppress the recentre-on-fix the user has not opted out of.
        let mapTap = UITapGestureRecognizer(target: context.coordinator,
                                            action: #selector(Coordinator.mapTap(_:)))
        mapTap.delegate = context.coordinator
        mapTap.require(toFail: doubleTap)
        mapView.addGestureRecognizer(mapTap)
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
        context.coordinator.syncMargins(mapView)
        context.coordinator.syncSpotlight(mapView)
        context.coordinator.syncCamera(mapView)
        context.coordinator.syncAnnotations(mapView)
        context.coordinator.syncSelection(mapView)
        context.coordinator.applyFocusRegionIfNeeded(mapView)
        context.coordinator.applyRecenterIfNeeded(mapView)
        context.coordinator.reportViewport(mapView)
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
        private var riverSignature: String?
        private var riverOverlays: [MKOverlay] = []
        /// The state the overlays were built from. Keyed on the state, not on
        /// every update, so a rating change that leaves the selection alone does
        /// not rebuild the dim.
        private var appliedSpotlight: SpotlightState?
        private var spotlightOverlays: [MKOverlay] = []
        private var fittedSelection: SpotlightSelection?
        private var cameraBeforeSelection: MKMapRect?
        private var lastPinPick = Date.distantPast
        private var appliedBottomMargin: CGFloat?
        private var reportedViewport: SpotlightViewport?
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

        @objc func mapTap(_ recognizer: UITapGestureRecognizer) {
            guard let mapView = recognizer.view as? MKMapView else { return }
            let point = recognizer.location(in: mapView)

            // A pin on top of a river or an area belongs to the pin. MapKit's own
            // selection handles that, and stealing the tap would make pins
            // unopenable wherever they sit near water — which is everywhere here.
            if let hit = mapView.hitTest(point, with: nil),
               hit is MKAnnotationView || hit.superview is MKAnnotationView { return }

            route(tapAt: point, in: mapView)
        }

        /// The routing itself, split from the recognizer so a test can supply a
        /// point. The decision is `MapTapRouting`'s; this converts the touch to a
        /// coordinate and a metre tolerance and carries the outcome out.
        func route(tapAt point: CGPoint, in mapView: MKMapView) {
            let tapped = mapView.convert(point, toCoordinateFrom: mapView)
            let offset = mapView.convert(
                CGPoint(x: point.x + Self.tapTolerancePoints, y: point.y),
                toCoordinateFrom: mapView
            )
            let tolerance = MKMapPoint(tapped).distance(to: MKMapPoint(offset))

            let outcome = MapTapRouting.outcome(
                at: LonLat(longitude: tapped.longitude, latitude: tapped.latitude),
                toleranceMeters: tolerance, spotlight: parent.spotlight,
                showRivers: parent.showRivers, rivers: parent.rivers, areas: parent.areas)
            guard isNearPin(point, in: mapView) else {
                carryOut(outcome)
                return
            }
            // MapKit gives a pin taps well outside its balloon, and this
            // recognizer sees them too. Wait to see whether it was the pin's.
            let tappedAt = Date()
            DispatchQueue.main.asyncAfter(deadline: .now() + Self.pinPickWait) { [weak self] in
                // MapKit may report its pick on either side of the recognizer.
                guard let self, self.lastPinPick < tappedAt.addingTimeInterval(-Self.pinPickWait) else { return }
                self.carryOut(outcome)
            }
        }

        private static let pinPickWait = 0.4
        /// Wider than MapKit's reach, so no tap it takes slips past; a tap that
        /// near a pin and not taken is only answered a moment later.
        private static let pinReachPoints: CGFloat = 65

        private func isNearPin(_ point: CGPoint, in mapView: MKMapView) -> Bool {
            mapView.annotations.contains { annotation in
                guard annotation is SiteAnnotation || annotation is MKClusterAnnotation else { return false }
                let tip = mapView.convert(annotation.coordinate, toPointTo: mapView)
                // The balloon stands above the coordinate.
                return hypot(point.x - tip.x, point.y - (tip.y - 20)) <= Self.pinReachPoints
            }
        }

        private func carryOut(_ outcome: MapTapOutcome) {
            switch outcome {
            case .ignore:
                if parent.spotlight != nil { parent.onTapLit() }
            case .dismiss:
                parent.onDismissSelection()
            case .select(let selection):
                parent.onSelect(selection)
            }
        }

        /// Added after the heat overlays at their level, so the dim covers them if
        /// the Heat switch returns. Rivers and area fills sit a level below.
        func syncSpotlight(_ mapView: MKMapView) {
            guard parent.spotlight != appliedSpotlight else { return }
            appliedSpotlight = parent.spotlight
            // With the camera still, MapKit can leave a removed overlay painted
            // until the next pan (a pin's ring after its card closed), so each
            // is blanked before it goes.
            for overlay in spotlightOverlays { mapView.renderer(for: overlay)?.alpha = 0 }
            mapView.removeOverlays(spotlightOverlays)
            spotlightOverlays = parent.spotlight.map(SpotlightOverlays.overlays(for:)) ?? []
            mapView.addOverlays(spotlightOverlays, level: .aboveLabels)
            restyleAnnotations(mapView)
        }

        /// Fades and unnames what the open selection leaves out, and restores it
        /// when there is none.
        func applySpotlight(to view: MKAnnotationView, in mapView: MKMapView) {
            let state = parent.spotlight
            switch view.annotation {
            case let site as SiteAnnotation:
                let lit = state?.isLit(siteID: site.id) ?? true
                view.alpha = SiteMarkerView.restingAlpha(site) * MarkerMetrics.spotlightAlpha(lit: lit)
                (view as? MKMarkerAnnotationView)?.titleVisibility = lit ? .adaptive : .hidden
                view.displayPriority = state != nil && lit
                    ? Self.memberPriority(site, in: mapView) : .defaultLow
            case let cluster as MKClusterAnnotation:
                let members = cluster.memberAnnotations.compactMap { $0 as? SiteAnnotation }
                let litMembers = members.filter { state?.isLit(siteID: $0.id) ?? true }
                view.alpha = MarkerMetrics.spotlightAlpha(lit: !litMembers.isEmpty)
                (view as? MKMarkerAnnotationView)?.titleVisibility = litMembers.isEmpty ? .hidden : .adaptive
                // A lit cluster must not be named after a site outside the selection.
                cluster.title = Self.clusterTitle(for: litMembers.isEmpty ? members : litMembers)
            case let label as AreaLabelAnnotation:
                let point = LonLat(longitude: label.coordinate.longitude, latitude: label.coordinate.latitude)
                let lit = state.map { MapTapRouting.isInside($0.shape, point, toleranceMeters: 0) } ?? true
                view.alpha = MarkerMetrics.spotlightAlpha(lit: lit)
            default:
                break
            }
        }

        /// MapKit hides a title that collides with a higher priority one, so the
        /// better rated member keeps its name, then the one nearer the centre.
        static func memberPriority(_ site: SiteAnnotation, in mapView: MKMapView) -> MKFeatureDisplayPriority {
            let rect = mapView.visibleMapRect
            let point = MKMapPoint(site.coordinate)
            let offset = hypot(point.x - rect.midX, point.y - rect.midY)
            let span = max(hypot(rect.width, rect.height) / 2, 1)
            let nearness = Float(max(0, 1 - offset / span))
            let rank = Float((site.rating?.rawValue ?? -1) + 1)
            return MKFeatureDisplayPriority(rawValue: 300 + rank * 100 + nearness * 90)
        }

        private func restyleAnnotations(_ mapView: MKMapView) {
            for annotation in mapView.annotations {
                if let view = mapView.view(for: annotation) {
                    applySpotlight(to: view, in: mapView)
                }
            }
        }

        func mapView(_ mapView: MKMapView, didAdd views: [MKAnnotationView]) {
            views.forEach { applySpotlight(to: $0, in: mapView) }
            reportViewport(mapView)
        }

        /// Brings a new selection into the part of the map its card leaves clear,
        /// and puts the view back where it was when the selection closes.
        /// Reported only for a pin picked inside an area, river or lake: that is
        /// the one case with a label to place.
        func reportViewport(_ mapView: MKMapView) {
            let viewport = Self.viewport(of: mapView, picked: parent.selectedID, spotlight: parent.spotlight)
            guard viewport != reportedViewport else { return }
            reportedViewport = viewport
            DispatchQueue.main.async { self.parent.onViewport(viewport) }
        }

        /// A selected marker draws as a balloon standing on its coordinate,
        /// larger than the view's own bounds.
        static let pickedMarker = CGRect(x: -28, y: -62, width: 56, height: 66)

        static func viewport(of mapView: MKMapView, picked: String?, spotlight: SpotlightState?) -> SpotlightViewport? {
            guard let spotlight, let picked else { return nil }
            if case .pin? = spotlight.selection { return nil }
            guard spotlight.isLit(siteID: picked),
                  let site = mapView.annotations.lazy.compactMap({ $0 as? SiteAnnotation }).first(where: { $0.id == picked })
            else { return nil }
            let point = mapView.convert(site.coordinate, toPointTo: mapView)
            guard mapView.bounds.contains(point) else { return nil }
            let obstacles = mapView.annotations(in: mapView.visibleMapRect).compactMap { item -> PinObstacle? in
                guard let annotation = item as? MKAnnotation else { return nil }
                let lit: Bool
                switch annotation {
                case let other as SiteAnnotation where other.id != picked:
                    lit = spotlight.isLit(siteID: other.id)
                case let cluster as MKClusterAnnotation:
                    let members = cluster.memberAnnotations.compactMap { ($0 as? SiteAnnotation)?.id }
                    lit = spotlight.isLit(clusterMemberIDs: members)
                case is AreaLabelAnnotation:
                    lit = false
                default:
                    return nil
                }
                guard let view = mapView.view(for: annotation) else { return nil }
                return PinObstacle(rect: view.convert(view.bounds, to: mapView), isLit: lit,
                                   isAreaTag: annotation is AreaLabelAnnotation)
            }
            // A set has no order, and an unstable one would report a change every time.
            return SpotlightViewport(pin: pickedMarker.offsetBy(dx: point.x, dy: point.y),
                                     obstacles: obstacles.sorted {
                ($0.rect.minX, $0.rect.minY) < ($1.rect.minX, $1.rect.minY)
            })
        }

        func mapViewDidChangeVisibleRegion(_ mapView: MKMapView) {
            reportViewport(mapView)
        }

        /// Keeps Apple's Legal link above the card. All four sides are written:
        /// `layoutMargins` reads with the safe area added, so writing back one
        /// side of what was read grows the others every time.
        func syncMargins(_ mapView: MKMapView) {
            let margin = max(parent.bottomInset, 8)
            guard appliedBottomMargin != margin else { return }
            appliedBottomMargin = margin
            mapView.layoutMargins = UIEdgeInsets(top: 8, left: 8, bottom: margin, right: 8)
        }

        func syncCamera(_ mapView: MKMapView) {
            let selection = parent.spotlight?.selection
            guard selection != fittedSelection else { return }
            let animated = mapView.window != nil && !UIAccessibility.isReduceMotionEnabled
            guard let selection, let shape = parent.spotlight?.shape else {
                fittedSelection = nil
                if let rect = cameraBeforeSelection {
                    mapView.setVisibleMapRect(rect, animated: animated)
                    cameraBeforeSelection = nil
                }
                return
            }
            // Before first layout there is nothing to fit into; try again later.
            guard mapView.bounds.width > 0 else { return }
            fittedSelection = selection
            // The card may not be measured yet, so allow for its usual size.
            let card = max(parent.bottomInset, mapView.bounds.height * 0.42)
            let insets = UIEdgeInsets(
                top: mapView.safeAreaInsets.top + 24, left: 24,
                bottom: mapView.safeAreaInsets.bottom + 24 + card, right: 24)
            let isPin = if case .pin = selection { true } else { false }
            // MapKit measures everything inside the layout margins, which
            // already hold the card's height: `visibleMapRect` is that area,
            // and a fit's padding is added within it.
            let margins = mapView.layoutMargins
            let padding = UIEdgeInsets(
                top: max(insets.top - margins.top, 0), left: max(insets.left - margins.left, 0),
                bottom: max(insets.bottom - margins.bottom, 0), right: max(insets.right - margins.right, 0))
            guard case .fit(let rect) = SpotlightCamera.decide(
                shape: SpotlightCamera.boundingRect(of: shape), visible: mapView.visibleMapRect,
                mapSizePoints: mapView.bounds.inset(by: margins).size, insets: padding, isPin: isPin) else { return }
            // Kept from the first move only, or a switch would restore to the wrong place.
            if cameraBeforeSelection == nil { cameraBeforeSelection = mapView.visibleMapRect }
            // Neither the first statewide fit nor a late location fix may undo this.
            hasDoneInitialFit = true
            mapView.setVisibleMapRect(rect, edgePadding: padding, animated: animated)
            DispatchQueue.main.async { self.parent.userMovedCamera = true }
        }

        func rebuildSpotlight(_ mapView: MKMapView) {
            appliedSpotlight = nil
            syncSpotlight(mapView)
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
            let traits = mapView.traitCollection
            if let spotlight = SpotlightOverlays.renderer(
                for: overlay, dark: traits.userInterfaceStyle == .dark,
                increasedContrast: traits.accessibilityContrast == .high) {
                return spotlight
            }
            let r = MKPolygonRenderer(overlay: overlay)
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
                // which would nil `selectedID` and close the open selection. Any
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
            if !isSyncingSelection, view.annotation is SiteAnnotation || view.annotation is MKClusterAnnotation {
                lastPinPick = Date()
            }
            if let cluster = view.annotation as? MKClusterAnnotation {
                mapView.deselectAnnotation(cluster, animated: false)
                let members = cluster.memberAnnotations.compactMap { ($0 as? SiteAnnotation)?.id }
                if let state = parent.spotlight, !state.isLit(clusterMemberIDs: members) {
                    // Zooming away would leave a dim map with nothing lit on it,
                    // so close, and do not go back to the earlier view.
                    cameraBeforeSelection = nil
                    parent.onDismissSelection()
                }
                mapView.setRegion(boundingRegion(of: cluster, padding: 1.4), animated: true)
                parent.userMovedCamera = true
                return
            }
            guard !isSyncingSelection else { return }
            if let site = view.annotation as? SiteAnnotation {
                appliedSelectionID = site.id
                parent.selectedID = site.id
            }
        }

        func mapView(_ mapView: MKMapView, didDeselect view: MKAnnotationView) {
            guard !isSyncingSelection, let site = view.annotation as? SiteAnnotation else { return }
            // MapKit also deselects when it recycles the view of a pin that has
            // scrolled off screen. Panning the selected pin out of frame is not
            // the user closing anything, so only an on-screen deselect counts.
            // MapKit has genuinely dropped the selection either way, so forget
            // that we applied it — otherwise syncSelection's guard holds and the
            // pin never re-highlights when it is panned back into view.
            appliedSelectionID = nil
            guard mapView.visibleMapRect.contains(MKMapPoint(site.coordinate)) else { return }
            // An on-screen deselect is MapKit's reaction to a tap on empty map,
            // and that tap is decided by `mapTap` alone: inside the lit shape it
            // does nothing, outside it dismisses. So the deselect writes nothing
            // (a write would close the selection on a tap the router ignored, or
            // let the router see a closed selection). Once the tap has been
            // routed, put MapKit's selection back to what the view holds: it
            // re-selects after an ignored tap and stays empty after a dismissal.
            // Next turn, not now: the recognizer that routes the tap may run after
            // this callback.
            DispatchQueue.main.async { self.syncSelection(mapView) }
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
            // Nearness to the centre has moved, and clusters may have reformed.
            if parent.spotlight != nil { restyleAnnotations(mapView) }
            reportViewport(mapView)
            let center = mapView.centerCoordinate
            let distance = mapView.camera.centerCoordinateDistance
            let metersPerPoint = Self.metersPerPoint(of: mapView)
            DispatchQueue.main.async {
                if let metersPerPoint { self.parent.onMetersPerPoint(metersPerPoint) }
                self.parent.cameraDistance = distance
                self.parent.cameraCenter = LonLat(longitude: center.longitude, latitude: center.latitude)
            }
        }

        /// Ground metres per screen point across the middle of the view, or nil
        /// before the view has a size.
        static func metersPerPoint(of mapView: MKMapView) -> Double? {
            guard mapView.bounds.width > 0 else { return nil }
            let rect = mapView.visibleMapRect
            let metersPerMapPoint = MKMetersPerMapPointAtLatitude(mapView.centerCoordinate.latitude)
            return rect.size.width * metersPerMapPoint / Double(mapView.bounds.width)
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
