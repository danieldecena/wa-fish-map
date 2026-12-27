# WAFishMap — Status

## Confirmed working

- Lake water focus on the published Washington Fishing Map (version 65, PR 183):
  tapping a lake, or a launch, shore site or pier on one, fits the lake, draws
  its outline and lists its access, WDFW's fish and the rules link. 190 of 191
  lakes with a site are outlined. Checked by 267 Node tests and 445 page checks
  (2026-12-23); the live page was read back file by file, not clicked through,
  and dark mode and a real phone are unchecked.
- Live reload (PR 174, 2026-12-23): `scripts/run_sim.sh --reload` runs the app
  with InjectionNext, so a saved edit inside a function or view body shows in the
  simulator without a restart, from any editor. Seen once: a banner string edited
  by `sed` changed on screen with the same process id, and restoring it restored
  the banner. 472 unit tests and a Release build pass; the Release binary holds
  no InjectionNext symbols. Setup in `SETUP.md`.
- Spotlight selection (PR 163):
  tapping an area, river, lake or pin dims the rest of the map, fits the camera
  and opens a docked paged card that replaces the detail sheets. Unit and screen
  tests pass on the iPhone Air simulator (2026-12-22).
- Washington Fishing Map, published as versions 16-19 on 2026-10-26: a Week tab
  (open seasons, this week's reports, new WDFW rules, coming up, a 7-day bundled NOAA
  tide table, spots), deep links (`?mode=&month=&species=&site=&river=`), one
  five-tab bar (Week, Map, Year, Spots, Counts) on every page, and the map's
  control card as one 56 px row (phones: a mode menu and a species icon). 196
  Node tests (193 pass, 3 skipped because the local salmon.db is absent; 62 in the
  new week, tides, links and tabs files); `check-week.mjs` all checks pass. The
  live tide fetch is blocked by the frame's CSP, so tides are bundled in
  `week/tides-data.js` (see the 2026-10-26 entry); version 19 shipped the bundle.
- `fisheries.json` now seeds all 16 statewide marine areas (1-8-2 + 9-13; the
  "Oregon" polygon is filtered out of the map, not seeded) plus freshwater rows:
  statewide, 8 county overrides and 6 waterbody rows (counted 2026-10-20;
  `updated` 2026-10-18). WDFW-checked 2026-08-30 and in the 2026-09-16 data pass.
- The web pages in `Artifacts/` are published and tested apart from the app:
  Washington Fishing Map (`salmon-rivers/`, Recent reports + Typical season),
  Washington Fishing Year and the SW Washington Creel Table. 134 Node tests,
  15 Python script tests and the Fishing Year data check pass (2026-10-20).
- `fisheries.json` v1 Puget Sound seed cross-checked against WDFW; corrections
  applied (see decision log).
- Dawn/dusk comes from real sun times: `SolarTimes` (NOAA equations, pure, no
  network) at the map's camera center, with the fixed hour buckets kept as the
  fallback.
- Season/closure capping ships: a curated `seasonRisk` table in fisheries.json
  is matched to species by case-insensitive substring at load, stamping
  `riskMonths` that clamp a species to `.fair`, so a fishery whose season is set
  annually can never render as Prime. Capped species carry a "Season varies —
  verify" badge and their reason. 11 table rows cover the 42 entries whose notes
  already described a closure.
- Ratings run a thermal ramp — Slow azure, Fair amber, Good orange, Prime red —
  as four explicit stops. Past 400km altitude pins hand over to the density
  overlay (`MapDetailLevel.pinMaxDistance`).
- The ramp holds up for deuteranopia and protanopia: every adjacent pair is
  separated by simulated colour or by glyph ink, asserted in
  `CVDSeparationTests`. Fair/Good is the thin pair (see the 2026-10-06 entry).
- The heat overlay draws each grid cell as a tiling MapPolygon, ranked against
  the other cells rather than normalised to the densest one, in four violet
  bands over a muted basemap. Cell size follows the camera.
- The map opens on the user's location when a fix lands inside Washington and
  they have not moved the camera; a denied permission now says so and links to
  Settings.
- Marine launch and pier sheets show that day's NOAA high/low tides for the
  nearest bundled station (170 WA + Columbia-mouth). Follows the map date;
  next extreme after the plan time is highlighted.
- Pins cluster via MapKit's `clusteringIdentifier` (the hand-rolled grid
  clusterer was deleted in the MKMapView migration). Past 400km they are not
  drawn at all — `MapDetailLevel` — and the density overlay is forced on so the
  map is never blank; the legend follows what is drawn, not the toggle.
- Species-first picker recolours pins, clusters, heat, and area fills by an
  exact species name from the guide; missing listings stay gray. Date picker
  unchanged.
- `WAFishMapUITests` is a real target and the verify badge is **observed on
  screen**, not inferred. `-uiTesting` loads the bundled fixture and preselects a
  site so no tap injection is involved; `-planMonth n` pins the month.
- Piers are checked against Marine Protected Areas and answer the same
  three-way `inside / clear / unavailable` as launches, through a shared
  `ProtectedAreaSection`. Piers outside every marine polygon answer freshwater.
- `freshwater.byWaterbody` pins a claim to one lake or river. A lake resolves
  through the curated `waterbodySites` list; a river resolves by exact name to
  any inland launch or pier within 150 m of its line (`River.nearest`, curated
  list first, precomputed per site in `FishingMapModel.indexWaterbodies`). The
  shipped rows are walleye on four Grant County lakes, Skagit River coho and Puyallup River coho (both added 2026-10-18).
- Marine sheets show the nearest NDBC buoy's latest wave height and water
  temperature, each with its own timestamp.
- WeatherKit works on device. `testWindReadsARealValueOnDevice` **passed** on a
  physical iPhone 16 Pro 2026-09-02, asserting a live `… mph` reading and the
  success-only footer on screen at once. It ran in 7.7s against 68-79s for every
  prior failing run, because the fetch now returns instead of grinding out.
  The test has both inputs: it was observed failing on the same device before the
  fix and passing after, so a green run means something.
- `./scripts/verify_weatherkit_device.sh` is the one command that proves it:
  device pre-flight, build, sign, install, run, then confirm from the device.
- The suite is 152 tests: 148 Swift Testing in 23 suites plus 4 XCUITest, with
  one skip. The skip is `testWindReadsARealValueOnDevice`, gated to hardware on
  purpose.
- Rivers draw. Slice 1 is **built and observed**, not inferred: `xcodebuild
  test` exits 0, and each new test was confirmed to have run by name rather than
  by the suite total moving. `rivers.json` carries 287 Washington rivers from
  USGS NHD, and the FTYPE trap is guarded at both ends — `EXPECTED_RIVERS` in
  the generator and `RiverTests.theBigRiversAreActuallyInTheBundle` over the
  shipped file, with `theColumbiaIsTheWholeRiverNotAFragment` asserting length
  because a fragment passes a name check.
- Tapping a river opens a sheet. Overlays are not selectable the way
  annotations are, so `Coordinator.riverTap(_:)` hit-tests by hand: a 22-point
  fingertip tolerance converted to metres at the current zoom, deferring to any
  pin under the finger. `River.distanceMeters(to:)` is pure, so selection is
  tested without a map, with a control (a point 1km off must read ~1000m, or
  "measures distance" is indistinguishable from "always returns zero").
- The river sheet distinguishes two silences that look identical: "no USGS gauge
  on this river" is permanent, "has a gauge but it is not reporting right now"
  is not. Flow and water temperature carry separate timestamps, because a gauge
  can report discharge every 15 minutes and temperature hourly.
- River flow is live. `USGSFlowLoader` pulls every active Washington gauge's
  discharge and water temperature in one keyless call, and `RiverFlowStats`
  locates today's reading in that river's own day-of-year distribution, bundled
  from USGS daily statistics by `scripts/build_river_stats.py` (77 rivers, the
  Skagit backed by 101 years). **Verified against the source, not just on
  screen**: Puyallup 208 cfs against a p10 of 298 draws Slow, Snoqualmie 123
  mid-range draws Good, Skagit 5,370 just over its p10 of 5,320 draws Fair —
  each colour traced from the live number through the right percentile row.
- Flow deliberately cannot reach Prime. Normal flow means conditions are
  workable, never that fish are in the river, so `.excellent` stays the seasonal
  guide's word and red keeps one meaning. Both tails read Slow, because bony and
  blown out are equally unfishable.
- 57% of drawn river length is gauged (78% of mainstems, 13 of 14 marquee
  rivers). The 208 ungauged rivers are mostly order-3 tributaries and render
  lighter and thinner so the gauged mainstems carry the signal.
- The muted basemap engages for rivers, confirmed by an A/B on the simulator
  rather than by reading the code: with the layer off the map is saturated green
  with deep blue water and black labels; with it on, terrain, water, roads and
  labels all drop back and the river lines become the heaviest linework on
  screen. The first capture of this looked blank and was only map tiles still
  loading — a second capture 25s later settled it.
- Build 1 is installed from TestFlight. Apple reports the build
  `IN_BETA_TESTING`, attached to the internal group `Internal` (`f303ff11-…`),
  and `danieldecena@icloud.com` at state `INSTALLED` — the tester state is the
  observation, not the upload receipt or the group membership. `./scripts/testflight_internal.py` created
  that chain and reads it back; run without `--apply` it is a read-only
  diagnosis of what is missing.

## Known broken

- The pin's 44pt tap area (`MarkerMetrics.hitRect`) is unproven:
  `MarkerEdgeTapUITests` passes with it refusing every touch, on the simulator
  and on the iPhone. Only a hand tap on the phone can say.
- `MarkerEdgeTapUITests` fails on a fresh iPhone 17 simulator (iOS 27.3): taps
  19pt left and right of the pin do not select it. Same failures in 3 of 3 runs
  with and without the PR 190 review fixes (2026-12-27); cause not looked into.

## Next Up

- Next app version: PRs 182 to 190 are in TestFlight 1.1 (6), uploaded 2026-12-27 from bacb64e, internal and outside (insideout) groups. Not yet tried on a phone.
- Spotlight card: new App Store pictures are ready for the next version; the review recording is not. 1.1 in App Review has the old card.
- River rules: next re-read before Mar 15, 2027, when the Wind and Drano winter rows end; add the Apr 1 rules then.

Everything else open lives in `TASKS.md`; run `~/bin/tasks-box.sh` for the
current counts rather than trusting a number written here.

## Decision log

### 2026-12-24 (card design: fewer pages, solid background, key in the popover)
- Decided (Daniel), after a photographed review of every screen: fewer card pages, a calmer card background, and the colour key in the (i) popover. Not chosen: showing the plan date in the top bar, and the rating word with best months on out-of-season cards.
- Pages: sunrise and sunset join the weather page, written directions go under the Directions button, the colour key goes to the foot of Rules. A lake launch has 5 pages, was 9. Wind, rain and air sit side by side so the Apple Weather mark stays in view (5.2.5).
- Background: `DS.Surface.card`, the grouped background at 88% over the glass. Bare glass went green over land.
- Also: the popover's first line was cut short; the Directions button's words are dark on its pale dark-mode fill.
- Checks: the full test plan except the two probes; photographed light, dark and at extra-extra-extra-large text. Not checked: a real phone, a small phone, accessibility text sizes.
- TestFlight 1.1 (5) is in the Internal group, from before this change. The App Store pictures show the old card background and need retaking.

### 2026-12-24 (card explains its colour, labels clear the area tag, new store pictures)
- Card: one line under "What's biting" when the pin's colour differs from the best fish listed ("Good overall. The colour weighs the best three fish here."; lakes "averages"). Not shown with a species filter, on closed piers or on rivers.
- Card: page dots clear 3:1, and the current one is larger and in the link colour. `.primary` drew fainter than the others on the glass, seen only in a screenshot. At the largest text sizes the gap above a badge is wider than the one below it.
- Map: a tapped spot's label now avoids "MA n" tags, but still covers a tag before any pin.
- Store: six new 6.5 inch frames in `docs/app-store/screenshots/asc-6.5/`, for the next version. Not uploaded.
- Checks: 482 app unit tests; UI tests except the two probes; card photographed light, dark and at the largest text; label photographed before and after. Not checked: a real phone. Daniel tests all four topics together.
- Gotcha: git signing failed all evening because 1Password's approval went unanswered. Daniel chose to wait and saved at the Mac, not to turn signing off.

### 2026-12-24 (halibut left off piers and shore spots)
- Plan: `docs/superpowers/plans/serialized-nibbling-hearth-of-f6fe9990-5d25-4138-85c9-537439d834ae.md`. Daniel tests once, after all four topics.
- Decided: a `boatOnly` flag on a species row; piers and spots with no launch leave those rows out. Set on halibut in Areas 6, 7 and 9 (16 sites). Areas and launches keep it. Sources: `docs/research/2026-12-24-boat-only-species.md`.
- Not done: spot shrimp, because no WDFW page read says it is boat-only.
- Found: `build_typical_sites.py` had refused to run since the Skagit and Puyallup rows were added on 2026-10-18, so the web map never got them. It now matches rivers the way the app does; 14 river ramps gain the row.
- Checks: 477 app unit tests, UI tests except the two probes, 270 web tests, the page check. Published to the web map as version 68 after Daniel's test.

### 2026-12-24 (stricter colour scale for marine areas)
- Decided (Daniel): the All-species colour of a marine area is best + 0.5 x second + 0.25 x third; Prime at 4 (a peak plus a good species), Good at 2.75, Fair at 1.5. PR 47 had Prime at 3.75, which painted 8 of 16 areas red in September.
- Measured over 192 area-months, 2026: Fair 54.7% to 40.1%, Good 20.8% to 26.0%, Prime 1.0% to 10.4%, Slow unchanged; at most 5 areas Prime in a month; no two areas read alike all year.
- Decided (mine): lakes and rivers keep the average. The new score would have taken lakes on the statewide list from 3% Prime to 73% in September, which PR 47 never measured.
- App and web page changed together. Published to the web map the same day at Daniel's word (version 67).
- Decided (Daniel): drop the spotlight mockup update; the shipped card is the reference.
- Checks: 476 app unit tests, 269 web tests, the full page check, and the app looked at once on the simulator (dark, December). App Store screenshots now show old colours.

### 2026-12-24 (live map compared with the repo, file by file)
- The live `river-rules.js` is byte-identical to the copy re-read against WDFW on 2026-12-11, so that task is closed. WDFW was not re-read today.
- Fixed: the repo's `geo.js` was older than the live one (Cowlitz and Lewis highlights not clipped to their reports' reaches). `scripts/build_geo.py` reproduces the live file exactly, so the repo now holds that. Nothing was published. 267 Node tests pass.
- `sites.js` differs from live in one comment only. `index.html` was not compared.

### 2026-12-24 (Kingston Public Pier is in Area 10)
- Checked: the app's match is right, no change needed. In WDFW's live layer the pier is inside Area 10 and 2.3 km from Area 9, in both the full-detail and the app's simplified shapes. WAC 220-311-010 puts the line at Apple Cove Point-Edwards Point, north of Kingston.
- The spec's "sits on Area 9's edge" was wrong and is corrected. Creel samples there list Areas 9 and 8-2 as well, taken to mean where the anglers had fished.

### 2026-12-23 (water focus for lakes, web map)
- Built on branch `lake-water-focus`, published the same day at Daniel's word (map version 65), before merge: 190 of the 191 lakes with a launch, shore site or pier now focus like marine areas do (198 sites). The one left out is a 0.2 acre hatchery creek in Grant County.
- Decided (mine): only lakes with a site on the map get outlines, not all 653; a small lake stays small because the camera stops at the map's closest zoom.
- Source: USGS NHD, read from the statewide download. The USGS query service timed out (504s) partway and was dropped; WDFW publishes lakes as points only.
- Checks: 267 Node tests, 445 page checks, 8 builder tests; lake focus screenshotted at 390 px, light only. Not checked: dark, a real phone.

### 2026-12-23 (late location fix pulled the map off an open card)
- Real for a pin card: a pin already in view moves nothing, so a fix arriving later eased the camera away. Lake fits held. A fix now leaves the map alone while a card is open.
- Checked on the iPhone Air simulator by sending a fix after launch, before and after; with no card open the map still moves to the fix. No automated test: the rule is in the view.
- Not explained: the wide view seen once over a preselected lake; it did not recur.

### 2026-12-23 (weather device tests fixed)
- Both tests asserted on the card's first page. With the simulator skip removed they failed before the change and passed after it, on the iPhone Air simulator.
- On the iPhone: the out-of-range test passed; the live-wind test has not run, because the phone auto-locked between the two (launch refused, "Locked").
- Decided (Daniel): run it on the simulator, not the iPhone; the second phone run was stopped before any test ran. All five tests in the file passed on the simulator with the skip removed.
- Seen: WeatherKit resolved live on the iPhone Air simulator (iOS 27.2), against the CLAUDE.md note that the simulator cannot sign it. Seen once, cause not checked; the skips stay.

### 2026-12-23 (card: Directions under Spot, tide heights)
- Decided (Daniel): Directions in Maps moves from the colour key page under Rules to the launch facts page under Spot.
- Tide heights broke at every text size above the default. The column now grows with the text, and a tide takes two lines only when one cannot hold it.
- Checks: full test plan passed with the tide fix; the card tests passed after the move; both pages screenshotted on the iPhone Air simulator. Not checked: the iPhone itself, or the smallest phone.

### 2026-12-23 (session close)
- Dropped from Known broken: "screenshots predate the 2026-10-14 design pass". They were retaken on 2026-12-23 (bbe8925). They do not show the named sections.
- Found by reading, not run: the two WeatherKit device tests in `VerifyBadgeUITests` never page to the weather page, so they likely fail on hardware since the paged card.
- Seen once in simulator screenshots, cause not checked: a selection preselected at launch showed a wide regional view instead of fitting the lake. A location fix arriving after the fit may override it.

### 2026-12-23 (spotlight card: named sections, wider)
- Decided (Daniel): a row of tappable names, Fishing, Spot, Conditions, Rules; arrows still turn every page and the dots count the current section. The card takes the phone's width up to 400 pt. Rules opens on the rules text.
- The row pushed the Apple Weather mark out of view at extra-extra-extra-large text, so above the default size the card is 44 pt taller.
- Checks: full test plan passed on the iPhone Air simulator; every page screenshotted with stand-in weather. Daniel then checked the card on the iPhone, taken to mean the Apple Weather mark showed. Not checked: the smallest phone.
- Gotcha: the auto-commit Stop hook saved a temporary stand-in edit while a background run held it (8499980, removed in 551b8ec). Make temporary edits in a throwaway worktree.
- The 1.1 build in App Review does not have this change.

### 2026-12-23 (old pull requests reviewed and closed)
- Correction to 2026-10-27 "pin checks pass": the edge tap landing on the iPhone did not show that hardware consults `hitRect`. PR 106, never merged, records a control run minutes earlier (03:51) in which `MarkerEdgeTapUITests` passed with `point(inside:)` returning false. Back under Known broken. Not rerun today.
- Brought over `scripts/build_geo.py` from PR 61: the only generator found for `Artifacts/salmon-rivers/geo.js`. It runs, but its output is not identical to the committed file (Cowlitz and Lewis highlights and base orders 4 to 6 differ), so compare before replacing.
- Still true from PR 47 (`docs/data-accuracy-plan.md` on branch `claude/sleepy-curie-9og43b`): its script, run on today's `fisheries.json`, gives Fair in 54.7% of area-months and Prime in 2 of 192.
- Closed 106, 61, 47, 45 and 8; their branches are kept.

### 2026-12-23 (live reload, PR 174)
- Decided: add InjectionNext 2.0.1 and HotSwiftUI 1.2.5 (exact versions, `Package.resolved` committed) so Debug builds take saved edits without a rebuild. Cost: every build, Xcode Cloud included, now fetches two third-party packages from GitHub.
- Decided: use InjectionNext's file-watching mode (`--reload`) rather than launching Xcode from the app, because Daniel edits in VS Code and the Xcode route reacts only to a save made in Xcode.
- Learned: the Xcode route did not react to an outside edit; the file-watching route did, once the Debug config had `EMIT_FRONTEND_COMMAND_LINES = YES` and the build went to `~/Library/Developer/Xcode/DerivedData/WAFishMap-reload`.
- Not verified: UI tests, a physical phone, and the Xcode-launch route end to end.

### 2026-12-23 (Xcode route for live reload: not confirmed, three attempts)
- Result: Xcode opened by InjectionNext runs the app and connects (seen three times). A save made in Xcode never reached the running app in any attempt, so the route is unconfirmed, not broken.
- Tried: edit by `sed` (no reload, expected: the route listens for Xcode's own save); AppleScript text edit plus File > Save (Save greyed out, the edit is not counted as a change); accessibility text edit (counted, file written, no reload); a scripted Cmd+S (blocked, other apps kept taking focus; later Xcode's windows were not reachable by script).
- Still needs a hand-typed Cmd+S in that Xcode. VS Code with `scripts/run_sim.sh --reload` is the route that works, so this is optional.
- Gotcha: an Xcode opened by anything other than InjectionNext makes it refuse ("Xcode already running"); an unexplained empty Xcode appeared at 03:28 and was closed with Daniel's OK.

### 2026-12-23 (version 1.1 submitted to App Review)
- Decided: submit 1.1 (2) without a WeatherKit screen recording, on Daniel's call. The recording line was removed from the review notes. Release is manual: after approval 1.1 stays unpublished until released in App Store Connect.
- Not verified: the spotlight card, VoiceOver and the Apple Weather mark have not been tried on a physical iPhone in this build.

### 2026-12-23 (spotlight card critique: two fixes)
- Decided: the card's grey text is now label colour at 80% (`DS.Ink.fineprint`), because `.secondary` measured 3.1 to 3.6:1 on the glass; one light screenshot now reads 9.2:1. The test floor moved from 3.0 to 4.5.
- Decided: a river card says "Water flow: ..." in words and no longer shows a rating badge, which read as a fishing rating.
- Still open from the critique: 9 to 15 unnamed pages, the narrow fixed-size card, the shield icon reading as a warning. Figma's `ink.fineprint` variable is now behind the app, and it has no `ink.link`.
- Decided: card links and buttons use a new `DS.Ink.link` (a darker or lighter accent), because the accent measured 3.2 to 4.3:1 there. The app-wide accent is unchanged.
- Result: merged as PR 178 and installed on the iPhone. The rules link measured 5.4:1 light and 6.1:1 dark; an independent check passed the first two fixes. The tide station link was not looked at after the colour change.
- Also open from the critique: nothing explains a "Good" pin over a "Prime" row, the tapped-spot label covers the area tag, badges at the largest text sizes read as belonging to the fish above, and the page dots are faint.

### 2026-12-23 (catch reports re-checked, Dec 19 report)
- Pass recorded in `docs/research/2026-12-23-river-reports.md`: Lower Columbia coho Slow and Kalama coho Fair (was Good), both from The Guide's Forecast of Dec 19. Cowlitz keeps its Dec 5 Slow until Dec 26. Every other river is gray. Fair is an editorial reading of "a few nice late-run coho".
- Removed the undated, unsourced Lower Columbia Chinook line: it could never lapse and goes false on Jan 1.
- Open: from Jan 1 Lower Columbia coho is release only, and the Dec 19 Slow keeps colouring its pin until Jan 9. Drop or mark it on or about Jan 1.
- Checks: 264 Node tests pass. Merged (PR 168) and published as map version 64 on Daniel's say-so.

### 2026-12-22 (spotlight card)
- Decided: a docked card replaces the detail sheets and the iPad side panel (the app is iPhone only). The colour key and disclaimer moved onto the card, so with nothing selected the map shows rating colours with no key on screen.
- Decided: a tap near a pin belongs to the pin, not the water under it; one the pin does not take answers about 0.4 s later.
- Kept, though the spec differs: the card takes about 42% of the screen (spec: a quarter to a third) and the outline draws at about 3 pt (spec: 1.5).
- Not checked: a real phone (tap timing, VoiceOver, WeatherKit on the card) and iPad, which Daniel left out.
- The design system's Guidance Footer and Species Row components describe views the card removed; rebuild them before the next publish.

### 2026-12-11 (catch reports refreshed through Dec 5)
- With the 21-day lapse live, every report (newest Nov 14) had gone past 21 days, so every pin would read No report. Pass recorded in `docs/research/2026-12-11-river-reports.md`, from The Guide's Forecast free issues of Nov 21 and Dec 5: Cowlitz coho Slow ("brutally slow"), Lower Columbia coho Slow ("fishing is slow"), Kalama coho Good (Dec 5, "the best coho bet in the region"), Klickitat coho Good (Nov 21, "solid"; lapses Dec 13). Newest report moves to Dec 5.
- Not rated: the Dec 5 Klickitat "bite is slowing" and Lewis "tailing off" (trends, no rating word). Lewis, Wind, Drano, Skagit and Washougal read No report. The Dec 10 issue is members only.
- Open: the Dec 5 issue says the Columbia mainstem is open for coho "through December 3", while the pamphlet row says hatchery coho to Dec 31. Confirm on WDFW.
- Checks: 260 Node tests pass. Not published until Daniel says so.

### 2026-12-11 (river rules re-read for Jan 1, all nine waters)
- Re-read every report water's pamphlet page (all still dated Oct 5) and WDFW's emergency list, because most rows ended Dec 31 (`docs/research/2026-12-11-river-rules.md`). Added the salmon rules in force from Jan 1 to Mar 31, 2027: Lower Columbia hatchery Chinook only below the I-5 Bridge (Jan to Feb and March limits), release all salmon I-5 to Bonneville, Sand Island closed to Apr 30; Cowlitz and Kalama Jan 1 to July 31 limits; Lewis Jan 1 to Apr 30; Drano Jan 1 to Mar 15 release and Mar 16 to June 30; Wind Mar 16 to June 30. Skagit and Washougal carry a "WDFW lists no salmon season here" row to June 30. Klickitat has nothing new until Apr 1.
- Decided: no row runs past June 30, 2027, the pamphlet's end; standing rows (closed waters, endorsement, night closures) run to then instead of Dec 31. Rules starting Apr 1 or later are left for the next pass. Two lapsed Nov 30 rows (Cowlitz, Lewis) removed; the Cowlitz floating-device rule kept as its own row.
- Tests: the Node test and `check-week.mjs` boundaries that emptied sheets in Jan/Feb moved to 2027-07-01, and a new test fails if a water has only standing rows on Jan 2. Node 258 pass, 0 fail; Python 100 OK; page check at 2027-01-02 all passed. Not published: waits on Daniel.
