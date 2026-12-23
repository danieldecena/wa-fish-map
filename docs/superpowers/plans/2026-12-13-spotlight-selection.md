# Spotlight Selection Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Selecting a marine area, river, lake or pin dims the map, keeps the selection lit, fits the camera, and shows a small docked card (plus a pin tooltip inside a lit selection) in place of the detail sheets and the top and bottom cards.

**Architecture:** A pure selection model decides the lit shape, the members and what is dimmed. `FishingMapRepresentable` draws the dim, outline and glow as overlays and fades non-member pins. Two pure helpers (card pager, tooltip placement) are built and unit-tested before any SwiftUI view uses them. The cards are SwiftUI views layered over the map, so the map keeps taking touches. The spike branch `origin/spike/spotlight-dim` proved the rendering and is reference only: nothing is merged from it and nothing is removed from it.

**Tech Stack:** Swift 6 / SwiftUI, MapKit (`MKMapView` via `UIViewRepresentable`), Swift Testing for unit tests, XCUITest for on-screen checks, iOS 18 target on the Xcode 26 toolchain.

**Spec:** `docs/superpowers/specs/2026-12-13-spotlight-selection-design.md` (its "Decisions on the Mac" section overrides earlier sections; where the spec and `docs/HANDOFF-2026-12-13.md` differ, the spec wins). Mockups are out of date (open item below).

## Open decisions for Daniel (blocks marked by task number)

From the spec's Open items:

1. **Camera on dismiss:** stay where the fit left it, or return to where it was before (the spike does the second). Blocks Task 7 (dismiss half only; build "stay" behind one constant until answered).
2. **Kingston Public Pier:** sits on Area 9's edge but `MarineArea.matching` assigns it to Area 10, so it fades when Area 9 is lit. Correct or a data bug. Blocks nothing in code; changes the expected result of the manual check in Task 6.
3. **Mockup canvas is stale** (phone-chat design). Blocks the visual sign-off in Task 19 only.
4. **Species note off the card:** dropped, or behind a tap on the species page. Blocks Task 10 (ships "dropped", the spec default, until answered).
5. **A river sheet and a Heat-on screenshot from build 10.** The river sheet blocks the visual checks in Tasks 5 (river, muted basemap under the dim) and 11 (river pages). The Heat-on screenshot no longer blocks anything while the heat switch (Task 0, spec decision 16) is off.
6. **Lake polygons: bundled or not.** Blocks the lake outline only. The plan draws a circle (Task 5) as the spec's table says.

Found while reading the code (not in the spec):

7. **How is a lake selected?** No lake overlay or lake pin exists: `Resources/lakes.json` is points with no map presence. Options: (a) tapping a lake's ramp pin selects the pin only and the lake is never selectable until D6 lands; (b) a ramp pin tap selects its lake first, with the pin as a second tap. The spec says lakes are selectable but not by what. Blocks Tasks 2, 4 and 5 (lake part). Default if unanswered: (a), lake code built and unit-tested but reachable only through the test seam.
8. **Lake membership rule.** The spec says "curated `waterbodySites`". That list holds five waterbodies (Potholes Reservoir, Moses Lake, Banks Lake, Billy Clapp Lake, Skagit River) and its keys are not `Lake.id`s. The app's real lake link is `FishingMapModel.siteLake` (`Lake.match`). Default: members are sites where `siteLake[site.id] == lake`. Blocks Task 1.
9. **iPad:** today the detail is a trailing `.inspector` (`AdaptiveDetail` in `FishingMapView.swift`). Options: same floating cards on iPad (Recommended, one behaviour), or keep the inspector on iPad and light the map beside it. Blocks Task 16.
10. **Tooltip fallback tie rule.** "Fewest pins covered, never a lit one before a dimmed one" can mean total first or lit first. Default: fewest total, ties go to fewer lit. Blocks nothing; pinned by a test in Task 13.
11. **Statewide view with Heat hidden.** Today pins vanish past 400 km (`MapDetailLevel.pinMaxDistance`) because the heat overlay takes over. With heat off (Task 0) the far-out view shows only area fills and no sites at all, which the spec does not address. Default: leave it (the area fills carry the statewide picture and the pin mass was unreadable). Alternative: raise or remove the pin cutoff while heat is off. Blocks nothing; Task 0 records the behaviour and the screenshot to look at.

12. Where the Rivers switch, the colour key and the info (disclaimer) button
    live once the bottom card is removed (spec decision 17). Proposed: one
    small corner button opening a menu with all three. Blocks Task 0b, and
    Task 8 (which then hides that button, not the bottom card).

**Answered by Daniel, 2026-12-13 (spec decisions 17 to 19):** D1 return to
where it was. D2 leave Kingston with Area 10. D4 note dropped. D7 option (a).
D9 same floating cards on iPad. D11 leave it until seen in the simulator.
D12: the colour key and the disclaimer go in the detail card (Rules and
sources page); the Rivers switch moves to the top card (Claude's call, to
confirm); Task 0b builds that instead of a corner button, and must reword the
App Review notes to say where the key now is.

## Global Constraints

- Ratings are always also written as a word. Colour alone never carries a rating (also on the tooltip and the glance rows).
- River flow cannot reach Prime. Nothing here touches `RiverFlowStats` or `riverRatings`.
- The selection outline and ring are white on a dark casing: never a rating colour, never the accent (the accent is orange-brown in both appearances: `AccentColor.colorset` #AE5133 light, #E0885C dark, and orange is also the Good rating).
- Guidance, not regulation. Ratings are seasonal timing, never a claim a fishery is open. Note scope holds (`NoteScopeTests`).
- Every card page carries the WDFW shield button; every card has a Rules and sources page, always last, with the WDFW link, guidance text and updated date.
- WeatherKit attribution (App Review 5.2.5): the Apple Weather mark (`weatherAttribution`) and the legal link (`weatherLegalLink`) stay beside the forecast in every state, including the out-of-range state. Reuse `PlanWeatherView` unchanged.
- Apple's "Legal" link on the map stays visible and uncovered while a card is open.
- No emoji; plain ASCII in code comments, copy and docs. Match existing file style; comment only non-obvious reasoning.
- Changes go through branch `spotlight-selection` and a PR into `main`; Daniel merges. No `--no-verify`. Commit after each task with an explicit pathspec and the trailer `Co-Authored-By: Claude <noreply@anthropic.com>`.
- Build and test through the `ios-build` skill and `scripts/run_sim.sh`; unit only with `-testPlan WAFishMapUnit`. Never take an exit status through a pipe: redirect to a file and read `rc=$?`. Watch each new test fail before trusting its pass. The xcodeproj uses synchronized folders, so new files under `WAFishMap/` and the test targets need no project edits.

## File structure

- Create `WAFishMap/Models/MapLayers.swift`: the one heat switch (Task 0).
- Create `WAFishMap/Models/SpotlightSelection.swift`: selection enum, lit shape, members, dimmed predicate, circle ring helper (pure).
- Create `WAFishMap/Models/AreaHitTest.swift`: tap point to marine area (pure).
- Create `WAFishMap/Models/SpotlightCamera.swift`: fit decision (pure).
- Create `WAFishMap/Models/CardPager.swift`: content rows to pages (pure). Create `WAFishMap/Models/CardContent.swift`: builds rows from the guide, area, river, site (pure).
- Create `WAFishMap/Models/TooltipPlacement.swift`: placement function (pure).
- Create `WAFishMap/Map/SpotlightOverlays.swift`: overlay and renderer classes (dim, outline, glow, river casing).
- Create `WAFishMap/Spotlight/SelectionCard.swift`, `CardPageViews.swift`, `PinTooltip.swift`: SwiftUI views.
- Modify `WAFishMap/Map/FishingMapRepresentable.swift`, `WAFishMap/Map/AnnotationViews.swift`, `WAFishMap/FishingMapView.swift`, `WAFishMap/UITestSeam.swift`, `WAFishMap/Services/FishingMapModel.swift` (seam preselect only).
- Tests: new files in `WAFishMapTests/` for each pure type; `WAFishMapUITests/SpotlightUITests.swift`; rewrite `WAFishMapUITests/GuidanceOnEverySheetUITests.swift`.

---

### Task 0: One switch hides the heat map app-wide (spec decision 16)

Independent of everything below; do it first and land it on its own commit. Nothing is deleted: `HeatMap`, `HeatZone`, `HeatLegend`, `ColorRamp.densityFill`, `DS.Chrome.heatOn` and `DS.Overlay.density` all stay.

**Files:** Create `WAFishMap/Models/MapLayers.swift`; Modify `WAFishMap/Models/MapDetailLevel.swift`, `WAFishMap/FishingMapView.swift`, `WAFishMapTests/MapDetailLevelTests.swift`, `WAFishMapUITests/MapChromeUITests.swift`, `docs/app-store/listing-draft.md`, `scripts/app_store_screenshots.sh`.

**Interfaces:**
- Produces `enum MapLayers { static let heatEnabled = false }` (the single constant) and `MapDetailLevel.showsHeat(userEnabled:atCameraDistance:enabled: Bool = MapLayers.heatEnabled) -> Bool`, which returns false at every distance when `enabled` is false. This kills the forced-on far-out case in one place, because `FishingMapView.heatVisible` is the only caller and feeds `showHeat`, `recomputeHeatZones()` (its `guard heatVisible` then empties `heatZones`) and the legend choice.

- [ ] **Step 1: Failing tests first.** In `MapDetailLevelTests`, add `heatIsOffAtEveryDistanceWhileTheSwitchIsOff` (distances 5_000, 399_999, 400_000, `.greatestFiniteMagnitude`, with `userEnabled` both true and false, `enabled: false`: all false). Run it, watch it fail (parameter does not exist), then implement.
- [ ] **Step 2: Wire the view.** `heatVisible` already routes through `MapDetailLevel.showsHeat`, so zones, the muted-basemap trigger (`parent.showHeat || parent.showRivers`) and the legend (`heatVisible ? HeatLegend : RatingLegend`) follow with no further change. Wrap the Heat `Toggle` (identifier `heatToggle`) in `if MapLayers.heatEnabled`. Keep the `@State showHeat`, `heatCellDegrees` and the `.onChange` hooks untouched.
- [ ] **Step 3: Reference sweep.** Grep results of `WAFishMapTests`, `WAFishMapUITests`, `docs/app-store` (and the screenshot script) for "heat", with the decision for each:

| Reference | Decision |
| --- | --- |
| `WAFishMapTests/MapDetailLevelTests.swift`: `heatIsForcedOnWhereverPinsAreHidden`, `heatStaysOffWhenZoomedInAndTheUserHasNotAskedForIt`, `theUserToggleStillWinsWhenZoomedIn` | Updated: pass `enabled: true` so they keep testing the predicate that comes back with the switch; the new off test is the live behaviour. |
| `WAFishMapTests/MapCoordinatorTests.swift` (`heatSitsAboveTheAreaFillsEvenAfterARecolour`, `riversDrawOverTheFillsAndUnderTheHeat`, the `heatZones:` helper argument) | Unchanged: they hand zones straight to the representable, which still draws them. They guard the overlay stack for when the switch returns. |
| `WAFishMapTests/HeatMapTests.swift` | Unchanged: pure grid maths, no switch involved. |
| `WAFishMapTests/DesignTokenManifestTests.swift` (`chrome.heatOn`), `ToggleTintContrastTests.swift` (Heat toggle tint) | Unchanged: the tokens stay, and `scripts/figma_ds_diff.py` compares them against the Figma library, so deleting them would raise drift for no gain. |
| `WAFishMapUITests/MapChromeUITests.testHeatToggleReportsItsState` | Updated: replaced by `testHeatToggleIsAbsentWhileHeatIsHidden` (the `heatToggle` element must not exist, with the riversToggle as the control that does exist, so a broken query cannot pass); the on-state check is parked with `XCTSkip("Heat is hidden by MapLayers.heatEnabled")` rather than deleted. |
| `WAFishMapUITests/PinVoiceOverProbe.swift` line 50 | Comment only; leave. |
| `docs/app-store/listing-draft.md` line 52 ("Heat overlay for density of well-timed spots") and line 73 (review step 4, "Heat" in the bottom bar) | Updated: remove the bullet and the Heat clause. These are listing and review-note text, so the live App Store Connect copy needs the same edit by Daniel (to locate; not in the repo). |
| `docs/app-store/screenshots/` (`01-tacoma` to `06-hood-canal`, `asc-6.5/`) and `scripts/app_store_screenshots.sh` (comment at line 126, closing echo at line 149 "Toggle Heat") | Gated: the filenames and the script's pinned 1.3 degree span (kept short of the 400 km handover) suggest no frame shows Heat, but that is inferred, not looked at. Open each image once; reshoot any that show violet cells. The echo at line 149 is updated to drop "Heat". |

- [ ] **Step 4: Observe, not infer.** Run the app on the simulator zoomed statewide, zoomed in, with the Rivers toggle on: no violet cells at any zoom, no Heat button, `RatingLegend` showing, basemap muted only by Rivers. Record the statewide view (pins hidden past 400 km, area fills only; Decision 11).
- [ ] **Step 5:** Run `-testPlan WAFishMapUnit` and the `MapChromeUITests` class; read each exit code from its file. Commit `Hide the heat map across the app behind one switch`. Add a `### 2026-12-13` / `- Decided:` entry in `STATUS.md` in Task 18 (STATUS lines on heat under Confirmed working are then stale and are edited there).

### Task 0b: Remove the bottom card (spec decision 17)

Independent of the spotlight; can ship with Task 0 ahead of it. Blocked by
open decision 12.

- Files: `WAFishMap/FishingMapView.swift` (`statusBar`, the
  `.safeAreaInset(edge: .bottom)` that hosts it, the Rivers `Toggle`, the
  rating legend and the info button that sets `showDisclaimer`); the UI tests
  that find those controls (`WAFishMapUITests/MapChromeUITests.swift`, others
  to locate by grep for their accessibility identifiers); the App Review notes
  in `docs/app-store/`.
- Steps: (1) list every accessibility identifier on the bottom card and every
  test that uses one; (2) add the replacement control decided in open
  decision 12, keeping the same identifiers for Rivers, the legend rows and
  the disclaimer so tests move with them; (3) show the status line only for
  loading, offline and sample-data states; (4) delete the bottom inset;
  (5) update the tests and the review notes.
- Check: the Rivers switch, each rating word of the colour key and the
  disclaimer are each reachable in at most two taps, observed in the
  simulator in light and dark and by VoiceOver; the UI suite passes.

### Task 1: Pure selection model

**Files:** Create `WAFishMap/Models/SpotlightSelection.swift`; Test `WAFishMapTests/SpotlightSelectionTests.swift`.

**Interfaces:**
- Consumes: `MarineArea.matching(_:in:)`, `MarineArea.ringGroups`, `River.nearest(to:within:in:)`, `River.waterbodyMatchMeters`, `River.lines`, `Lake.radiusMeters`, `Lake.coordinate`, `Lake.id`, `LonLat.distanceMeters`.
- Produces:
```swift
enum SpotlightSelection: Equatable { case area(MarineArea.ID), river(River.ID), lake(Lake.ID), pin(String) }
struct SpotlightSite: Equatable { let id: String; let coordinate: LonLat; let lakeID: Lake.ID? }
enum LitShape: Equatable {
    case rings([[LonLat]])                       // area: outer rings, cut out of the dim
    case line([[LonLat]])                        // river: no hole, redrawn above the dim
    case circle(center: LonLat, radiusMeters: Double)   // lake; also a pin's small clear circle
}
struct SpotlightState: Equatable {
    let shape: LitShape
    let memberIDs: Set<String>
    func isLit(siteID: String) -> Bool
    func isLit(clusterMemberIDs: [String]) -> Bool    // lit if any member is lit
}
enum SpotlightModel {
    static func resolve(_ s: SpotlightSelection, areas: [MarineArea], rivers: [River], lakes: [Lake],
                        sites: [SpotlightSite], pinRadiusMeters: Double) -> SpotlightState?
    static func ring(center: LonLat, radiusMeters: Double, segments: Int) -> [LonLat]
}
```

- [ ] **Step 1: Write failing tests** with synthetic squares (copy the `MarineAreaTests` square) covering: area members equal `MarineArea.matching` (a site on land 100 m outside the edge is a member; 200 m outside is not; this is the Kingston case); river members are sites within 150 m of the line and a site at 1 km is not (control, as in `RiverTests`); lake circle radius is at least `radiusMeters`, encloses every member, and a lake with nil `acres` still gets a circle from its members; pin state has itself as the only member; unknown id returns nil; `ring(...)` has `segments` points all at `radiusMeters` from the centre; `isLit(clusterMemberIDs:)` is true when one member is lit and false for an empty list.
- [ ] **Step 2: Run to see them fail** (`scripts/run_sim.sh test -testPlan WAFishMapUnit`, file the log, read `rc`).
- [ ] **Step 3: Implement.** Area shape = every outer ring from `ringGroups`. River members use `River.nearest` on each site with `waterbodyMatchMeters`, and only `resolvesWaterbody == false` rivers are included too (a creek can be selected; spec says launches and piers within 150 m of the line). Lake members = `site.lakeID == lake.id` (Decision 8).
- [ ] **Step 4: Run, expect PASS. Commit** `Add the pure spotlight selection model`.

### Task 2: Marine-area hit-testing (pure) and tap routing

**Files:** Create `WAFishMap/Models/AreaHitTest.swift`; Modify `WAFishMap/Map/FishingMapRepresentable.swift` (`riverTap`, `makeUIView`); Test `WAFishMapTests/AreaHitTestTests.swift`, extend `WAFishMapTests/MapCoordinatorTests.swift`.

**Interfaces:**
- Produces: `enum AreaHitTest { static func area(at: LonLat, in areas: [MarineArea]) -> MarineArea? }` (first containing area, as `matching` does for containment; no shore snap, because a tap on land is not a tap on water). Coordinator callbacks added to the representable: `var onSelect: (SpotlightSelection) -> Void`, `var onDismissSelection: () -> Void`.

- [ ] **Step 1: Tests.** Point inside an area returns it; on land outside returns nil; two overlapping fixtures return the first (document it); a hole ring is not hit (use a ring group with a hole).
- [ ] **Step 2: Implement `AreaHitTest`** on `MarineArea.contains`.
- [ ] **Step 3: Route taps.** Today `riverTap` returns at its first line unless `parent.showRivers` and rivers exist, so with Rivers off nothing would be tappable. Restructure the existing gesture (keep the name, or rename to `mapTap` and update the one selector): (1) a pin or cluster under the finger belongs to MapKit, return; (2) selection open: tap inside the lit shape does nothing (or "back" when a pin is open, Task 12), tap on the dimmed map calls `onDismissSelection`; (3) selection closed: river within the existing 22 pt tolerance (only when `showRivers`) wins, else `AreaHitTest` selects the area. Keep the gesture out of `userGesture` (selecting is not a camera move).
- [ ] **Step 4: Extend `MapCoordinatorTests`** for the routing order using the existing `representable(...)` helper: a river and an area under the same point selects the river; Rivers off selects the area.
- [ ] **Step 5: Commit** `Make marine areas tappable on the existing map tap gesture`.

### Task 3: Test seam parsing for every selection type

**Files:** Modify `WAFishMap/UITestSeam.swift`; Test `WAFishMapTests/UITestSeamTests.swift`.

**Interfaces:**
- Produces: `UITestSeam.Selection` enum `{ area(String), river(String?), lake(String?), pin, pinInArea(String) }` and `static var selection: Selection?` read from `-uiTestingSelect area:9 | river | lake | pin | pinInArea:9`. Out-of-range or unrecognised reads as nil, the same typo rule as `planMonth`. A pure `static func parse(_ raw: String?) -> Selection?` so tests do not need launch arguments. Foundation only. Update the file's "five arguments" comment to six.

- [ ] **Step 1: Tests** for each form, a typo, a missing id, and an empty string (all nil except where an id is optional).
- [ ] **Step 2: Implement.** Keep `-uiTestingDetail site|pier|river` working untouched until Task 17 rewrites its tests.
- [ ] **Step 3: Commit** `Extend the UI test seam with a selection argument`.

### Task 4: Selection state wiring (no visuals yet)

**Files:** Modify `WAFishMap/FishingMapView.swift`, `WAFishMap/Map/FishingMapRepresentable.swift`, `WAFishMap/Services/FishingMapModel.swift` (seam branch in `load`).

**Interfaces:**
- Consumes: Tasks 1 to 3. Produces on `FishingMapView`: `@State private var selection: SpotlightSelection?`, `@State private var focusedPinID: String?` (the pin tapped inside a lit area), and a derived `SpotlightState?` passed to the representable as `spotlight: SpotlightState?`.

- [ ] **Step 1:** Replace the three `AdaptiveDetail` presentations for iPhone: a pin tap sets `selection = .pin(id)` (or `focusedPinID` when `selection` is an area, river or lake and the pin is a member), a river tap sets `.river`, an area tap sets `.area`. The existing `model.selectedSiteID` and `selectedRiverID` bindings are kept only as the bridge to MapKit's own selection (`syncSelection`, `didSelect`, `didDeselect`) until the visuals land, then reduced to the pin id.
- [ ] **Step 2:** Seam: in `FishingMapModel.load`, map `UITestSeam.selection` to the same preselect the old `detail` switch performs, plus `area`/`river`/`lake`/`pinInArea` (the view reads a new `model.initialSelection`, as `initialRiverID` works today).
- [ ] **Step 3:** Rules: a non-member pin tapped inside a lit selection switches the selection to `.pin(id)` (spec: "tapping one switches the selection"). Tapping the dimmed map of another area dismisses (spec's dismiss rule); it does not switch. This second rule is inferred from the spec's dismiss line, not stated for areas.
- [ ] **Step 4:** Build, run the existing unit plan to prove nothing regressed, observe in the simulator with `-uiTesting -uiTestingSelect area:9` that selection state changes (a temporary visible label is acceptable and is removed before commit).
- [ ] **Step 5: Commit** `Hold one spotlight selection in the map view`.

### Task 5: Overlays: dim with holes, outline, glow, per type

**Files:** Create `WAFishMap/Map/SpotlightOverlays.swift`; Modify `WAFishMap/Map/FishingMapRepresentable.swift` (`updateUIView`, `mapView(_:rendererFor:)`).

**Interfaces:**
- Produces classes `SpotlightDimPolygon: MKPolygon`, `SpotlightOutlinePolygon: MKPolygon`, `SpotlightLine: MKMultiPolyline`, renderers `SpotlightGlowRenderer`, and `enum SpotlightStyle { static func dimAlpha(dark: Bool, increasedContrast: Bool) -> CGFloat; static func outlineWidth(increasedContrast: Bool) -> CGFloat }` (pure, unit-tested: dark 0.58 and light 0.40 as the mockups say, stronger under Increase Contrast, width 1.5 pt, thicker under Increase Contrast).

- [ ] **Step 1: Test `SpotlightStyle`** (values and ordering: contrast case is never weaker; width at least 1.5).
- [ ] **Step 2: Add `syncSpotlight(_:)`** to the coordinator, called from `updateUIView` after `syncOverlays`/`syncRivers`. It keys on the selection so a rating change does not rebuild it, removes the old set and adds the new one at `.aboveLabels` (the spike's level). Heat cells are not drawn while `MapLayers.heatEnabled` is false (Task 0), so no heat handling is built under the dim now; the overlays are added after any heat overlays at the same level (add order) so the dim would still cover heat if the switch returns. Area: world polygon (`MKMapRect.world` corners) with the area's outer rings as interior polygons, white outline over a dark casing, glow drawn outside the path only (even-odd clip, as the spike renderer does, but written cleanly). River: the same dim with no hole, then the river's lines as a casing plus white line added after the dim. Lake: dim with a 64-segment `SpotlightModel.ring` hole, outline on the ring. Pin: small clear circle; because a metre radius does not stay a fixed size on screen, size it from a point radius at the current zoom and recompute in `regionDidChangeAnimated`, not per frame (inferred approach, unverified: if it flickers, drop the hole and keep only the ring and the dim).
- [ ] **Step 3: Appearance.** The dim and outline colours must follow light and dark and Increase Contrast. Renderer colours may not re-resolve on a trait change (unverified), so rebuild the spotlight overlays from `traitCollectionDidChange` on the map view if a switch while open shows a stale colour.
- [ ] **Step 4: Observe**, dark then light, for area, river, lake (seam), pin, with Rivers off and on (Decision 5 supplies the river reference screenshot; Heat is hidden, so no Heat-on case). Record that the outline never reads as a rating colour. Build and capture before claiming it works.
- [ ] **Step 5: Commit** `Draw the spotlight dim, outline and glow for every selection type`.

### Task 6: Pin, cluster and label dimming

**Files:** Modify `WAFishMap/Map/FishingMapRepresentable.swift` (`didAdd views`, `regionDidChange`, `syncSpotlight`), `WAFishMap/Map/AnnotationViews.swift`.

**Interfaces:**
- Consumes: `SpotlightState.isLit(siteID:)`, `isLit(clusterMemberIDs:)`. Produces `static func spotlightAlpha(lit: Bool) -> CGFloat` on `MarkerMetrics` (about 0.33 when dimmed; the spec says one third, the spike used 0.22, so tune on device), unit-tested.

- [ ] **Step 1: Test** `spotlightAlpha` (lit is 1, dimmed is below 0.5 and above 0.1 so it stays tappable and findable). Test cluster membership with `SiteClusterView`-style fixtures through `isLit(clusterMemberIDs:)`.
- [ ] **Step 2: Apply** alpha and `titleVisibility = .hidden` (members keep `.adaptive`) in `didAdd views`, on selection change and on cluster re-forming. A closed pier keeps its existing 0.55 alpha when lit: multiply, do not overwrite, or the closed state is lost when the dim ends. Dimmed pins and clusters stay tappable. `AreaLabelView` capsules (MA n) dim too; they are not selectable.
- [ ] **Step 3: Member label collisions** (spec: the better-rated site keeps its label, then the one nearer the view centre). MapKit hides colliding titles itself via `displayPriority`; set member `displayPriority` from rating rank and distance to centre rather than writing a collision solver. Verify on screen; if MapKit's result is not acceptable, add a pure ranking function with tests (not before).
- [ ] **Step 4: Observe** Area 9 lit: Kingston's behaviour is Decision 2, not a bug here. Verify VoiceOver labels on dimmed pins are unchanged (`SiteAnnotation.spokenSummary`).
- [ ] **Step 5: Commit** `Fade and unlabel pins outside the spotlight`.

### Task 7: Camera fit (pure decision, then apply)

**Files:** Create `WAFishMap/Models/SpotlightCamera.swift`; Test `WAFishMapTests/SpotlightCameraTests.swift`; Modify the coordinator (`syncSpotlight`).

**Interfaces:**
- Produces: `enum SpotlightCamera { enum Move: Equatable { case stay, fit(MKMapRect) }; static func decide(shape: MKMapRect, visible: MKMapRect, mapSizePoints: CGSize, insets: UIEdgeInsets, isPin: Bool) -> Move }`. `insets` holds 24 pt padding plus the card's height at the bottom and the safe-area top. Spec rules: no move when the shape is already fully inside the padded region; a pin never zooms in further than the current zoom.

- [ ] **Step 1: Tests:** shape already inside: `.stay`; shape partly off: `.fit` containing the shape plus padding; a tiny pin shape never returns a rect smaller than `visible` (no zoom in), only a pan; a huge shape fits; zero-size shape does not divide by zero.
- [ ] **Step 2: Implement and apply** with `setVisibleMapRect(_:edgePadding:animated:)`, animated 0.4 s ease-in-out; with Reduce Motion (`UIAccessibility.isReduceMotionEnabled`) `animated: false`. Mark the camera as user-claimed (`parent.userMovedCamera = true`) so a late location fix does not undo it. The card height is read from the card view's measured height (Task 9), with a conservative first guess so the first fit is not under the card.
- [ ] **Step 3: Dismiss** behaviour is Decision 1: one constant `restoreCameraOnDismiss = false` until answered; if true, store `visibleMapRect` before the first fit only (not on every switch, or switching restores to the wrong place).
- [ ] **Step 4: Commit** `Fit the camera to the spotlit shape above the card`.

### Task 8: Hide top card, bottom card and locate button; docked card shell

**Files:** Create `WAFishMap/Spotlight/SelectionCard.swift`; Modify `WAFishMap/FishingMapView.swift`.

**Interfaces:**
- Consumes: the existing private `GlassCard` modifier in `FishingMapView.swift` (make it `internal`, or move it to `DesignSystem.swift`: it is "the design system's GlassCard" per the spec; moving is the lesser change). Produces `SelectionCard<Content: View>` with a header (title, subtitle, shield button, close button, optional back button), a page area, and a pager slot; width 270 pt, bottom centre above the bottom safe area, never scrolls.

- [ ] **Step 1:** When `selection != nil`, remove `dateControl` (top `safeAreaInset`), `statusBar` (bottom, including the legend, the Rivers toggle (and the Heat toggle only if the Task 0 switch is on), the location notice and the "About this guidance" button) and `recenterButton` with a 200 ms cross-fade (instant under Reduce Motion). Dismiss brings them back. Note `statusBar` owns `guidanceInfoButton`, which `testInfoPopoverCarriesWDFWLink` uses; that test changes in Task 17.
- [ ] **Step 2:** Add the card as `.overlay(alignment: .bottom)` on the map, with a placeholder body, close button wired to dismiss, a light selection haptic on select (`UISelectionFeedbackGenerator`) and none on dismiss.
- [ ] **Step 3:** Keep Apple's "Legal" link uncovered. Set `mapView.layoutMargins.bottom` to the card height plus a gap if MapKit honours it for the legal label (inferred, check), else cap the card to the centred 270 pt so the left-hand label stays clear. Verify on screen at default and AX5 type sizes and on the smallest iPhone in the simulator list, and add an XCUI assertion that the legal element is hittable with a card open (element name to locate on screen).
- [ ] **Step 4: Commit** `Replace the map chrome with a docked selection card while a selection is open`.

### Task 9: Pure pager model

**Files:** Create `WAFishMap/Models/CardPager.swift`; Test `WAFishMapTests/CardPagerTests.swift`.

**Interfaces:**
- Produces:
```swift
enum CardRow: Equatable { case glanceSpecies(name: String, rating: String), glanceMoreNotInSeason(Int), flowStrip,
    speciesHeader(name: String, rating: String, typicalSize: String?), ribbon(species: String),
    bestTime(String), bait(String), conditionsRow(id: String), rulesGuidance, rulesLink, rulesUpdated, rulesDirections }
enum CardPageKind: Equatable { case glance, species(String), conditions, rules }
struct CardPage: Equatable { let kind: CardPageKind; let rows: [CardRow]; let isContinuation: Bool }
enum CardPager {
    static func lineCost(_ row: CardRow, textSize: DynamicTypeSize) -> Int
    static func capacity(textSize: DynamicTypeSize) -> Int
    static func pages(glance: [CardRow], species: [[CardRow]], conditions: [CardRow], rules: [CardRow],
                      textSize: DynamicTypeSize) -> [CardPage]
    static func rulesPageIndex(_ pages: [CardPage]) -> Int
}
```
- The species `note` has no `CardRow` case: it is dropped by construction (spec decision 7, Decision 4 may add one).

- [ ] **Step 1: Tests (write first, watch fail):** order is glance, species in input order, conditions, rules; empty groups produce no page; rules is last and always present even when everything else is empty; no page's cost exceeds `capacity` unless it holds a single row larger than capacity; every input row except notes appears exactly once across pages (nothing dropped); at `.accessibility5` the page count is greater than at `.large` for the same input and capacity never rises with size; a species that overflows splits into continuation pages and each continuation repeats its header row; `rulesPageIndex` finds the rules page (the shield button's target).
- [ ] **Step 2: Implement** greedy packing: a row never splits across pages, header repeats on continuation. Capacities start as a table (large: 6 lines, shrinking to 3 at AX5), tuned in Task 15.
- [ ] **Step 3: Commit** `Add the pure card pager model`.

### Task 10: Card content builder (pure)

**Files:** Create `WAFishMap/Models/CardContent.swift`; Test `WAFishMapTests/CardContentTests.swift`.

**Interfaces:**
- Consumes: `AreaFishery.inSeason(month:)`, `SpeciesSeason` (`species`, `bestTime`, `bait`, `note`, `riskMonths`, `rating(inMonth:)`), `SpeciesSize.typical(for:)`, `FishingRating.label`, `FisheryGuide.wdfwURL`, `.disclaimer`, `.updated`, `RiverFlowStats`, `RiverFlow`.
- Produces `struct CardContent { let title: String; let subtitle: String; let glance, species: [...], conditions, rules ... }` built by `CardContentBuilder.area(...)`, `.river(...)`, `.lake(...)`, `.site(...)`. Subtitle counts come from `SpotlightState.memberIDs` and kinds, for example the number of piers and shore sites in an area.

- [ ] **Step 1: Tests with fixtures:** every rating on every row is its word (`label`), never colour-only; a species flagged season-varies keeps the "Season varies" row; an area with one species in season yields that row plus "N others not in season this month"; a river with no gauge yields no flow strip and says so in words (the existing "no USGS gauge" vs "not reporting" distinction in `RiverDetailSheet` must be kept); a river rating never reaches `.excellent` (flow cannot reach Prime) with a control for a seasonal-guide river; notes appear only at their own tier (reuse `NoteScopeTests` style: a county note never appears on an area card).
- [ ] **Step 2: Implement** from the same inputs the sheets use (`model.fishery(for:)`, `guide.area(named:)`, `model.stats(for:)`, `model.flow(for:)`).
- [ ] **Step 3: Commit** `Build card content from the guide, area, river and site`.

### Task 11: Card page views, shield, WeatherKit attribution

**Files:** Create `WAFishMap/Spotlight/CardPageViews.swift`; Modify `WAFishMap/Spotlight/SelectionCard.swift`; reuse (do not copy) `RatingBadge`, `SeasonRibbon`, `FlowRangeStrip`, `DaylightView`, `TidePredictionsView`, `BuoyConditionsView`, `PlanWeatherView`, `DirectionsButton`, `GuidanceFooter` pieces from `SiteDetailSheet.swift` and friends.

**Interfaces:**
- Consumes: Tasks 8 to 10. Produces `GlancePage`, `SpeciesPage`, `ConditionsPage`, `RulesPage` views and the pager chrome: previous and next arrows (44 pt, wrap), page dots, swipe on the page area, page turn slide 200 ms (cross-fade under Reduce Motion); shield button `accessibilityIdentifier("wdfwShieldButton")` jumping to `rulesPageIndex`.

- [ ] **Step 1:** Species page = the ribbon with month initials in place of the "Now (D) through N" caption (`SeasonRibbon.initials` exists; `caption(_:)` is what changes, so add a compact mode rather than a second ribbon), best time, bait, no note. Glance page rows are RatingBadge then name.
- [ ] **Step 2:** Conditions page: marine tide curve with a "now" line is new drawing (`TidePredictionsView` is a list of highs and lows today; no curve exists, verified by grep), so build it with `Canvas` from the same station predictions, or ship the existing list first and the curve second (recommended: list first, curve as its own follow-up task, to keep this PR reviewable). River: flow and water temperature each with its timestamp as today. Site: `DaylightView` plus `PlanWeatherView` unchanged, so `weatherAttribution` and `weatherLegalLink` keep their identifiers and states. Check the card height does not clip the attribution at AX5: the attribution is allowed its own continuation page but never omitted.
- [ ] **Step 3:** Rules page: `wdfwLink` (same identifier and the exact label "Verify seasons & limits at WDFW" so the link assertion in the old tests carries over), `guidanceDisclaimer`, "Not for navigation or safety decisions.", updated date, `directionsButton` for a site. Give the card `accessibilityIdentifier("selectionCard")` and the rules page `rulesPage`.
- [ ] **Step 4:** Header-behind-title bleed-through seen in build 10 ("Weather" text through the "Redondo Pier" title): confirm the new header is opaque to its own content on screen at AX5.
- [ ] **Step 5: Commit** `Add the card page views with the WDFW shield and Weather attribution`.

### Task 12: Docked card switching between area and site (back arrow)

**Files:** Modify `WAFishMap/Spotlight/SelectionCard.swift`, `WAFishMap/FishingMapView.swift`, coordinator `didSelect`/`didDeselect`.

**Interfaces:**
- Produces a pure `enum DockedCardSubject: Equatable { case selection(SpotlightSelection), site(String, parent: SpotlightSelection) }` and `static func subject(selection:focusedPinID:) -> DockedCardSubject` (tested).

- [ ] **Step 1: Tests** for `subject(...)`: no focused pin shows the selection; a focused member pin shows that site with its parent; a focused pin with no lit selection is just `.selection(.pin(id))`; clearing the focused pin returns to the area.
- [ ] **Step 2:** The page arrows and dots live on the docked card only; the tooltip has none. Behaviour per spec: tapping a member pin inside a lit selection keeps the area lit, the pin takes MapKit's selected state, the tooltip opens (Task 14), and the docked card switches to the site's pages with a back arrow in its header and the area name as the way back (no large site title). Back arrow, a tap on lit water, or any pin deselect returns to the area and closes the tooltip; the docked close dismisses everything. Content cross-fades, the dim does not flash.
- [ ] **Step 3:** Guard the MapKit round trip (`isSyncingSelection`, `appliedSelectionID`) so a programmatic deselect does not read as the user dismissing. The existing `didDeselect` ignores pins scrolled out of view; keep that.
- [ ] **Step 4: Commit** `Switch the docked card between the area and a tapped site`.

### Task 13: Pure tooltip placement

**Files:** Create `WAFishMap/Models/TooltipPlacement.swift`; Test `WAFishMapTests/TooltipPlacementTests.swift`.

**Interfaces:**
- Produces:
```swift
struct PinObstacle: Equatable { let rect: CGRect; let isLit: Bool }   // every other visible pin and cluster
struct TooltipPlacement: Equatable {
    enum Side { case above, below, left, right }
    let frame: CGRect; let side: Side; let pointerX: CGFloat   // pointer aimed at the pin, clamped inside frame
    let coveredLit: Int; let coveredDimmed: Int
}
enum TooltipPlacer {
    static func place(pin: CGPoint, obstacles: [PinObstacle], dockedCard: CGRect?,
                      screen: CGRect, tooltipSize: CGSize, gap: CGFloat) -> TooltipPlacement
}
```
- Rule (spec, 2026-12-13): the tooltip never covers a pin. It takes the nearest position, trying above, below, left, right (above first when the pin is in the lower half, below first otherwise), then shifted along that side, whose frame overlaps no obstacle and not the docked card, and stays inside `screen`. If no position is clear it takes the one covering the fewest pins, preferring to cover a dimmed pin over a lit one (Decision 10). The tapped pin itself is never an obstacle; its own rect is only the anchor. The docked card is always excluded.

- [ ] **Step 1: Write failing tests** for: clear above (pin low on screen, no obstacles, frame is above with the gap, pointer at the pin x); blocked above by a pin so it goes below, or to a side when below is also blocked; screen-edge clamping (pin at the left and right edges, top edge, frame never leaves `screen`, pointer stays inside the frame); the docked card excluded (pin just above the card pushes the tooltip off the card); no clear position (surround the pin, assert fewest total covered, tie goes to fewer lit, and a dimmed-only cover beats a lit cover when counts are equal); determinism (same input, same output); an obstacle exactly touching the frame edge is not an overlap (use `intersects` on an inset rect or document the rule).
- [ ] **Step 2: Implement** by generating candidates per side at fixed steps along the side, filtering, and picking the minimum distance to the pin; pure, no UIKit state.
- [ ] **Step 3: Commit** `Add the pure pin tooltip placement function`.

### Task 14: Pin tooltip view and the map feed

**Files:** Create `WAFishMap/Spotlight/PinTooltip.swift`; Modify the coordinator and `FishingMapView.swift`.

**Interfaces:**
- Consumes: Task 13. Produces `struct SpotlightViewport: Equatable { var pin: CGPoint?; var obstacles: [PinObstacle] }` reported by the coordinator through `onViewport`, and `PinTooltip` (about 220 pt wide; no pages; contents: site name, type (`SiteAnnotation.Kind.spokenName`), and its rating as a word; pointer).

- [ ] **Step 1:** In the coordinator, on `didSelect`, `didAdd views`, `mapViewDidChangeVisibleRegion` (continuous, as the spike used) and `regionDidChange`, gather `mapView.view(for:)` frames for every visible `SiteMarkerView` and `SiteClusterView` other than the selected pin, convert with `mapView.convert(_:toView:)` (use the transformed frame, since pins are scaled 0.8 and clusters 0.95 in `MarkerMetrics`), tag each lit or dimmed from `SpotlightState`, and report. Area label capsules are not pins and are left out (inferred reading of the spec). Throttle to the display link if SwiftUI state churn shows in Instruments.
- [ ] **Step 2:** `PinTooltip` measures its own size and calls `TooltipPlacer.place` with the viewport and the docked card's frame, so size stays a view concern. It follows the pin as the map moves. Member names the tooltip covers are hidden while it is open (set `titleVisibility = .hidden` on the covered members only).
- [ ] **Step 3:** Dismissal: tapping lit water closes the tooltip and keeps the selection (this is "back" in Task 12).
- [ ] **Step 4:** Observe on screen in a dense area: tooltip beside the pin, over no pin, following a drag. Capture dark and light.
- [ ] **Step 5: Commit** `Show a pin tooltip beside the tapped pin without covering other pins`.

### Task 15: Accessibility, Dynamic Type, Reduce Motion, Increase Contrast

**Files:** Modify `WAFishMap/Spotlight/*.swift`, coordinator; Test `WAFishMapTests/SpotlightContrastTests.swift` (new), extend the existing gate style of `FineprintContrastTests`/`RatingBadgeContrastTests`.

- [ ] **Step 1: VoiceOver:** on select, post `UIAccessibility.post(.announcement, ...)` with "Marine Area 9 selected, 7 sites" (counts from `SpotlightState.memberIDs`). The card is one container; the pager is an adjustable element (`accessibilityAdjustableAction`, value "Page 2 of 6"); shield label "WDFW rules and guidance"; close and back buttons labelled. Test the strings through a pure helper.
- [ ] **Step 2: Dynamic Type** through AX5 using system text styles only (`DS.TypeScale`); card grows to at most one third of the screen height, then `CardPager.capacity` drops and pages are added (Task 9 table is tuned here against screenshots at `.large` and `.accessibility5`). Never shrink type. All targets 44 pt (the arrows, shield, close, back).
- [ ] **Step 3: Reduce Motion:** camera jumps (Task 7), pages and card cross-fade instead of sliding, observed on screen (spec requires observation, not inference). **Increase Contrast:** `SpotlightStyle` values, opaque card background (`\.colorSchemeContrast`).
- [ ] **Step 4: Contrast gate:** a unit test measuring the white outline against the dimmed map in both appearances is at least 3:1 (use the spec's dim alphas over a representative dark and light basemap pair; state the pair in the test), and the shield accent as text on the card clears 4.5:1 in both appearances. The spec says the mockup uses "a darker blue" in light; the real accent is #AE5133 (orange-brown), so measure the real one.
- [ ] **Step 5: Commit** `Make the spotlight cards accessible and contrast-safe`.

### Task 16: iPad behaviour (Decision 9)

**Files:** Modify `WAFishMap/FishingMapView.swift` (`AdaptiveDetail`).

- [ ] **Step 1: On Daniel's answer.** Recommended: the same floating cards on regular width (card capped at 270 pt, left or right dock to be chosen on screen), with `AdaptiveDetail` and the three sheet presentations removed from the selection path. Alternative: keep `.inspector` on regular size class and light the map beside it; then the pager and content builder are reused inside the inspector and the dim stays.
- [ ] **Step 2:** Observe on an iPad simulator in both orientations; check the card clears the legal link and the locate button logic (hidden while a card is open) still holds.
- [ ] **Step 3: Commit** `Settle the iPad presentation for the spotlight cards`.

### Task 17: UI tests: every selection type, guidance on every card

**Files:** Create `WAFishMapUITests/SpotlightUITests.swift`; Rewrite `WAFishMapUITests/GuidanceOnEverySheetUITests.swift` (rename to `GuidanceOnEveryCardUITests.swift`); Modify `VerifyBadgeUITests.swift`, `SheetOrderUITests.swift`, `MapChromeUITests.swift`, `MarkerEdgeTapUITests.swift`, `PinSpokenTextUITests.swift`, `RiversCrashProbe.swift`.

- [ ] **Step 1: New guidance test.** For each seam selection (`area:9`, `river`, `lake`, `pin`, `pinInArea:9`): wait for `selectionCard`, assert `wdfwShieldButton` exists on every page by turning pages with the next arrow (count pages from the "Page n of m" value), then go to the rules page via the shield and assert `wdfwLink` (label "Verify seasons & limits at WDFW"), `guidanceDisclaimer` non-empty and the Directions button for a site. Follow the existing rules: wait before querying (cold launch took 193 s), name what was on screen in every failure message, and watch it fail first by deleting the shield on one page.
- [ ] **Step 2: Migrate the tests that assume a sheet.** They wait for `siteDetailSheet`, `pierDetailSheet`, `riverDetailSheet` or swipe a sheet away. `VerifyBadgeUITests` and `SheetOrderUITests` need the card equivalent (verify badge on the species page; "What's biting leads" becomes "glance page is first"). `MapChromeUITests.dismissSheet` becomes "tap the card's close button", and chrome assertions gain a case that the top card, bottom card and locate button are absent while a card is open and present after close. `MarkerEdgeTapUITests` and `PinSpokenTextUITests` use the sheet as the selected-state signal; use `selectionCard` instead. `testInfoPopoverCarriesWDFWLink` still holds (dismiss the selection first).
- [ ] **Step 3: WeatherKit device tests** (`testWindReadsARealValueOnDevice`, `testAttributionShowsWhenTheForecastDoesNotReachTheDate` in `VerifyBadgeUITests.swift`): find the forecast on the Conditions page by turning to it, then assert `weatherAttribution` and `weatherLegalLink` as today. Run `./scripts/verify_weatherkit_device.sh` on the iPhone; both states must be observed, not inferred.
- [ ] **Step 4: Tooltip and back.** A `pinInArea` test asserts the tooltip shows the name and a rating word, the docked card shows the site's pages with a back arrow, back returns to the area's page and removes the tooltip.
- [ ] **Step 5:** Run the full default plan (`./scripts/run_sim.sh test`). `PinVoiceOverProbe` is a known failure, not a regression. Commit `Rewrite the guidance UI tests for cards and cover every selection type`.

### Task 18: Follow-on edits

**Files:** `docs/app-store/listing-draft.md`, `Artifacts/design-system/project/map-language.md`, `CLAUDE.md`, `STATUS.md`, `TASKS.md`.

- [ ] **Step 1: App Review notes.** The sentence "Every detail sheet shows a disclaimer and links to WDFW" is at `docs/app-store/listing-draft.md:77`; reword to cards (shield on every page, Rules and sources page on every card). The same file's review steps also say "detail sheet" (line 71), "bottom bar" (line 73) and the WeatherKit section ("Wind & rain section of every site's detail sheet", about line 80): reword all of them to match the new path (tap a pin, turn to the Conditions page). The review recording must be reshot (spec). The live App Store Connect text is not in the repo (to locate).
- [ ] **Step 2: Design system.** `Artifacts/design-system/project/map-language.md` line 78 ("Every detail sheet ends with Before you go") and its "bottom sheet on iPhone" wording (grep the design-system `project/` folder for it; not found in `map-language.md` by the plan author). Per `CLAUDE.md`, this page republishes through its `artifact.json` url: pass the recorded url or a second artifact is minted. Also update the Figma library description for Guidance Footer only if its meaning changes (to decide, not assumed).
- [ ] **Step 3: CLAUDE.md** "Seasonal guidance": the rule "Every screen that shows it carries the disclaimer and a WDFW deep link" now reads as satisfied by the shield on every page plus the Rules and sources page on every card; and the line "the tap-a-launch detail sheet" becomes the card. **STATUS.md:** Confirmed working, Known broken (the weaker guidance form), decision log entry `### 2026-12-13` / `- Decided:`; remove the "spotlight not built" Next Up lines. **TASKS.md:** tick what shipped.
- [ ] **Step 4: Commit** `Update the review notes, design system and project docs for the spotlight cards`.

### Task 19: Final verification and hand-off

- [ ] **Step 1:** Full default test plan green except the known `PinVoiceOverProbe`; unit plan green; take each status from the command's own exit code in a file.
- [ ] **Step 2:** Observation checklist on simulator and iPhone, dark and light, each with a screenshot: area, river, lake (seam), pin alone, pin inside a lit area with tooltip and docked card; Rivers on under the dim (Heat only if the Task 0 switch is turned back on); "Legal" link visible; Reduce Motion path; AX5 pages; Increase Contrast. Compare against the (updated, Decision 3) mockups.
- [ ] **Step 3:** The spike branch is untouched (`git diff origin/spike/spotlight-dim --stat` is not used to merge anything). Push the branch, open the PR into `main`, and leave it for Daniel to merge. Do not publish `Artifacts/design-system` until Daniel says so.

## Self-review against the spec

Covered: heat hidden app-wide by one switch (0; no spotlight task handles heat under the dim while it is off); selection model (1); area tap on the riverTap gesture (2); seam for each type (3); overlays per type (5); pin, cluster, label dimming (6); camera fit (7); chrome hidden and docked card (8); pager with At a glance, one page per species, Conditions, Rules last (9, 10, 11); shield on every page (11); Weather attribution kept (11, 17); Legal link (8); tooltip with no pages, never covering a pin (13, 14); back arrow and lit-water behaviour (12); iPad decision (16); light, dark, Reduce Motion, Increase Contrast, VoiceOver, AX5 (15); follow-on edits (18); the spike is not merged and nothing on it is removed (19).

Not covered on purpose: new data (recent reports, WDFW notices, creel bars) and fixes to the web page, both out of scope in the spec.

Real-code differences from the spec to carry into review: marine areas are untappable today and the tap gesture returns early when Rivers is off (Task 2); lakes have no map presence (Decision 7); `waterbodySites` is not the lake link (Decision 8); no tide curve exists yet (Task 11); the accent is orange-brown, not blue; the spec's tooltip "size and behaviour" bullet still says "as short as its page allows", which the later pin paragraph supersedes; dim strength is 58 percent dark in the mockups and 62 percent in the spike.
