# WAFishMap — Status

## Confirmed working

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

## Next Up

- Spotlight card: retake the App Store screenshots and review recording for the next version; 1.1 in App Review has the old card.
- River rules: next re-read before Mar 15, 2027, when the Wind and Drano winter rows end; add the Apr 1 rules then.
- Merge PR 182 then 183: lake water focus is live on the map but not yet on `main`.

Everything else open lives in `TASKS.md`; run `~/bin/tasks-box.sh` for the
current counts rather than trusting a number written here.

## Decision log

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

### 2026-12-11 (expiry guards, not published)
- A catch report older than 21 days no longer colours a pin (`Reports.LAPSE_DAYS`, `Reports.lapsed`): the pin reads "No report" and the site's card still lists the dated report. Day 21 still counts. This is the same 21 days a new entry may be old on the day it is added.
- `test/river-rules.test.js` now fails when a water would have only standing rows (closed waters, endorsement) 14 days from today, so a lapse turns the suite red before the sheet goes blank (`RULES_TODAY=YYYY-MM-DD` runs it for another day). With the Dec 11 re-read it is green until Jan 18, when the Klickitat rows end Jan 31. An ended row is harmless (the page drops it) and does not trip it.
- `check-week.mjs`: the Skagit fixture's report is dated two days before `--today`, so it does not lapse.
- Page check at Nov 25: 440 ok, 1 failed (`marine 1280px ... 8 of the 8 sites`, which fails the same way on main). Needs a publish to reach the live page.

### 2026-11-17 (page check failures fixed, version 60)
- `check-week.mjs` failed three checks on main. Two were the checks: the Port Angeles tide sheet asked for 3 extremes, but NOAA 9444090 has only a low and a high on Nov 17 (now 2 or more); and the reduced-transparency shading read opacity during the layer's 240 ms fade-in (0.9999), so the shading reads now wait for that animation to finish.
- One was the page: a season tag was placed before the guide pins, which never step aside, so at Nov 25 and Nov 28 the "Chum · ends Nov 30" tag sat on two guide pins near Tacoma. Guide pins are now grouped first and tags step around their boxes; tags still go ahead of the mode's markers, as before. A tag or ring name with both sides taken now tries above and below the ring before it is left out. Compared with main at 10 dates, two widths and two layer sets: no name sits on a pin, no tag is lost but one, and more rings carry their names (Apr 20 on a phone: main named 1 of 4 rings plus a tag on a guide pin; now all 4 are named). The one: at Apr 20 on a phone, "Stocked trout · opens Apr 24" has no clear place near Seattle's guide pins, so that ring shows its plain name.
- The page check's "ring has its name beside it" now counts a name within 24px above the ring, as it already did below.
- Checks: 257 Node tests; page check 441 ok, 0 failed at Nov 17, Nov 25 and Apr 20 2027 (run one at a time: three in parallel failed marine opacity checks mid-transition).

### 2026-11-17 (lapsed river rules re-read, version 59)
- Re-read the Lower Columbia, Drano Lake and Kalama rows that ended Oct 31, from the pamphlet (pages dated Oct 5) and WDFW's emergency list (`docs/research/2026-11-17-river-rules.md`). Lower Columbia: the Nov 1 to Dec 31 coho row now gives the limit (6 a day, up to 2 adult salmon or 2 hatchery steelhead or 1 of each, only hatchery coho kept); the two October coho rows are removed. Drano: the limit row is the Nov 1 to Dec 31 one (1 adult salmon or hatchery steelhead), the October Tuesday closure is removed and the night closure (ended Oct 31) is dropped from the anti-snagging row. Kalama: nothing new from Nov 1; the two October rows are removed.
- `test/river-rules.test.js` tested the end-of-row boundary on Drano's October row; it now uses a Drano row that ends Dec 31.

### 2026-11-17 (catch reports refreshed again, version 58)
- Reports pass recorded in `docs/research/2026-11-17-river-reports.md`, from The Guide's Forecast's free SW Washington issues of Nov 7 and Nov 14: Cowlitz coho Slow ("coho slow"), Lewis coho Fair, Kalama coho Good ("coho still good"), Klickitat coho Fair (the lower end of "fair to good"). Newest report moves from Oct 29 to Nov 14.
- Dropped: the Skagit coho rating. WDFW lists no Skagit salmon season after Nov 15 (rule note of Nov 16) and no report since Oct 10 rates it. The site stays with no rating; `test/reports.test.js` now allows an unrated site whose sheet has counts or a current WDFW notice.
- Not rated: "Fishing has slowed" at Drano and Wind (a trend, not the source saying slow), "fair to slow" on the Washougal (no species), the Klickitat mouth lines (no species). Columbia creel summaries pause until February.

### 2026-11-16 (Skagit salmon rule after Nov 15, version 57)
- Done: the Nov 1 to 15 emergency rule ended, so the Skagit sheet had no Rules section. Read the pamphlet (page dated Oct 5) and WDFW's emergency list live: no Skagit salmon row runs past Oct 31, and no Skagit entry is listed. The sheet now carries one row, "WDFW lists no salmon season here after Nov 15, in the pamphlet or in its emergency rules. Check WDFW before you fish." (through Dec 31). Notes: `docs/research/2026-11-16-river-rules.md`. Live as version 57 (PR 147); read back, `river-rules.js` byte-identical.
- Decided: the row states the absence found in both sources, not that the river is closed; re-read the Skagit when WDFW next posts or by Dec 31. The three lapsed rows were deleted from `river-rules.json` because the builder refuses a row that ended before its `checked` date. The Skagit coho report (Fair, Oct 10) is left: the page already marks reports older than a week as stale, with the date.

### 2026-11-15 (wrap-up: Next Up refreshed; rules and Areas entry live)
- Decided: Next Up now lists only what the next session can act on (the Skagit rule from Nov 16, the lapsed river rows, lake outlines). The App Store screenshot and 1.0 items it carried since October were not this session's work and stay where they are in the store notes.
- Done this session: Areas entry (version 55 with the Year design pass), the Skagit and Wind River rules (version 56), PRs 142 to 146 merged. Four old worktrees under `.claude/worktrees/` belong to finished or parked branches and are not removed here.

### 2026-11-14 (river rules for the Skagit and the Wind River re-read, version 56)
- Done: both waters' rows had ended Oct 31 and the sheets had dropped them. Re-read from the sources on the day (WDFW's Oct 30 emergency rule for the Skagit; the pamphlet's Wind River page, last updated Oct 5), the emergency rules list checked for anything newer. Skagit coho Nov 1 to 15: 2 coho a day, 12 in or longer, release other salmon, night closure for all species, release Dolly Varden and bull trout. Wind River Nov 1 to Mar 15: release all salmon, hatchery steelhead only. Notes and what was not carried: `docs/research/2026-11-14-river-rules.md`.
- Published as version 56 (1794730041-2f1f), river-rules.js only; read back byte-identical.
- Decided: the Oct 15 Cascade emergency rule's "bait prohibited, single-point barbless hooks" is not carried because the Nov 1 to 15 notice does not repeat it. The Skagit rule ends Nov 15, so its sheet goes without a Rules section from Nov 16 until the pamphlet rule is read (TASKS).
- Noted: the Lower Columbia (2 rows), Drano Lake (1) and Kalama (2) rows also ended Oct 31 and are hidden; not re-read in this pass (TASKS). `test_the_real_source_passes` now checks the real file against the real day (a fixed TODAY failed once a water was re-read after it).

### 2026-11-14 (live Year design pass captured and merged with the Areas entry, version 55)
- Found: live version 1794067540-5e1d (published from outside this repo, a "Year map design pass") differed from the repo in `index.html` only (`geo.js` and `sites.js` differ cosmetically and have for a while: `100` against `100.0`, a generator name in a comment). It adds: the Seasons layer's ink band under the dotted halo and rings that grow with zoom; the month card and year ribbon starting at the current month with a new-year hairline; the chosen month as one outlined column; "Next: X opens ..." when no season is open; `fitSeason` (a season sheet fits its places above or beside the sheet); a chrome ResizeObserver that re-fits the opening view while nobody has moved the map; and the month card folding on screens under 700 px tall.
- Done: three-way merged (base = version 52's page, theirs = that live page, ours = main with the Areas entry), no conflicts. The page check needed four updates, none of them a loosened assertion: the ribbon and month strip now start at this month (checked by name), the Typical tap-zoom bound against the opening view is 3.9 (the opening view is about 16 percent smaller at 1280 x 900, 1.85 to 1.56; the tap zoom itself is unchanged at 5.55), and the idle-focus check reads after opening transitions finish (the timing flake the PR 139 notes described).
- Published as version 55 (1794728749-3015); read back equal to the repo file plus the wrapper, the other files unchanged.
- Open: the smaller Typical opening view at 1280 x 900 comes with the live design pass; if the opening should stay as tight as before it is a design call.

### 2026-10-31 (Areas entry in the list button)
- Built: the list button now exists in every view and opens a list of the 12 marine areas that have sites ("Marine Area 10, Seattle - Bremerton, 23 piers and launches"); a row calls the same `openArea` as a tap on the water, so the focus, card and Done behave the same and the mode is kept. Typical season gets "Areas" (sheet title "Marine areas"); Recent reports keeps "Rivers" with the areas after the rivers; Spawning keeps "Sites" with the areas before its foot. Chosen over shrinking pin targets (the 22 pt fingertip rule) because only 18 to 20 percent of the Sound's water was reachable at the opening view.
- Decided: the ocean areas (1 to 4, no sites) are left out of the list; they stay tappable on the map. `test/controls.test.js` no longer says "Rivers belongs to Recent reports only"; it says every view has a list named for it.
- Checked: the new page checks pass on the page and fail on a copy with the old rule (`#listbtn` hidden outside Recent reports); 260 Node tests.
### 2026-10-31 (river reports refresh published, version 52)
- Published the PR 139 refresh (Wind River and Drano Lake coho Good from The Guide's Forecast Oct 29, Wind River release only from Nov 1, sources added for the Klickitat and Drano Chinook): `reports.js` only, version 52 (1793492161-59c8), read back byte-identical. The cloud session that made it is folded into this one; its follow-up (the river rules still end the Skagit coho and Wind River rows on Oct 31) stays on TASKS.

### 2026-10-31 (catch reports refreshed, version 52)
- Reports pass recorded in `docs/research/2026-10-31-river-reports.md`. Wind River and Drano Lake coho are Good on The Guide's Forecast's Oct 29 SW Washington summary ("Wind River/Drano still good for coho"); the newest report moves from Oct 17 to Oct 29. "Klickitat River mouth excellent" in the same summary names no species, so it gives no rating (the Washougal rule).
- Wind River is release only from Nov 1 (pamphlet: release all salmon), so both its species are marked `release: true` and the river ranks after the keepable ones. Klickitat's pair and Drano's Chinook gain the Oct 15 Guide's Forecast summary as their source: its words match those ratings exactly. LEGACY is down to 7.
- Kept, not dropped: the Skagit coho rating. WDFW extended the Skagit coho season through Nov 15 (rule of Oct 30). Cowlitz, Lower Columbia, Lewis and Kalama have no newer report with a rating word: Northwest Sportsman's Oct 26 relay of WDFW's creel summary is counts only.
- Found, not fixed: `rules/river-rules.json` still ends the Skagit coho rule and the Wind River rows on Oct 31.

### 2026-10-31 (verification of versions 49 to 51 on the live page)
- Observed: driven in the built-in browser on the published page (version 51): the Sound is shaded, tapping water opens Marine Area 10 with the area fitted and the rest dimmed, Done restores the view, and turning Depth shading off keeps the contours ("Layers · 8"). At phone size two taps meant for water opened a launch and a spawning creek instead.
- Measured: of the Puget Sound water on screen at the opening view, a tap reaches the area under 20 percent of the time (phone 390: 41 of 206 sample points, laptop 1280: 36 of 202); pins, spot markers, river hit paths and season outlines hold the rest. After two zoom-ins it is 68 percent on a phone and 59 on a laptop. Tap targets were not shrunk to change this (the 22 pt fingertip rule); zooming in or tapping a pier reaches the area. If area focus should be reachable without zooming, it needs its own entry (a chip or a Layers row), which is a design call, not a hit-test tweak.
- Added: a page check that reduced transparency puts the shading at full strength in both schemes. Proved by removing the rule from a copy (the check read .8, the real page 1).

### 2026-10-30 (depth shading, version 50)
- Built: a ninth layer, Depth shading, on by default. 70 WebP tiles (660 KB, about 20.5 m a pixel) from NOAA NCEI CUDEM, generated by `scripts/build_depth_shading.py` into `depth-shading.js`, drawn as SVG images in `#vp` right after the base map, so the NOAA contours, rivers and pins stay on top and water focus blurs and dims them. Puget Sound only: WDFW areas 8-1, 8-2, 9, 10, 11, 12, 13, masked to the outlines and to DEM water, which keeps the lakes out. The Key says where it covers, that it is a model and not a survey or sonar, cites CIRES / NCEI, doi:10.25921/ds9v-ky35, and carries a depth ramp in feet below low tide.
- Decided: the datum is NOAA VDatum (2.2 km grid, region `westcoast`) plus a smooth local correction fitted to the ENC soundings. VDatum alone fixed South Sound (1.87 to 0.35 ft) and nothing else; Seattle-Bremerton, Tacoma-Vashon, Admiralty Inlet and Hood Canal stayed 1.1 to 2.4 ft deeper than the chart. VDatum's separation is within 0.1 m of the CO-OPS station values, so the gap is not the datum; the cause was not found. Median DEM minus sounding, scored on 0.2 degree blocks left out of the fit: within 0.3 ft in every area. Mean absolute error 3.1 ft, 75 percent within 3 ft; Hood Canal 9.3 ft. The Key states that figure.
- Decided: the shading holds rather than vanishing at the closest zoom (a raster pixel is 3.7 CSS px on a laptop, 1.2 on a phone): full strength to 2.5 px, then down to 60 percent at 4 px. Opacity .8 in light (was .9; lightened 2026-10-30, heavy on phones), .5 in dark, 1 under reduced transparency. Smoothed DEM contours were left out.
- Published as version 50 (1793408448-f2dd); `depth-shading.js` is in `artifact.json`'s `files`. Read back: live index.html equals the repo file plus the publisher's wrapper; depth-shading.js, layers.js and links.js are byte-identical. Checks: 259 Node tests, 419 page checks, 100 Python tests (5 need the numpy venv and skip under system python). Version 51 (1793409834-80e2) lightened the light-mode opacity to .8 (PR 138); read back equal.


### 2026-10-29 (water focus for marine areas, version 49)
- Built: the river focus now has a kind, `river` or `area`. Tapping open water inside one of the 16 WDFW marine area outlines, or a pier, launch or shore site whose `site.area` is that area, fits the whole area in the free map area (phones: above the 42 percent card), blurs and dims the rest the same way, and draws the outline as an accent line on a halo over a very faint fill. The area's sites stay sharp with their names. The card is "Marine Area 11" over "Tacoma - Vashon Island", how many piers, boat launches and shore sites it holds, "In season now" (the page's own compact species rows from the area guide), the tides for the nearest NOAA station to the area's centre, "Piers and launches in this area (N)", "Before you go" and the WDFW link. A site's sheet in the focus gains "Back to Marine Area 11" and an "In Marine Area 11" list. Outlines are `marine-areas.js` (about 56 KB, generated by `scripts/build_marine_areas.py` from `.cache/wdfw/marine-areas.geojson`, the Oregon polygon dropped as the app does). No new URL key: `?mode=typical&site=<id>` already reaches it.
- Decided: the water tap does not switch modes. The card is the same in Recent reports, Typical season and Spawning; outside Typical season the rating in its species rows is a word in a plain chip, so catch-report colours and seasonal colours never share a view. Tapping a Typical-layer marker still switches to Typical season, as before. A tap on any water is now an area tap, so tapping the Sound with a river sheet open opens the area instead of closing the sheet.
- Decided: `bbox` and `centroid` are measured on the outline clipped to the pan window (state box plus 12 units), because the four ocean areas (1 to 4, no sites, no seasonal guidance) run out to -129 degrees; the drawn path is not clipped. Areas 1 to 4 are tappable and open a card with no species rows and no site list.
- Not built: lakes (no outlines in the repo). Not done: keyboard entry to an area other than through its sites; the hit polygons are not focusable.

### 2026-10-29 (water focus for rivers, version 48)
- Built and published: tapping a river (any of the 434 with a path), a report pin or list row on a river, or a launch or shore site linked to a river (99 are) fits the whole river in the free map area and puts the rest of the map out of focus: base and heat layers blurred 3.5 px under a faint wash, other markers dimmed to .3 (and blurred 2 px on a mouse), while the river, its pin, its launches and their labels stay sharp. The river card gains "Access on this river (N)" and the river length; a launch opened from it shows "Back to <river>". Done, Escape or a tap on empty map ease back to the camera held before the first focus. Reduced motion: no blur, instant; reduced transparency: dim only; touch screens dim markers only (blur cost was within noise in headless Chromium, but there is no real iPhone GPU test). Tokens: `--wf-dim`, `--wf-blur`, `--wf-mblur`, `--wf-scrim`.
- Decided with Daniel: the look is a defocused background with a sharp subject (like a game title screen), not only a dim; and it applies to places with an extent (rivers now; lakes, bays and marine areas later), not to a lone pier, spot or shore pin, which keep the plain neighbourhood zoom and card.
- Phone follow-up in the same PR: with a river in focus the card is at most 42 percent of the screen (it was 66, leaving a 130 px strip), checked by a page check and by eye at 390x844.
- Not built, and what it needs: marine areas (17 WDFW outlines are in the gitignored build cache, 7,520 points, about 60 to 70 KB baked in the page projection, linked to sites through `site.area`); lakes (653 in lakes.json have a point and no geometry; NHD or WDFW outlines, about 100 to 200 KB). Marine areas are the next candidate.
- Checks on main plus this: 229 Node tests, 324 page checks.

### 2026-10-29 (opening view on the fishing, motion shipped, depth spike result; version 47)
- Shipped in version 47: the opening view fits where the fishing is (PR 130). On a portrait phone it opens on the west side, at 1.76 times the old scale, 5 report rivers in view instead of 2, 70 percent of sites in view; a laptop view is unchanged (height-limited); zooming out still reaches the whole state. Also the Figma-designed motion (PR 125, 274 page checks on main plus motion): sheet, popovers, pin select, disclosures, heat and depth fade, layer switch and a distance-scaled camera, all inside prefers-reduced-motion: no-preference. Figma Motion page 23:175 and `docs/design/motion-spec.md`; get_motion_context loops everything and gives no transform-origin, so the durations, stagger and reduced-motion rules are written by hand.
- Depth-shading spike (PR 131, not merged, docs only): worth integrating. CUDEM 1/9 arc-second (public domain, 2.3 by 3.4 m, NAVD88) baked as a WebP relief plus smoothed contours; Puget Sound fits about 1.1 to 1.2 MB, the Strait, San Juans and outer coast do not at that pixel size. Against about 4,000 ENC soundings the median error is 1.6 to 1.9 ft deeper (82 to 87 percent within 3 ft once the bias is removed). Needs a proper NAVD88 to MLLW shift (Seascape's z13 tiles do it, CC BY 4.0, credit "(c) Open Waters"), lakes need their own surface height and Lake Union is wrong, the raster is mush at pier-level zoom (4x and up), and it would look more authoritative than it is. Decision still Daniel's: whether to build a Depth shading layer (build script, generated depth-shading.js, SVG image in depthBuild, credit text, tests).
- Apple docs survey (PR 127, merged): top web items are the unified Maps directions URL, a working sheet grabber with swipe-down, double-tap zoom and live Reduce Motion; top app items are WeatherKit gusts, pressure trend and alerts, an approximate-location label and VoiceOver custom actions. MapKit JS and the WeatherKit REST API cannot run in the published frame.
- Still open: the spotlight on a selected river and its linked launches (not built), a read-through of the river rules, and the depth shading decision.

### 2026-10-29 (rules re-verified and corrected, name-only labels, pan limit; versions 45 and 46)
- A second agent re-read WDFW's pamphlet and emergency rules for all 43 river rule rows: 32 matched, 11 differed (end dates stopping at Oct 31 while the rule runs to Dec 31, a Wind River end point, one Washougal night closure date, per-species adult limits where WDFW gives one combined limit). All fixed in PR 126 and published as version 45; Lower Columbia coho restored from the Sept 24 emergency rule and the pamphlet; four missing closed stretches added. Still out: Wind River Chinook below Highway 14 in October (WDFW has not said in writing that wild Chinook may be kept; phone WDFW Southwest Region 360-696-6211 first) and Lewis Colvin Creek to the power lines. Daniel has not read the rows himself.
- Name-only layer labels (PR 124, version 45): the rating word is gone from the map label, kept in the accessible name and the sheet. Stacking the word under the name was tried and measured worse (32 labels fit against 40), so it was not used.
- Pan limit (PR 128, version 46): zoomed in, the screen's edges stop at Washington's border plus 2.5 percent; the old clamp let a drag leave 79 of 125 map units empty. A merge of the check script once dropped a closing brace and was committed unparsed; it was caught before pushing and repaired, and commits now gate on node --check, the tests and the page check.
- Fisheye distortion declined (it makes shorelines and distances wrong where they matter). Instead: spotlight a selected river and its linked launches (99 launches are already linked to a river in the data), depth shading from the spike, water drawn stronger than land. The spotlight is not built yet.
- Open: motion PR 125 (Figma-designed), depth-shading spike, Apple docs survey PR 127.
### 2026-10-29 (Apple developer docs survey: mapping, weather, design, behavior; nothing built)
- Decided: research only, no code. `docs/research/2026-10-29-apple-docs-map-weather-design.md` ranks what to adopt. Top five: (1) the web page's Directions links move to unified Maps URLs (`maps.apple.com/directions?destination=lat,lon&mode=driving`, iOS 18.4 and later); (2) the app's plan weather adds gusts, pressure trend, moon phase and government alerts from one WeatherKit call (`.hourly, .daily, .alerts`), no tides or water temperature exist in WeatherKit so NOAA stays; (3) the app reads `accuracyAuthorization` and Daniel decides whether the location prompt leaves launch; (4) the web sheet gets a working grabber with swipe-down dismiss, double-tap zoom and a live Reduce Motion listener, and the app gets Reduce Motion on camera moves and VoiceOver custom actions on pins; (5) `MKTileOverlay` (iOS 7.0, confirmed) carries the baked depth raster only after the `spike/depth-shading` branch reports. MapKit JS and the WeatherKit REST API cannot run in the published frame (network, token, secret key). No MapKit symbol renders bathymetry. Not confirmed in the docs: bundled-file tile loading, MapKit JS from a sandboxed frame, WeatherKit simulator limit, any HIG spring or duration numbers (the Motion page has none).

### 2026-10-29 (map tools: what to integrate, decided after the depth spike)
- Decided, saved for after the spike: integrate nothing new until the depth-shading spike (branch `spike/depth-shading`) reports. The only candidate is depth shading baked into a file like `depth-data.js`, because the published page runs in a frame that blocks all network requests, so no map library, live tile source or Fishbrain-style feed can run there. If the spike shows an open bathymetry source beats the current NOAA contours at Puget Sound scale, bake it (generated file plus a build script and tests); the same baked raster could be offered to the iOS app as a custom tile overlay (believed supported by MapKit, not checked), which would avoid moving the app to MapLibre Native.
- Decided against: scraping or reusing Fishbrain data (its terms could not be read, and CLAUDE.md rules out a public catch heatmap); moving the web page to MapLibre (large rewrite, no gain while it cannot fetch tiles); forking any open fishing app (the ones found were small hobby projects). Repos found: prozessor13/seamap (MIT), openwatersio/gebco-tiles (licence unclear), cameronbodine/pingmapper (MIT, for sonar logs). Fish Deeper's 2D and 3D depth maps and bottom hardness maps are the feature targets; its real-time sonar needs hardware.
- The "people actually go here" signal already in the page is WDFW's weekly creel counts; WDFW's boat and bank-angler flight counts are the next legitimate source. A private on-device fishing log is the safe form of user data if wanted later.

### 2026-10-29 (river rules published, version 44; open items closed)
- Decided: PR 118 shipped the nine report rivers' rules as text with three rows left out before merge: Lower Columbia coho (a 3 versus 2 adult limit between the Sept 24 emergency rule and the Oct 5 pamphlet, and October rows assumed for the Puget Island to Bonneville reach) and the Wind River Chinook row below Highway 14 (inferred). The Cowlitz coho row was spot-checked against WDFW's pamphlet page and matches. Every other row is the agent's direct reading of WDFW pages on 2026-10-29, expires on its `through` date, and sits under the "Confirm on WDFW" line. Daniel asked to finish the list; he did not review the rows, so a read-through is still owed.
- Closed: PR 117 (version 41 record) as superseded by 120; the "artifact alias" request was dropped by Daniel.
- Still open: the motion PR (Figma-designed animation) and the depth-shading spike (open bathymetry, baked into files because the published page cannot fetch).

### 2026-10-29 (web design pass: sheets, bar, fish names; Figma now follows the web)
- Decided: design edits happen on the real web page first; Figma is for motion, diagrams and the component library afterward. PR 119 (version 42) made the side sheets compact and consistent: one thin-line icon row (Directions, WDFW rules, Timing or Site info), a sheet that grows from 380 to 520 px, species listed one line each with a 12-month strip (Good and Prime shown, Fair and Slow folded), four long fish names shortened for display only (exact names stay in the tooltip, accessible name, data and filters, which the species-vocab rule requires), toolbar controls 28 px drawn and 44 px to click, and the month card's "at a glance" heading and report tally removed. My calls, not asked: heat circles and bars moved to violet because red, orange and amber already mean Excellent, Good and Fair reports and every layer is now on by default; Layers has All on and All off; creel bars carry a kept and released key.
- Checked: 202 Node tests and 242 page checks; each new check was shown to fail on the page it targets. A commit once went in with a failing test because the commands were chained without stopping on the failure; the next commit fixed it and gates on the test exit status.
- Verified: version 42 read back, live index.html equals the repo file plus the wrapper. Not verified: the published page was not clicked through; the heat violet and sheet width were seen only in headless captures.
- FigJam boards made from the page: sheet skeleton https://www.figma.com/board/EOtUYTxcQWQQSj3J38qiaA and interaction states https://www.figma.com/board/0FYQ7iQtEkhQWngY4sGYUz. Open: PR 118 (river rules from WDFW, with five stated uncertainties) needs Daniel's read before merge; PR for motion (Figma-designed) is in progress.
### 2026-10-29 (river rules as text on the web map's sheets)
- Decided: the web map's report-river sheets show WDFW's rules as text (a "Rules for <water>" card list under the creel section), from `rules/river-rules.json` built into `river-rules.js` by `scripts/build_river_rules.py`. Web page only: the iOS app keeps its guidance-not-regulation stance and never reads the file. No per-rule source label or link on the sheet; the sources are in `docs/research/2026-10-29-river-rules.md`. The sheet shows a "Checked Oct 29" line, the existing WDFW link and the unchanged "Confirm this water's rules on WDFW before you fish" line.
- Read from WDFW on 2026-10-29: the emergency-rules list (only the Lower Columbia update of 2026-09-24 and the Cascade/Skagit rule of 2026-10-15 touch these waters) and the "Fishing in Washington" pamphlet pages WDFW publishes on eRegulations (all marked updated 2026-10-05). Rows are written for salmon only (coho, Chinook, and gear, permit and closed-water rules that apply to salmon) on all nine report waters: Cowlitz, Lower Columbia (Tongue Point line to Bonneville), Lewis (North Fork), Wind (mouth to Shipherd Falls), Klickitat (mouth to Fisher Hill Bridge), Drano Lake, Kalama, Skagit, Washougal.
- Not covered: Wind River above Shipherd Falls (no fall salmon rule found in the table), anything past each row's `through` date (the page drops an expired row rather than show it; Nov 1 changes on the Columbia, Lewis, Wind and Drano are not written), steelhead, trout and sturgeon. The Lower Columbia emergency rule says 3 adults for Tongue Point to Puget Island while the printed pamphlet still says 2; the row follows the emergency rule. `rules.js` (hand-written emergency notices) is unchanged.

### 2026-10-29 (Figma library reconciled to DesignSystem.swift; map panels critiqued; all layers on by default)
- Decided: Figma changed to match code. `scripts/figma_ds_diff.py` found 10 drift rows (rc 1): seven rating colors were still the iOS 17/18 system values (slow, fair dark, good, prime) and three `DS.TypeScale` roles (fineprint, mapLabel, tideValue) had no text style. Edited in place: the seven variables set to the iOS 26 resolved values, three text styles added (11 total). Re-exported and re-diffed: `[ok] no drift, 14 not covered`, rc 0. The 14 are Figma-only variables (accent, ink, surface, fill/tertiary, radius cell and pill, spacing 3-12, tap target) that each match a literal in the views; accepted, recorded in `docs/research/2026-10-27-figma-library-drift.md`. Decided by Claude, not asked, since each is reversible in Figma.
- Checked: 0 detached instances on Components (71) and Screens (112); 2 text nodes without a style, both the "Closed" label, which Swift draws as `.caption.weight(.semibold)` with no `DS` role. Rating Badge screenshot shows all five states drawing. Not checked by screenshot: the other components.
- Code Connect cannot be used: the mapping call is refused on these plans. The Swift line numbers cited in the component descriptions were re-read against the code and match.
- Map: PR 110 opens the page with all six layers on (`layers=none` still turns them off). Cost seen at 390 px: the month card opens fully and its chips run off the edge. `docs/design/2026-10-29-panels-critique.md` critiques the Layers menu, Key and site sheet; findings 1-5 are open. Whether Typical season and Spawning should be one mode is Daniel's call (finding 6).

### 2026-10-27 (pin checks pass on the iPhone)
- `scripts/verify_pins_device.sh` ran on Daniel's iPhone (unlocked, `passcodeRequired: false`) at 03:54: `MarkerEdgeTapUITests` passed (24.4 s) and `PinVoiceOverProbe` passed (14.5 s), `** TEST SUCCEEDED **`, xcodebuild exit 0, read from the log, not the wrapper. The 44pt tap target's Known broken line is removed: hardware, unlike the simulator, consults `hitRect`, and the edge tap landed there. Not done: the test was not run on device with `hitRect` broken, so it has been seen to pass on hardware, not seen to fail there.

### 2026-10-27 (VoiceOver probe off Known broken; Figma library icons)
- `PinVoiceOverProbe` passed 3 of 3 with `-test-iterations 3` on the iPhone 18 Pro simulator against live data (xcodebuild rc=0, `** TEST SUCCEEDED **`; each run read 28 of our pin labels, e.g. "Edmonds Pier, Fishing pier, rated Fair"). With the two earlier single passes that is five in a row since the snapshot rewrite, so its Known broken line is removed. The pin device checks are still not run: the iPhone was wired, paired and in developer mode but locked (`passcodeRequired: true`) at 02:49.
- Figma library: the placeholder circles became eight vector icon components (`Icon/sailboat.fill`, `figure.fishing`, `fish.fill`, `exclamationmark.circle.fill`, `xmark.octagon.fill`, `water.waves`, `flame.fill`, `flame`), 25 instances keeping each placeholder's color variable. Site Marker has a `Glyph` instance-swap property; shore and pier were swapped in on the review frame and drew. Also fixed against the code: Good pins and the Good cluster count drew white ink; the app draws dark on Good (white measures 2.31:1), so both now use `ink/on-fair`. Checked by screenshot of each component set and the review frame.
- App Store screenshots not taken: still night (the plan card reads the real clock), and the app has no clock override; adding one would put the on-screen time out of step with the live tide and weather data.

### 2026-10-27 (web map on the app's colors; version 38)
- Published the Washington Fishing Map as version 38 (1793093361-13fb) with the iOS 26 rating colors the app draws; live index.html read back equals the repo file plus the publisher's wrapper. Before publishing, live 1793089848-ed42 was compared with the repo and matched. `baseline.html` keeps the old colors on purpose: it is the first-published rollback copy.
- The page's color-blindness test failed on the new colors, and the failure was real: red vs orange under simulated deuteranopia is ΔL* 11.1 (dE76 19.5 light, 21.1 dark), under the page's lightness-only gate of 12. The app measures the same numbers on device (`CVDSeparationTests`, 2026-10-06) and passes because the pin glyph ink differs, white on red and dark on orange. The web pins already use that same ink rule (`glyphColor`), so the web test now applies the app's criterion (lightness, or dE76 30, or different ink) to every adjacent pair. Proven to fire: giving orange white ink failed both tests; restored, they pass. The old orange/yellow control no longer holds (12.7 light now), so the control is the red/orange pair instead.
- Checks: Node 198/198; `check-week.mjs --today 2026-10-27` all checks passed. Design system page republished as version 14 to drop its now-closed web map divergence.

### 2026-10-27 (design system page synced to the app's colors; version 13)
- Published the WA Fish Map design system as version 13 (1793092916-2856), from live 1793092690-fd1b, and read `tokens.json` and the pin preview back from live. The rating ramp now holds what `DS.Rating` resolves to on iOS 26 (prime #ff383c / #ff4245, good #ff8d28 / #ff9230, fair #ffcc00 / #ffd600, slow #0088ff / #0091ff). Those values were not taken from memory: they reproduce all six adjacent-stop ΔL* figures `RampLightnessTests` recorded on device (27.29 / 14.40 / 13.30 light, 27.27 / 15.79 / 13.25 dark); the older iOS 18 values the page's `-system` tokens held miss them by 1.5 to 3.8. Gray and the system fills are Apple's published values, not measured.
- Also stale and fixed on the page: badge labels are primary ink, not the rating color; "season may be closed" is a corner badge on a full-color balloon, not a pale balloon; Good and Fair pins draw a black glyph; fine print is `secondaryLabel`; Closed badge and the Rivers/Heat toggle fills added. The old "known divergences" (two ramps, yellow footer) are resolved in code and were removed.
- Found, not fixed: the published web map (`salmon-rivers/index.html`) still draws the iOS 18 palette (#ff3b30, #ff9500, #ffcc00, #007aff). Recorded on the page and in TASKS.md. Not checked by eye: the page was not screenshotted after publish.

### 2026-10-27 (Figma component library; design system page is stale on rating colors)
- Built a Figma component library from `DesignSystem.swift` (link in CLAUDE.md). Screenshot of its review frame checked: every state renders, badges show the 0.2 wash with a full-color stroke. Two Figma quirks cost a pass each: SF Pro listed by `listAvailableFontsAsync` but drew at zero width (`hasMissingFont`), so the styles use Inter; and paint opacity on a variable-bound fill was ignored, so washes are a separate layer at node opacity.
- Found: the published design system (Artifacts/design-system, synced 2026-09-20) lists the rating ramp as fixed literals (`rating-prime #f01c0d` "does not shift by appearance"), but `DS.Rating` has used `Color.red/orange/yellow/blue` since 2026-09-01, which do shift. It also predates the Rivers/Heat toggles and the Closed badge. Code is the source of truth; the page needs a sync (TASKS.md).
- Code Connect refused on both student teams: "You need a Dev or Full seat on an Organization or Enterprise plan".

### 2026-10-27 (Puget river reports re-checked: nothing new; PR 99 merged)
- Re-checked the Puget river sources at 01:45, a day after the first pass. Confluence Fly Shop's newest report is still Oct 10 (Atom feed), Pacific Fly Fishers' still Oct 7, The Guide's Forecast covers no Puget river, and Avid Angler's newest Skagit entry is still 9/10 (its only newer entry is Yakima trout, 10/20). Avid Angler refuses automated fetches (403); it was read in Daniel's own Safari. No change to `reports.js`; the Skagit entry stands, dashed. Its Oct 10 report passes 21 days on Oct 31, which matters only for adding, not for keeping.
- PR 99 merged at Daniel's instruction (merge commit `9265631`).

### 2026-10-27 (App Store screenshots: not retaken yet, and why)
- A /goal run built 1.0 on the iPhone 18 Pro simulator and captured the live set's six frames (Tacoma, Boston Harbor sheet, Seattle, San Juans, Spokane, Hood Canal, a location fix per region, 1206x2622). None were kept. The plan card's date chip reads the device's real clock, so at 01:36 every map frame said "Oct 27, 1:36 AM" with a Night badge; and the `-uiTesting` sheet loads the offline fixture, which has no protected-area layer, so the Boston Harbor sheet showed "Protected-area check unavailable". Retake in daylight, and get the sheet frame from the live app (tap a pin) rather than the seam. Resize with `sips -z 2778 1284` for the 6.5" slot.
- `scripts/run_sim.sh` stopped at its open-the-window step (Xcode 27 has no Simulator.app; `set -e` ended the run before the build). It now warns and carries on headless; the rebuilt app was confirmed on the device by its 01:35 binary.

### 2026-10-27 (old marketing page links fixed; version 10)
- `Artifacts/app-store-listing` republished as 1793090014-02d2 in a /goal run: Privacy and Support now go to the github.io pages App Store Connect uses (both answered 200), "Try It Here" is a plain link to the interactive preview artifact (an iframe of another claude.ai artifact was never going to load, and the probe for `demo/index.html` always failed), and the TestFlight "Flight" button and "In App Review" text became the public App Store link and "released Oct 27, 2026". Live read back equals the source plus one publisher wrapper.

### 2026-10-27 (overlapping guide pins grouped; map version 37)
- Guide pins closer than 30 px now draw as one pin with a count ("2 spot guides"); a tap opens a sheet listing them plus "Zoom in here", which fits them at 2x to 8x. It follows the Figma mockup's content but uses the page's sheet, not a popover, so it matches every other tap on the map. Guide pins moved to their own `#guides` layer above `#over`, so marks built later cannot cover them.
- New page check (guides, 390 and 1280 px) failed 4 on the old page (Kent under Codiga Park at both widths, and Fox Island under Browns Point on the phone) and passes on the new: 173 checks, 198 Node tests. Published as map version 37 (1793089848-ed42) on Daniel's go; the live page read back equals `index.html` plus the publisher's wrapper.

### 2026-10-27 (1.0 public in the App Store)
- Confirmed live at 01:22: the iTunes lookup by bundle id returns WA Fish Map 1.0, id 6807799974, released 08:12 UTC, and the store page answers 200. The same lookup with `country=us` still returned 0 at that moment while the lookup by id with `country=us` returned 1, so the empty result at release was cache lag, as the release entry read it.

### 2026-10-27 (1.0 (10) released; pin checks wait on an unlocked phone)
- Released on Daniel's explicit "Release now" (asked in session, recommendation was to hold for the stale screenshots and dead listing links). Read first through `app-ship`'s key: exactly one iOS version pending, 1.0 build 10, release type MANUAL. `POST /v1/appStoreVersionReleaseRequests` returned a release-request object with the version id (a 2xx: the client raises on any error status), and the version read back READY_FOR_SALE at 01:12:16. The public iTunes lookup by bundle id returned 0 results right after; that is propagation lag until shown otherwise, not a failed release. `ship.py` has no release command; the scratch call reused its client.
- Device pin checks not run: the iPhone was paired, developer mode on, but locked (`passcodeRequired: true`) and its Wi-Fi tunnel came and went. `scripts/verify_pins_device.sh` now does the run in one command. Device signing is proven: `build-for-testing` for `generic/platform=iOS` succeeded and the app is signed for team 877MLS29T9 with WeatherKit. Its pass detector was checked on the other session's real passing simulator log (accepted) and a copy with one test turned to failed (refused); its unlocked branch has not run.
- A `build-for-testing` aimed at the locked phone by id sat with a 245-byte log; aim at `generic/platform=iOS` to build, and let the test run name the phone.
- `PinVoiceOverProbe` passed once on the iPhone 18 Pro simulator in another session (00:59). Known broken still says it fails every run; one pass does not overturn an intermittent failure, and a repeat run was refused here because three simulators were booted.

### 2026-10-27 (one-map page looked over in a browser; link quirks closed)
- The one-map look-over was done by machine, not by hand: `check-week.mjs --today 2026-10-27` passed 163 checks at 320, 360, 390 and 1024 px, light and dark (Layers menu, month slider, three legend lines, 44 px targets, no horizontal scroll, the four old-page redirects). A scratch click-through at 390 and 1280 px then opened the Layers menu, turned on Seasons, Spot guides and Creel counts (link carries them), found 8 "N kept" count badges and 26 season shapes and tags, with no console errors. Screenshots showed the Skagit coho tag and the Kent guide pin drawn. The phone summary chips run off the right edge by design (`.dsum` scrolls sideways). Not covered: how touch feels on a real phone.
- Finding, not fixed: at the opening zoom the Kent guide pin (`three-friends`) is under the Codiga Park guide pin and the Duwamish spawning site. `elementFromPoint` at the pin's centre returns Codiga Park (390 px) or the Duwamish site (1280 px), and a real click there opened their sheets. Zooming toward Kent separates them (one wheel step on desktop, three on a phone), keyboard and VoiceOver reach the pin directly, and pin names are drawn apart from the pins, so they are not tappable. Separating or grouping overlapping guide pins is a design change to the live page, so it is a task, not an edit made here.
- Deep-link quirks closed: `Links.write` only calls `replaceState`, and loading `?mode=spawning`, `?mode=spawning&species=Chum` and `?mode=typical` in Chromium left `history.length` unchanged from its value at first script run, including the run that appends `&month=10`. The first version of that check counted the browser's own about:blank entry and failed on the unrewritten typical link too, which is how it was caught as a broken check rather than a page bug.

### 2026-10-27 (Artifacts organized; live pages stay one level down)
- PR 95: the seasons source moved into `Artifacts/salmon-rivers/seasons/`; the build writes only `seasons-data.js` (byte-identical), and `test/season-places.test.js` now rebuilds the full expected data, rivers included (seen to fail on a stale stop). The retired Fishing Year and Three Friends pages went to `Artifacts/archive/`. The three still-published pages were first archived too, then moved back: `~/bin/artifact-refs.sh` (invariants 28 and 29) only finds `Artifacts/<slug>/artifact.json`, so a deeper binding drops out of the checks with no error.

### 2026-10-27 (1.0 (10) approved)
- Read from the App Store Connect API with `app-ship`'s key, read-only: App Store version 1.0, build 10, `appStoreState` PENDING_DEVELOPER_RELEASE, release type MANUAL; review submission `4cef16a5` state COMPLETE, submitted 2026-10-10 02:28 UTC. So 5.2.5 is cleared: the "reply to Apple if rejected" and "check the recording shows the far-date state" tasks are closed, and the Known-broken review line is removed. Releasing is not done: it makes the app public and is Daniel's to trigger.

### 2026-10-27 (page check serves the live wrapper; month names fit at 360)
- The page check's screenshots showed the "Tap the map where you are" banner and the species panel open on load. Live never does: the publisher wraps the page in a doctype and `[hidden]{display:none!important}`, and the local server served the bare file, so `.metip`/`.sppanel` display rules beat `[hidden]` only locally. Ruled out first: PR 84's brace fix (the pre-fix page showed the same). `check-week.mjs` now prepends the wrapper copied from live 1793083287-e7f9, to `index.html` only, as the publisher does.
- On phones under 390 px the month names in the month card touched ("May"/"Jun" overlapped 1.8 px at 360, 0.4 at 375), breaking the 360 px fit promise. Fixed keeping 12 px text (`design.test.js` floor): 40 px label column, -0.03em tracking, 8 px card sides. The check now runs at 360 and asserts a 1 px gap; it failed on the old page and passes on the new. 320 px still crowds, below the promise.
- Published as map version 36 (1793084530-99d6) from main after PR 93; live index.html read back equals the repo file plus the wrapper. Seen in the desktop capture, not fixed: the Fox Island Fishing Pier label sits partly under a neighbouring spot pin.

### 2026-10-26 (monthly tide refresh retired)
- Decided: the `[you]` task to re-run `build_tides.py` monthly is retired, not automated. The map stopped loading `tides-data.js` when it moved to computing tides in the page (`tide-predictor.js` over `tide-harmonics.js`, node corrections from the date), so it never runs out; checked in `index.html`, which loads only those two. `tides-data.js` stays as the engine's test oracle. README updated to match.

### 2026-10-26 (map critique applied, version 34)
- Seven findings from phone and desktop captures, all applied and measured in a browser (`docs/design/2026-10-26-map-critique.md`). The worst was a blank Key button on phones: a desktop rule after the phone block won on source order. A test now pins the order.
- Decided: on phones the age line under the bar opens the stale-report notice and the bar drops its duplicate icon; Rivers becomes an icon. That keeps every control at 44 px with no scrolling from 360 px up.
- Decided: layer symbols draw at 55 percent so the coloured report rivers lead; full strength on focus.

### 2026-10-26 (river flow on site sheets is a link, not a fetch)
- Decided (Daniel's pick): live river flow reaches the map as a link to the gauge's USGS page, not a fetch or a bundled snapshot. The claude.ai frame blocks requests outside claude.ai, a snapshot would go stale within hours, and a Claude-app browser route would reach only desktop-app viewers.
- 99 launch and shore sites sit on a gauged river by the app's 150 m nearest-river distance (full-resolution lines, curated lake sites excluded; split rivers compete but only the run rivers.json marks gauged links); `build_rivers_tap.py` writes them as `siteRiver`. No saltwater site matched, and the curated-lake exclusion currently removes none, so it mirrors the app rather than changing today's output. Published as map version 33; checked in a local browser (Sedro-Woolley shows the Skagit gauge, a Hood Canal pier shows none, the Wynoochee river sheet unchanged).

### 2026-10-26 (Two Rivers Point confirmed by Sumner's parks plan)

- Decided: a stop OpenStreetMap lacks may be confirmed by a government plan that names and maps it (`place_check.plan`, label + https url); Daniel chose this over leaving the stop unconfirmed or editing OSM. Two Rivers Point is the first: Sumner's 2024 parks plan lists it as a natural area where fishing is allowed, its trail map puts the south-end trailhead at the White and Puyallup confluence, and TrailLink says the south-end parking is at Two-Rivers Point. The build refuses a plan without a label or with a non-https url (both checked). Sources: `docs/research/2026-10-26-fishing-year-stops.md`.

### 2026-10-26 (Fishing Year stops checked against OpenStreetMap)
- The Kent "Green River Boat Ramp" stop is an unnamed public concrete slipway in OSM (node 9727835924), 3 m from the point, so it is now confirmed and gets directions on the page. Two Rivers Point is not in OSM by any name; it sits at the White and Puyallup confluence, so it is plausible, but it stays "Location unconfirmed". Sources: `docs/research/2026-10-26-fishing-year-stops.md`.
- Decided: a confirmed place may record the OSM id (`osm`, `node|way|relation/<n>`) instead of a name when the feature is unnamed. An id names one exact feature, which is stronger than a name match. Shown to work: the real data passes `--check`; a bare number in `osm` and a confirmed place with neither name nor id both fail it.

### 2026-10-26 (marker edge-tap test lands, and what it cannot prove)
- The edge-tap test and its finding sat unmerged on `origin/test/marker-edge-tap-outside` (e750258, d3a8c57) while `main` still read "geometry only"; a fresh attempt today re-derived the same result. Landed that branch's test file as-is instead of a second version.
- Re-confirmed on the iOS 27.1 SDK simulator: with `SiteMarkerView.point(inside:with:)` returning `false` for every touch (compiled into the app, checked in the build log), a tap 0pt from the pin's centre still opened its sheet; a tap past the drawn 30pt frame did too, with the override returning `bounds.contains(point)`. MapKit selects by its own slop. So the planned control ("must go red with the rect removed") cannot be built in the Simulator.
- The branch's 2026-10-18 finding, carried here since it never reached `main`: on the iOS 27.0 simulator, `minimumTapTarget` at 1pt, at 140pt, and `point(inside:)` returning `false` all left the measured reach and the test unchanged. A lone pin's reach is MapKit's own: out to 50pt either side and 54pt above its centre, 25pt below.
- Decided: the test guards that a pin stays selectable from all four edges, not that `hitRect` makes it so. Whether hardware honours the rect is a device run, filed as a `[you]` task.
- Full UI target on the same simulator: 18 tests, 2 skipped (device-only), 0 failures, xcodebuild rc=0. `PinVoiceOverProbe` passed this once; one green run does not retire its Known broken line.

