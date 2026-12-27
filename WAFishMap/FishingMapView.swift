import MapKit
import SwiftUI

struct FishingMapView: View {
    @ObserveInjection var redraw
    @State private var model = FishingMapModel()
    @Environment(\.openURL) private var openURL
    @State private var location = LocationProvider()
    /// Date/time the user is planning for. Defaults to now; the month drives ratings.
    @State private var planDate = UITestSeam.initialPlanDate
    /// `nil` is All species (best in the area). Exact name from the guide otherwise.
    @State private var selectedSpecies: String?
    @State private var showHeat = false
    @State private var showRivers = false
    /// The one open spotlight selection: an area, a river, a lake or a pin.
    @State private var selection: SpotlightSelection?
    /// The pin tapped inside a lit area, river or lake. The selection stays open
    /// and its card switches to this site.
    @State private var focusedPinID: String?
    /// What `selection` lights. Held rather than derived: resolving walks every
    /// site, and the body re-runs on each camera move.
    @State private var spotlight: SpotlightState?
    /// The map's scale at the current zoom, nil until it first reports. It sizes
    /// a pin's clear circle, so only a pin selection reads it.
    @State private var metersPerPoint: Double?
    /// The docked card's measured height, which the map keeps clear.
    @State private var cardHeight: CGFloat = 0
    /// The card's frame on screen, which the pin's label must stay off.
    @State private var cardFrame: CGRect = .zero
    @State private var viewport: SpotlightViewport?
    @State private var tooltipHeight: CGFloat = 60
    @Environment(\.dynamicTypeSize) private var textSize
    @State private var showDisclaimer = false
    @State private var heatZones: [HeatZone] = []
    /// Camera altitude in meters; starts far out so area labels stay hidden until the
    /// first camera event. Below the threshold the "MA n" capsules stop overlapping.
    @State private var cameraDistance: Double = .greatestFiniteMagnitude
    private static let areaLabelMaxDistance: Double = 600_000
    /// Grid cell size, in degrees, for the density overlay. A fixed size cannot
    /// work at every zoom: 0.15 was a chessboard up close, and 0.06 was specks
    /// from statewide. Coarser as the camera pulls back keeps the cell roughly
    /// the same size on screen.
    private static func heatCellDegrees(_ distance: Double) -> Double {
        switch distance {
        case ..<120_000: 0.05
        case ..<400_000: 0.10
        default: 0.20
        }
    }
    /// Where the user is looking; drives the sun-time math. Statewide the east-west
    /// sunrise spread is ~10 minutes, so camera-center precision is plenty.
    @State private var cameraCenter = MapScope.cameraCenter
    /// Set once the user pans or zooms. A fix that lands afterwards must not yank
    /// the camera out from under them.
    @State private var userMovedCamera = false
    @State private var showPlanPicker = false
    /// A one-shot camera move handed to the representable (the recentre-on-fix
    /// ease). MapKit's own delegate reports real pan/pinch touches, so the
    /// three-phase `CameraGuardPhase` machine this replaced is gone.
    @State private var focusRegion: MKCoordinateRegion?
    /// A one-shot recentre request; the representable resolves the coordinate
    /// because only it can read the map's live user location.
    @State private var recenterRequested = false
    /// Washington's bounding box. A fix outside it belongs to someone travelling,
    /// and centring there would show an empty map — the data is statewide only.
    private static let stateBounds = (
        minLat: 45.5, maxLat: 49.1, minLon: -124.9, maxLon: -116.9
    )
    private static func isInWashington(_ c: CLLocationCoordinate2D) -> Bool {
        (stateBounds.minLat...stateBounds.maxLat).contains(c.latitude)
            && (stateBounds.minLon...stateBounds.maxLon).contains(c.longitude)
    }
    @Environment(\.horizontalSizeClass) private var sizeClass

    /// POIs worth showing an angler (instead of hiding all landmarks).
    private let landmarkCategories: [MKPointOfInterestCategory] = [
        .marina, .park, .campground, .nationalPark, .parking, .publicTransport, .gasStation
    ]

    /// Month from the selected plan date drives every rating on the map. Pacific,
    /// matching `TidePredictionsView`/`DaylightView` — the map's own solar and
    /// tide math must key off the same local day, not the device's time zone.
    private var currentMonth: Int {
        UITestSeam.planMonth ?? Calendar.pacific.component(.month, from: planDate)
    }

    /// Day of the month from the plan date, paired with `currentMonth` to place
    /// a reading in the right row of a river's day-of-year table.
    private var currentDay: Int {
        Calendar.pacific.component(.day, from: planDate)
    }

    /// Year from the plan date — drives odd/even-year species (Pink Salmon) via
    /// `model.setPlanYear`. Same Pacific rule as `currentMonth`/`currentDay`.
    private var currentYear: Int {
        PlanClock.year(for: planDate)
    }

    private var timeOfDay: TimeOfDay {
        if let solar = SolarTimes.compute(on: planDate, at: cameraCenter, calendar: .pacific) {
            return TimeOfDay(date: planDate, solar: solar)
        }
        return TimeOfDay(hour: Calendar.pacific.component(.hour, from: planDate))
    }

    var body: some View {
        FishingMapRepresentable(
            annotations: showsPins ? siteAnnotations : [],
            fitAnnotations: siteAnnotations,
            areas: model.marineAreas,
            areaColors: areaColors,
            protectedAreas: model.protectedAreas,
            heatZones: heatZones,
            rivers: model.rivers,
            riverColors: riverColors,
            showRivers: showRivers,
            showHeat: heatVisible,
            showAreaLabels: cameraDistance < Self.areaLabelMaxDistance,
            pointsOfInterest: landmarkCategories,
            selectedID: mapPinBinding,
            cameraDistance: $cameraDistance,
            cameraCenter: $cameraCenter,
            userMovedCamera: $userMovedCamera,
            focusRegion: $focusRegion,
            recenterRequested: $recenterRequested,
            locationFix: location.fix,
            spotlight: spotlight,
            onMetersPerPoint: { metersPerPoint = $0 },
            bottomInset: selection == nil ? 0 : cardHeight + 16,
            onTapLit: { focusedPinID = nil },
            onViewport: { viewport = $0 },
            onSelect: { apply(selectionState.afterSelect($0)) },
            onDismissSelection: { apply(selectionState.afterDismiss()) }
        )
        // Before ignoring the safe area, so it shares the map's coordinates.
        .overlay { tooltipOverlay }
        .ignoresSafeArea()
        // Custom rather than `showsUserTrackingButton` (iOS 17+): that control
        // cycles follow/heading tracking modes, and this one is a single tap to a
        // fixed zoom that also marks the camera as user-claimed. The compass is
        // native (`showsCompass`).
        // The card replaces the map's controls while a selection is open.
        .overlay(alignment: .topTrailing) {
            if selection == nil { recenterButton }
        }
        .safeAreaInset(edge: .top) {
            if selection == nil {
                VStack(alignment: .leading, spacing: 4) {
                    dateControl
                    notices
                }
            }
        }
        .overlay { cardOverlay }
        .animation(.easeInOut(duration: 0.2), value: selection != nil)
        .sensoryFeedback(.selection, trigger: selection) { _, new in new != nil }
        .overlay {
            // Total load failure (no live data, no bundled sample): the kit's
            // empty-state pattern instead of a bare caption in the status bar.
            if !model.isLoading && model.accessSites.isEmpty {
                ContentUnavailableView {
                    Label("No fishing data", systemImage: "wifi.slash")
                } description: {
                    Text(model.statusMessage)
                } actions: {
                    Button("Try Again") {
                        Task {
                            model.isLoading = true
                            await model.load()
                            recomputeHeatZones()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))
                .padding(40)
            }
        }
        .task {
            // Before anything that could move the camera. Setting
            // userMovedCamera suppresses the ease onto the location fix, which
            // is the thing that made two screenshot runs incomparable.
            if let pinned = UITestSeam.region {
                focusRegion = MKCoordinateRegion(
                    center: CLLocationCoordinate2D(latitude: pinned.latitude,
                                                   longitude: pinned.longitude),
                    span: MKCoordinateSpan(latitudeDelta: pinned.span,
                                           longitudeDelta: pinned.span))
                userMovedCamera = true
            }
            location.requestIfNeeded()
            // Before `load`: it publishes the guide ahead of its network awaits.
            model.setPlanYear(currentYear)
            await model.load()
            if let initial = model.initialSelection {
                apply(SpotlightSelectionState(selection: initial.selection, focusedPinID: initial.focusedPinID))
            }
            recomputeHeatZones()
        }
        .onChange(of: heatVisible) { recomputeHeatZones() }
        .onChange(of: Self.heatCellDegrees(cameraDistance)) { recomputeHeatZones() }
        .onChange(of: currentMonth) { recomputeHeatZones() }
        .onChange(of: currentYear) {
            model.setPlanYear(currentYear)
            recomputeHeatZones()
        }
        .onChange(of: selectedSpecies) { recomputeHeatZones() }
        .onChange(of: selection) {
            refreshSpotlight()
            announceSelection()
        }
        .onChange(of: metersPerPoint) {
            if case .pin? = selection { refreshSpotlight() }
        }
        .onChange(of: spotlightInputs) { refreshSpotlight() }
        .onChange(of: location.fix?.latitude) { recenterOnFixIfAppropriate() }
    }

    /// Pulled back far enough, individual pins are an unreadable mass and the
    /// density overlay takes over. With heat switched off the pins stay, grouped
    /// by MapKit's clustering.
    private var showsPins: Bool {
        MapDetailLevel.showsPins(atCameraDistance: cameraDistance)
    }

    /// The user's toggle, plus the forced-on case where pins are hidden.
    /// Flow colour per river. A river with no gauge, or a gauge that reported
    /// nothing today, is simply absent here and draws neutral — the map never
    /// invents a reading to fill a gap.
    private var riverColors: [String: Color] {
        guard showRivers else { return [:] }
        return model.riverRatings(month: currentMonth, day: currentDay)
            .mapValues(\.color)
    }

    private var heatVisible: Bool {
        MapDetailLevel.showsHeat(userEnabled: showHeat, atCameraDistance: cameraDistance)
    }

    /// Sites and piers as MapKit annotations, ratings resolved up front.
    private var siteAnnotations: [SiteAnnotation] {
        model.accessSites.map {
            SiteAnnotation(site: $0, rating: rating(for: $0),
                           closurePlausible: model.closurePlausible(for: $0, month: currentMonth, species: selectedSpecies))
        }
            + model.piers.map {
                SiteAnnotation(pier: $0, rating: rating(for: $0),
                               closurePlausible: model.closurePlausible(for: $0, month: currentMonth, species: selectedSpecies))
            }
    }

    private var areaColors: [String: Color] {
        var colors: [String: Color] = [:]
        for area in model.marineAreas { colors[area.id] = color(forArea: area) }
        return colors
    }

    // MARK: Rating → color (nil rating renders neutral gray)

    private func color(forArea area: MarineArea) -> Color {
        (model.guide?.area(named: area.areaName)?.rating(inMonth: currentMonth, species: selectedSpecies)?.color) ?? DS.Rating.unrated
    }

    private func color(forSite site: AccessSite) -> Color {
        rating(for: site)?.color ?? DS.Rating.unrated
    }

    // MARK: Heat zones (density of good-rated spots, cold→hot)

    /// Cached in state; zones only change with the toggle, the plan month, the
    /// species filter, a data load, or the camera-distance band.
    private func recomputeHeatZones() {
        guard heatVisible else {
            heatZones = []
            return
        }
        var points: [(coord: LonLat, weight: Double)] = []
        for site in model.accessSites {
            points.append((site.coordinate, heatWeight(rating(for: site))))
        }
        for pier in model.piers {
            points.append((pier.coordinate, heatWeight(rating(for: pier))))
        }
        heatZones = HeatMap.zones(points: points, cellDegrees: Self.heatCellDegrees(cameraDistance))
    }

    /// Density counts every spot; better-rated spots weigh more so hot zones favor quality.
    private func heatWeight(_ rating: FishingRating?) -> Double {
        switch rating {
        case .excellent: 2.0
        case .good: 1.6
        case .fair: 1.2
        default: 1.0
        }
    }

    /// Ease to the user once, and only when it helps: a fix outside Washington
    /// would frame an empty map, and a user who has already moved the camera has
    /// said where they want to be. So has one with a card open: a pin already in
    /// view moves nothing, so `userMovedCamera` alone would let the fix pull away.
    private func recenterOnFixIfAppropriate() {
        guard !userMovedCamera, selection == nil,
              let fix = location.fix, Self.isInWashington(fix) else { return }
        focusRegion = MKCoordinateRegion(
            center: fix,
            span: MKCoordinateSpan(latitudeDelta: 0.9, longitudeDelta: 0.9)
        )
    }

    /// Drawn at 36pt so it stays small chrome over the map; touched at 44pt,
    /// the same split `MarkerMetrics` makes for pins. The padding shrinks by
    /// the 4pt the target grows on each side, so the drawing does not move.
    private var recenterButton: some View {
        Button {
            recenterRequested = true
        } label: {
            Image(systemName: "location.fill")
                .font(.system(size: 15, weight: .medium))
                .frame(width: 36, height: 36)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                .frame(width: MarkerMetrics.minimumTapTarget, height: MarkerMetrics.minimumTapTarget)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Center on my location")
        .accessibilityIdentifier("recenterButton")
        .padding(.trailing, 6)
        .padding(.top, 2)
    }

    // MARK: Selection

    private var selectionState: SpotlightSelectionState {
        SpotlightSelectionState(selection: selection, focusedPinID: focusedPinID)
    }

    private func apply(_ state: SpotlightSelectionState) {
        selection = state.selection
        focusedPinID = state.focusedPinID
    }

    /// MapKit's own selection of a pin, in and out. Only a selection writes; see
    /// `afterMapKitPin` for why a deselect does not.
    private var mapPinBinding: Binding<String?> {
        Binding(
            get: { selectionState.mapPinID },
            set: { id in
                guard id != selectionState.mapPinID else { return }
                apply(selectionState.afterMapKitPin(id, spotlight: spotlight))
            }
        )
    }

    /// What `spotlight` depends on besides the selection: the data being lit.
    private var spotlightInputs: [Int] {
        [model.marineAreas.count, model.rivers.count, model.lakes.count,
         model.accessSites.count, model.piers.count, model.siteLake.count]
    }

    private func refreshSpotlight() {
        spotlight = selection.flatMap { model.spotlight(for: $0, metersPerPoint: metersPerPoint) }
    }

    private func announceSelection() {
        guard let selection, let spotlight,
              let data = CardData.make(.selection(selection), members: spotlight.memberIDs, model: model,
                                       planDate: planDate, filter: selectedSpecies) else { return }
        UIAccessibility.post(notification: .announcement, argument: SpotlightAnnouncement.text(
            name: data.title, selection: selection, sites: spotlight.memberIDs.count))
    }

    // MARK: Card

    @ViewBuilder private var cardOverlay: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                if let subject = CardSubject.of(selection: selection, focusedPinID: focusedPinID),
                   let data = CardData.make(subject, members: spotlight?.memberIDs ?? [], model: model,
                                            planDate: planDate, filter: selectedSpecies) {
                    SelectionCard(
                        data: data, guide: model.guide, planDate: planDate,
                        stats: data.river.flatMap { model.stats(for: $0) },
                        flow: data.river.flatMap { model.flow(for: $0) },
                        flowsLoaded: model.riverFlowsLoaded,
                        backTitle: backTitle(for: subject),
                        onBack: { focusedPinID = nil },
                        onClose: { apply(selectionState.afterDismiss()) },
                        // As tall as the longest usual page, the rules text.
                        // The floor keeps the Apple Weather mark and link in
                        // view on a small phone, and large text needs most of
                        // the screen to be readable. Above the default text
                        // size the section row would push the mark out, so the
                        // card grows by that row.
                        height: textSize.isAccessibilitySize
                            ? geometry.size.height * 0.75
                            : max(geometry.size.height * 0.42, 330) + (textSize > .large ? 44 : 0))
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { cardHeight = $0 }
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { cardFrame = $0 }
                    .padding(.horizontal, 8)
                    .id(subject)
                    .transition(.opacity)
                    .padding(.bottom, 8)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        }
    }

    @ViewBuilder private var tooltipOverlay: some View {
        GeometryReader { geometry in
            // At accessibility sizes the label is as big as the card, which
            // already names the spot.
            if !textSize.isAccessibilitySize,
               case .site? = CardSubject.of(selection: selection, focusedPinID: focusedPinID),
               let id = focusedPinID, let viewport,
               let pin = siteAnnotations.first(where: { $0.id == id }) {
                let origin = geometry.frame(in: .global).origin
                let placement = TooltipPlacer.place(
                    pin: viewport.pin, obstacles: viewport.obstacles,
                    dockedCard: cardFrame.offsetBy(dx: -origin.x, dy: -origin.y),
                    screen: CGRect(x: geometry.safeAreaInsets.leading, y: geometry.safeAreaInsets.top,
                                   width: geometry.size.width - geometry.safeAreaInsets.leading
                                       - geometry.safeAreaInsets.trailing,
                                   height: geometry.size.height - geometry.safeAreaInsets.top
                                       - geometry.safeAreaInsets.bottom),
                    tooltipSize: CGSize(width: PinTooltip.width, height: tooltipHeight),
                    gap: PinTooltip.gap)
                PinTooltip(name: pin.title ?? "", kind: pin.kind.spokenName, rating: pin.rating,
                           isClosed: pin.isClosed, side: placement.side, pointerX: placement.pointerX)
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { tooltipHeight = $0 }
                    .offset(x: placement.frame.minX, y: placement.frame.minY)
                    .allowsHitTesting(false)
            }
        }
    }

    private func backTitle(for subject: CardSubject) -> String? {
        guard case .site(_, let parent) = subject else { return nil }
        switch parent {
        case .area(let id): return "Marine Area \(id)"
        case .river(let id): return model.rivers.first { $0.id == id }?.name
        case .lake(let id): return model.lakes.first { $0.id == id }?.name
        case .pin: return nil
        }
    }

    private func rating(for site: AccessSite) -> FishingRating? {
        model.rating(for: site, month: currentMonth, species: selectedSpecies)
    }

    private func rating(for pier: FishingPier) -> FishingRating? {
        model.rating(for: pier, month: currentMonth, species: selectedSpecies)
    }

    private var dateControl: some View {
        // The compact DatePicker's date and time pills ignore controlSize, so on
        // an iPhone one row overflowed the screen and pushed the card off both
        // edges. Measured against actual width, not size class: narrow regular
        // contexts (iPad split view, Mac windows) need the two-row form too.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                planPicker
                speciesMenu()
                riversToggle
                if MapLayers.heatEnabled { heatToggle }
                Spacer(minLength: 4)
                timeOfDayHint
                nowButton
                infoButton
            }
            // A phone keeps one row by going to icons. It gives up the light
            // hint (also in the info popover) before taking a second row.
            compactRow(showsHint: true)
            compactRow(showsHint: false)
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 10) {
                    planPicker
                    Spacer(minLength: 4)
                    nowButton
                    infoButton
                }
                HStack(spacing: 10) {
                    speciesMenu()
                    riversToggle
                    if MapLayers.heatEnabled { heatToggle }
                    Spacer(minLength: 4)
                    timeOfDayHint
                }
            }
            // At accessibility text sizes two rows run off both edges, so
            // each wide control takes a row of its own.
            VStack(alignment: .leading, spacing: 6) {
                planPicker
                HStack(spacing: 10) {
                    nowButton
                    infoButton
                    Spacer(minLength: 4)
                    timeOfDayHint
                }
                speciesMenu()
                riversToggle
                if MapLayers.heatEnabled { heatToggle }
            }
        }
        .font(DS.TypeScale.legend)
        .controlSize(.small)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .frame(maxWidth: sizeClass == .regular ? 560 : .infinity, alignment: .leading)
        .modifier(GlassCard())
        .padding(sizeClass == .regular ? 12 : 8)
    }

    private func compactRow(showsHint: Bool) -> some View {
        HStack(spacing: 8) {
            planPicker
            nowButton
            // A chosen species stays named, cut short if need be: an icon alone
            // would hide what the map is filtered to.
            if selectedSpecies == nil {
                speciesMenu().labelStyle(.iconOnly)
            } else {
                speciesMenu(maxWidth: 120)
            }
            riversToggle.labelStyle(.iconOnly)
            if MapLayers.heatEnabled { heatToggle.labelStyle(.iconOnly) }
            Spacer(minLength: 0)
            if showsHint { timeOfDayHint.labelStyle(.iconOnly) }
            infoButton
        }
    }

    /// One button that says when, and opens the picker when asked.
    ///
    /// This was a compact `DatePicker`, whose date and time pills ignore
    /// `controlSize` -- the comment on `dateControl` records that they
    /// overflowed an iPhone row and forced the whole bar onto two lines. One
    /// control fits, which is where most of the reclaimed height comes from.
    ///
    /// The symbol that used to sit beside it moved into `timeOfDayHint`; two
    /// copies of the same sun/moon glyph in one bar was the header spending
    /// width to say the same thing twice.
    private var planPicker: some View {
        Button { showPlanPicker.toggle() } label: {
            Label(Self.planLabel(planDate), systemImage: "calendar")
                .labelStyle(.iconOnly)
                .font(DS.TypeScale.control)
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
        .fixedSize()
        .accessibilityLabel("Plan for \(Self.planLabel(planDate))")
        .accessibilityHint("Opens a date and time picker")
        .accessibilityIdentifier("planDateButton")
        .popover(isPresented: $showPlanPicker, arrowEdge: .top) {
            DatePicker("Plan for", selection: $planDate)
                .datePickerStyle(.graphical)
                .labelsHidden()
                .padding()
                .frame(minWidth: 320)
                .presentationCompactAdaptation(.popover)
        }
    }

    /// "Sep 20, 2:33 AM" -- spoken by VoiceOver for the icon-only button, so
    /// it must carry both halves.
    static func planLabel(_ date: Date, calendar: Calendar = .pacific) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.calendar = calendar
        f.timeZone = calendar.timeZone
        f.dateFormat = "MMM d, h:mm a"
        return f.string(from: date)
    }

    /// One chip: glyph and word, nothing else.
    ///
    /// This used to carry `lightHint` as a second line -- a full sentence
    /// across the top of a map whose whole job is the map. The sentence is not
    /// wrong, it is just not worth a permanent line of chrome, so it moved to
    /// the info popover where a reader goes when they want the explanation.
    private var timeOfDayHint: some View {
        Label(timeOfDay.label, systemImage: timeOfDay.symbol)
            .font(DS.TypeScale.control)
            .foregroundStyle(timeOfDay.isPrimeLight ? .green : .secondary)
            .fixedSize()
            .accessibilityLabel("\(timeOfDay.label). \(timeOfDay.lightHint)")
    }

    private var nowButton: some View {
        Button("Now") { planDate = Date() }
            .font(DS.TypeScale.control)
            .buttonStyle(.bordered)
            .fixedSize()
    }

    private func speciesMenu(maxWidth: CGFloat? = nil) -> some View {
        Menu {
            Button("All species") { selectedSpecies = nil }
            Divider()
            ForEach(model.guide?.speciesNames ?? [], id: \.self) { name in
                Button(name) { selectedSpecies = name }
            }
        } label: {
            Label(selectedSpecies ?? "All species", systemImage: "fish")
                .font(DS.TypeScale.control)
                .lineLimit(1)
        }
        .fixedSize(horizontal: maxWidth == nil, vertical: true)
        .frame(maxWidth: maxWidth)
        // Same pill as the date and Now: a bare-text menu between two pills
        // read as a different kind of thing, and in dark it was the faintest
        // text on the bar.
        .menuStyle(.button)
        .buttonStyle(.bordered)
        .controlSize(.small)
    }

    /// Toggle, not button: the on-state is a fill, and assistive tech can read
    /// whether the layer is showing.
    private var riversToggle: some View {
        Toggle(isOn: $showRivers) {
            Label("Rivers", systemImage: "water.waves")
                .font(DS.TypeScale.control)
        }
        .toggleStyle(LayerToggleStyle(onFill: DS.Chrome.riversOn))
        .fixedSize()
        .accessibilityIdentifier("riversToggle")
    }

    private var heatToggle: some View {
        Toggle(isOn: $showHeat) {
            Label("Heat", systemImage: showHeat ? "flame.fill" : "flame")
                .font(DS.TypeScale.control)
        }
        // The overlay's violet family: orange is the Good rating.
        .toggleStyle(LayerToggleStyle(onFill: DS.Chrome.heatOn))
        .fixedSize()
        .accessibilityIdentifier("heatToggle")
    }

    private var infoButton: some View {
        Button { showDisclaimer.toggle() } label: {
            Image(systemName: "info.circle")
                .font(.body)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .accessibilityLabel("About this guidance")
        .accessibilityHint("Opens guidance disclaimer and WDFW link")
        .accessibilityIdentifier("guidanceInfoButton")
        .popover(isPresented: $showDisclaimer, arrowEdge: .top) {
            // Scrolls only when the text is too large for the screen.
            ViewThatFits(in: .vertical) {
                guidanceNote
                ScrollView { guidanceNote }
                    .scrollIndicatorsFlash(onAppear: true)
            }
            // Fixed, not a maximum: the popover takes its height from this width.
            .frame(width: 280)
            .presentationCompactAdaptation(.popover)
        }
    }

    private var guidanceNote: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Tap a launch for what's biting. Guidance only — verify seasons in the Fish Washington app.")
                .font(.caption)
                .fixedSize(horizontal: false, vertical: true)
            RatingLegend()
                .accessibilityIdentifier("ratingKey")
            // Was a permanent line in the header. It belongs where
            // someone has asked for an explanation.
            Label(timeOfDay.lightHint, systemImage: timeOfDay.symbol)
                .font(.caption)
                .foregroundStyle(timeOfDay.isPrimeLight ? .green : .secondary)
            Text("Not for navigation or safety decisions.")
                .font(.caption)
                .foregroundStyle(.secondary)
            if let urlString = model.guide?.wdfwURL, let url = URL(string: urlString) {
                Link(destination: url) {
                    Label("Verify seasons & limits at WDFW", systemImage: "exclamationmark.shield")
                        .font(.caption.weight(.semibold))
                }
                .accessibilityIdentifier("wdfwLink")
            }
        }
        .padding()
    }

    /// Under the top card, and only when there is something to say: the load
    /// is still running, the data is not the full live set, or location is off.
    @ViewBuilder private var notices: some View {
        if model.showsStatusLine {
            HStack(spacing: 6) {
                if model.isLoading {
                    ProgressView()
                        .controlSize(.mini)
                }
                Text(model.statusMessage)
                    .font(DS.TypeScale.legend)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            .background(.regularMaterial, in: Capsule())
            .padding(.horizontal, sizeClass == .regular ? 12 : 8)
        }
        // Follows what is drawn, not the toggle: a rating legend over a heat
        // map lies. Never true while `MapLayers.heatEnabled` is off.
        if heatVisible {
            HeatLegend()
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(.regularMaterial, in: Capsule())
                .padding(.horizontal, sizeClass == .regular ? 12 : 8)
        }
        if location.isDenied {
            Button {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    openURL(url)
                }
            } label: {
                Label("Location is off — turn it on in Settings", systemImage: "location.slash")
                    .font(DS.TypeScale.legend)
            }
            .buttonStyle(.borderless)
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            .background(.regularMaterial, in: Capsule())
            .padding(.horizontal, sizeClass == .regular ? 12 : 8)
        }
    }
}

/// Floating chrome card: Liquid Glass where available, material fallback earlier.
/// Rounded on both size classes so the bars float over the map instead of
/// spanning edge-to-edge on iPhone.
struct GlassCard: ViewModifier {
    /// Between the glass and the content, for a card that is read, not glanced at.
    let fill: Color
    @Environment(\.colorSchemeContrast) private var contrast

    init(fill: Color = .clear) { self.fill = fill }

    func body(content: Content) -> some View {
        // Increase Contrast: nothing of the map behind the words.
        if contrast == .increased {
            content.background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 14))
        } else if #available(iOS 26.0, *) {
            content.background(fill, in: .rect(cornerRadius: 14))
                .glassEffect(.regular, in: .rect(cornerRadius: 14))
        } else {
            content.background(fill, in: RoundedRectangle(cornerRadius: 14))
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
        }
    }
}

/// Cold-to-hot key shown while the heat overlay is on; mirrors ColorRamp.densityFill's ramp.
private struct HeatLegend: View {
    @ObserveInjection var redraw
    var body: some View {
        HStack(spacing: 6) {
            Text("Fewer").font(DS.TypeScale.legend).foregroundStyle(.secondary)
            // Discrete swatches, one per band, because that is exactly what the
            // map draws — a continuous gradient promised a precision the banded
            // fills do not have.
            HStack(spacing: 2) {
                ForEach(0..<ColorRamp.densityBandCount, id: \.self) { band in
                    Rectangle()
                        .fill(ColorRamp.densityFill(band: band))
                        .frame(width: 20, height: 8)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 2))
            Text("More").font(DS.TypeScale.legend).foregroundStyle(.secondary)
            Text("· density of well-rated spots").font(DS.TypeScale.legend).foregroundStyle(DS.Ink.fineprint)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Heat map key: darker cells have more well-rated spots")
    }
}
