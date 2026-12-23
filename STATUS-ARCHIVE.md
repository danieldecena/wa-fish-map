# WAFishMap — Decision log archive

Rotated out of `STATUS.md` to keep the live file readable. Append-only;
git holds the full history either way. Newest first.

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

### 2026-10-26 (river sources recovered, not recreated)
- The "lost" river-rules note and the `rivers-tap.js` / `sites.js` generators were never lost: they sit on the unmerged `origin/feat/one-app-2026-10-20` (commits a1fad96, 55d8fc0), whose page work reached `main` by another route. Restored as-is. Evidence: that branch's `rules.js` and `rivers-tap.js` are byte-identical to `main`'s; `build_rivers_tap.py` rebuilt `rivers-tap.js` byte for byte; `build_spawning_sites.py` rebuilt `sites.js` with identical data and only the header now naming the real script (it said `build_sites.py`, which never existed).
- Decided: the three files are generated or sourced again, not hand-maintained. The README says how to rebuild them.
- The Puget river reports pass was not repeated this session: the first pass ran the same day.

### 2026-10-26 (PR 55 close-out, one owner per page url)
- PR 55's open check is done: `NoteScopeTests` and `WaterbodyResolverTests` ran on a Mac (11 tests in 2 suites, pass) on a spare simulator, not the booted one another session was using. The `wa-fish-map-pr55` worktree was clean and removed.
- Decided: a folder whose page was folded into the main map keeps `published-in.json`, not `artifact.json` (PR 83). Fishing Year and Three Friends both still claimed the main url, so three files owned one url and the artifact register failed "url owned twice". The main map's binding is the only owner; the register (terminal-kit df69f22, version 9) now agrees on 85 bindings.
- The one-map-with-layers Design canvas (79zGaaVT) is recorded in `Artifacts/one-map-layers-design/`. It is a mockup; nothing in it feeds the live map.

### 2026-10-26 (Week page, deep links, tides, thin bar)
- Tides are bundled, not fetched. The published page runs in a claude.ai frame whose CSP `connect-src` allows only claude.ai origins, so the Week tab's live `fetch` to NOAA was blocked for viewers (it worked from the build container and a local Playwright page, which is why the spike passed). `scripts/build_tides.py` now fetches CO-OPS hilo predictions (MLLW, english, `lst_ldt`) for 26 stations and writes `Artifacts/salmon-rivers/week/tides-data.js` (45 days, 134 KB); `tides.js` reads it, the Week tab says through which date, and marine Typical-season sheets show "Tides today" from the nearest bundled station. The page makes no network request at all (a test greps `tides.js`, `week.js` and both pages for `fetch(`/`XMLHttpRequest`). Re-run the script at least monthly and republish `week/tides-data.js`.
- The 26 tide station ids were verified against NOAA station metadata (`mdapi/.../stations/<id>.json`, listed under `type=tidepredictions`, state WA) on 2026-10-26:

      9447130 "Seattle" 47.60264 -122.3393
      9446484 "Tacoma" 47.2667 -122.4133
      9447659 "EVERETT" 47.98 -122.223
      9444900 "Port Townsend" 48.11122 -122.759674
      9449880 "Friday Harbor" 48.545277 -123.0125
      9449424 "Cherry Point" 48.862717 -122.75858
      9444090 "Port Angeles" 48.125 -123.44
      9443090 "Neah Bay" 48.370724 -124.601585
      9442396 "La Push, Quillayute River" 47.912838 -124.63574
      9441102 "Westport" 46.90431 -124.10508
      9440910 "Toke Point" 46.7075 -123.96694
      9445478 "UNION, HOOD CANAL" 47.3583 -123.098
      9445303 "Seabeck, Seabeck Bay" 47.6417 -122.828
      9445133 "Bangor" 47.7483 -122.727
      9446969 "OLYMPIA, BUD INLET, PUGET SOUND" 47.06 -122.903
      9446281 "ALLYN" 47.3833 -122.823
      9445958 "Bremerton" 47.5617 -122.623
      9447427 "EDMONDS" 47.8133 -122.383
      9445753 "Port Madison" 47.705 -122.525
      9448794 "ANACORTES, FIDALGO ISLAND" 48.5183 -122.62
      9449211 "BELLINGHAM" 48.745 -122.495
      9447929 "Coupeville, Penn Cove, Whidbey Island" 48.2233 -122.69
      9443361 "SEKIU, CLALLAM BAY" 48.2633 -124.297
      9441187 "Aberdeen" 46.9683 -123.853
      9440846 "BAY CENTER, PALIX RIVER, WILLAPA BAY" 46.6233 -123.945
      9440581 "Cape Disappointment" 46.281 -124.0463

  `build_tides.py` and `tides.js` use short names (Everett, La Push, Union) and NOAA's coordinates rounded to 4 decimals.
- Typical season has no month control, so the `month` parameter applies to Spawning only.
- The Year page has no season anchors, so Week links to the top of `../year/index.html`. Follow-up filed in TASKS.md.
- Built in a local copy because the repo was unreachable, then applied here on top of a capture of live 1792491424-046f (the service's injected document skeleton stripped from index.html; geo.js kept as generated, the live copy differed only in number formatting). Four existing tests (controls x2, design spacing, typical deep-link guard) were rewritten for the thin bar and the links.js boot; each was watched failing on broken code.
- The page's "No network requests from the page" rule has no exception (README).
- The map's control card became one 56 px row on Daniel's request; on phones the mode switch is a menu and species a filter icon. Unselected mode labels measure 4.85:1 dark / 4.77:1 light.
- Tests: 62 Node tests in 4 new files (`week`, `tides`, `links`, `tabs`); 196 Node tests in all (193 pass, 3 skipped without the local db); `check-week.mjs`: all checks passed, lowest tab-label contrast 4.77 (light) / 4.85 (dark).
- The three standalone artifacts (Where Salmon Spawn, Washington Fishing Year, Three Friends Fishing Hole) were deleted 2026-10-26 after being merged into the main URL.

### 2026-10-20 (project docs brought up to date)

- Decided: CLAUDE.md, README and SETUP now cover the `Artifacts/` web pages,
  their bindings, the Swift-to-JS rating coupling, the four test suites and the
  six new data scripts, none of which they mentioned. CI is recorded as Xcode
  Cloud only. Decision-log entries from 2026-09-20 and earlier moved to
  `STATUS-ARCHIVE.md` (this file was 45 KB). `Artifacts/fishing-year` got a
  README. `.playwright-mcp/` is gitignored. No app code or `fisheries.json`
  change; the only data change is the Fishing Year sync below.
- Every fish artifact on the account now has its source in `Artifacts/`:
  Three Friends Fishing Hole added; published source captured for the design
  system, App Store listing, interactive preview and Inside WAFishMap. Fishing
  Year had been republished outside the repo (Green River timing note, Three
  Friends stop note); those edits were copied into `seasons.json` and the
  rebuilt `data.js` is byte-identical to the live one. The Washington Fishing
  Map and Creel Table matched the repo already.
- Not verified: the 1.0 (10) review state. Whoever next has App Store Connect
  access reads it and replaces the line under Known broken.

### 2026-10-18 (web pages: Washington Fishing Map, Fishing Year, creel)

- Summary only; the commits and the page READMEs hold the detail. The salmon
  rivers page became the Washington Fishing Map with a Typical season mode
  (540 statewide sites rated by a JS port of `FishingRating`, pinned to the
  Swift tests). WDFW creel counts reach map sites only through the reviewed
  `scripts/creel_crosswalk.json`. Washington Fishing Year moved its data into
  `seasons.json`, sourced against the 2026-27 pamphlet and emergency rules.
  Skagit River and Puyallup River coho rows were added to `fisheries.json`
  (PRs 54, 55; `docs/research/2026-10-18-*-coho.md`). Retro: `docs/NOTES.md`.

### 2026-10-14

- Decided: act on the 2026-10-14 design critique's three priorities (plan
  `docs/superpowers/plans/2026-10-14-design-critique-priorities.md`, PR 51).
  "What's biting" now leads the launch and pier sheets, below the
  protected-area qualifier and above the WDFW footer. Fine print moved from
  tertiary to `DS.Ink.fineprint` (secondaryLabel; measured on system and
  secondary background: light 3.44 / 3.30, dark 6.36 / 5.95), floor 3.0:1
  because secondaryLabel itself sits near 3.5:1. Closed chip rebuilt like
  RatingBadge. Recentre touch area 44pt, drawing unchanged. Rivers and Heat are
  real Toggles with a custom `LayerToggleStyle` (solid `DS.Chrome` fill and
  white label when on): the system button toggle style was tried first and drew
  a pale wash with tinted text, nearly unreadable in dark, so the fill is drawn
  by hand to match what `ToggleTintContrastTests` measures. Species menu is a
  pill; map chrome names its type roles. The App Store screenshots predate this
  and are refreshed at the next submission.
- Found: giving the toggles an accessibility identifier replaced the default
  one (the label), which broke `RiversCrashProbe`'s lookup by "Rivers". The
  probe now looks up `riversToggle`. Anything that finds chrome by label needs
  the same check after an identifier is added.

### 2026-10-09 (workflow: fixing an App Review rejection and shipping the fix)

- Found: Apple's rejection screenshot (Download link on the rejected item in
  App Review) showed the sheet in the "forecast doesn't reach that date" state
  with no Apple Weather mark and no legal link. The attribution was only drawn
  beside a real reading. Fixed in `e953b69`, shipped as 1.0 (10).
- Decided: read the reviewer's own evidence before replying or rebuilding. The
  text of a rejection is stock wording; the attached screenshot is what they saw.
- The steps that worked, in order:
  1. Download the screenshot from the rejected item, open it, and find the
     state it shows. Grep the code for where that state renders.
  2. Fix, then add a device test that puts that exact state on screen
     (`-planDaysAhead 60` in `UITestSeam` for this one). WeatherKit does not
     work in the Simulator, so only `scripts/verify_weatherkit_device.sh` or a
     direct `xcodebuild test` on the iPhone can observe the mark.
  3. Prove the new test fails on the old code: restore the previous file with
     `git show <sha>^:<path>`, assert the diff is non-empty, run the test, watch
     it go red, then `git checkout` the file back.
  4. Save to history, then ship with the `testflight-shipper` agent
     (`app-ship`: upload, wait, internal group). It refuses to upload if Apple
     already lists the build number.
  5. Outside testers are a separate, approved step:
     `/opt/homebrew/bin/python3 ship.py submit-beta wafishmap --build N` (flag
     is `--build`, not a bare number). Read `status` back; a dropped connection
     on 2026-10-09 left it not submitted, and one retry went through.
  6. On the App Store version page: remove the old build, Add Build, pick the
     new one, click Save, then read the page back. Replying to Apple and
     "Update Review" are Daniel's. Browser clicks that remove a build or press
     Save were blocked by the auto-mode classifier in Safari, so these two
     clicks are his by hand.
- Gotcha: `verify_weatherkit_device.sh` counts any non-simulator device, so an
  offline iPad makes it refuse with "more than one physical device". It was
  bypassed with a direct `xcodebuild -destination platform=iOS,id=<iPhone UDID>`.
- Gotcha: bare `python3` cannot run `ship.py` (needs 3.10+ syntax); use
  `/opt/homebrew/bin/python3`.
- Done 2026-10-09 7:28 PM: Daniel saved build 10 and resubmitted; Apple read
  back 1.0 (10) Waiting for Review. A Waiting-for-Review submission has no
  reply box, so the reply to Apple's Sep 24 message cannot be sent unless the
  submission is cancelled; the fix goes in the App Review Notes instead (saved
  and read back, 2421 chars, WeatherKit section now says the mark and link show
  in every state). The attached .mp4 was not played, so whether it shows the
  date-too-far state is unverified.

### 2026-10-09 (1.0 (8) was rejected again on 09-24; build 9 is with internal testers)

- Found: App Store version 1.0 (8) is Rejected and has been since 2026-09-24
  06:18. This file said "Waiting for Review" for fifteen days because nothing
  read the status back after the 09-21 resubmission. Read today from the
  submission page (id `4cef16a5-876e-4b53-88de-c9c1997adcbd`): three messages,
  Apple 09-21 00:18, Daniel 09-21 17:29, Apple 09-24 06:18; review date
  September 24 on an iPhone 17 Pro Max; guideline 5.2.5 again. Apple's text:
  "The issues we previously identified still need your attention", then the same
  ask as before, a physical-device screen recording showing where WeatherKit is
  used, sent as a reply and kept in the review notes. The version page does list
  `WAFishMap-WeatherKit-attribution-review.mp4` as the review attachment, and
  Apple attached its own `Screenshot-0924-061726.png`, not opened here. Not
  known: why the recording did not satisfy the reviewer. No reply was sent and
  nothing was resubmitted today.
- Done: 1.0 (9) uploaded from `1437920` through `~/developer/app-ship` and read
  back from Apple as VALID, in beta testing in the `Internal` group, not in
  `insideout`, beta review not submitted. The upload was accepted on the 1.0
  train. The submission page still shows build 8, Rejected, last updated by
  Apple, so the upload changed nothing there.
- Found, minutes later: build 9 is with outside testers too. `app-ship`'s run log
  has `submit-beta` at 18:13 and Apple now reads beta review APPROVED, external
  in beta testing, groups `Internal` and `insideout`. It was run from another
  session, which recorded it as Daniel's; the line above was true when read.

### 2026-10-09 (pin spoken text saved for build 9; the probe still fails)

- Decided: the pin and cluster label change from 2026-10-07 is saved and goes out
  in the next TestFlight build. Observed today on the iPhone 18 Pro simulator,
  iOS 27.0: the app builds, the unit plan ran 331 tests in 53 suites with none
  failing, and `PinSpokenTextUITests` ran 1 test and passed, printing
  `Boston Harbor, Boat launch, rated Good`. Not done: that test was not run
  against the old label and value split, so it has not been seen to fail.
- Found: the rewritten `PinVoiceOverProbe` fails 3 runs of 3 at its first
  `describe(pins())`, line 27, with "No matches found for Element at index 26".
  `allElementsBoundByIndex` resolves each element when `.label` is read, and the
  map has redrawn by then. It stops before `isOurs` or the zoom loop run, so
  nothing past that line is shown to work, and the cluster label has no on-screen
  coverage. Saved as it stands because the version before it could not pass
  either (it read `value`, which MapKit never exposes). It is in the default
  test plan, so a full default run goes red on it.

### 2026-10-07 (test plans linked: explicit default, unit plan second)

- Decided: the scheme lists two explicit plans, `WAFishMap` (default, both bundles)
  and `WAFishMapUnit`. Linking only the unit plan beside the automatic one emptied
  the automatic plan: the default run failed with "There are no test bundles
  available to test", while the untouched scheme listed 341 tests on the same
  simulator. That failure is the red the comparison was watched going.
- Observed (Xcode 27.0, `-enumerate-tests`): default plan = the pre-change set
  exactly, 331 unit + 10 UI; unit plan = the 331 alone. The unit plan then ran:
  331 tests in 53 suites passed.
- Not done: the Xcode Cloud workflow still only builds. Adding a Test action that
  uses `WAFishMapUnit` is a step in Xcode or App Store Connect; the API route
  needs the issuer id this Mac does not have.

### 2026-10-06 (colour-blind pass on the ramp: no ring, gate added)

- Decided: no ring channel. Measured with `WAFishMapTests/CVDSeparationTests.swift`
  (exact, resolved tokens, Machado 2009 severity 1.0, linear RGB, iPhone 18 Pro) and
  looked at in all four simulated frames (`scripts/cvd_check.py` regenerates
  them beside the pinned frames in `docs/design/ramp-check/`; not committed). Slow is safe. Criterion: a pair fails when dL* < 12 AND dE76 < 30.
- Numbers (dL* / dE76), light then dark:
  - deuteranopia: fair->good 12.71/18.8, 14.01/21.9; good->prime 11.11/19.5, 11.14/21.1
  - protanopia: fair->good 17.51/24.7, 18.99/28.8; good->prime 18.14/39.6, 17.79/40.4
- good->prime fails the colour test under deuteranopia in both appearances. It is
  carried by glyph ink (black on Good, white on Prime), asserted on the real views.
  fair->good passes but is the weakest pair and has no second channel: 0.7 L* above
  the floor in light deuteranopia, and in the dark frames the pins read as two
  yellows (Fair vivid, Good muted). If that ever matters, the ring goes on Fair, not
  Prime (the old "option C on Prime" note predates the ink observation); Good is ~85%
  of the map in season, so ringing it would ring everything.
- The gate fails the build when a token move leaves a pair neither separated by
  simulated colour nor by ink. It was watched failing first: the first version
  failed on good->prime until the ink channel was asserted; with the deuteranopia
  matrix swapped for identity, three control assertions went red.
- Plan's calibration claim corrected: pure red/green keeps a real lightness gap
  under a correct simulation, so it does not fail the dL*/dE criterion. The known-bad
  control is a green built to match red's simulated green channel (dL* 0.3, dE76 7.9).
- Simulated frames are approximate (P3 screenshots read as sRGB); the Swift numbers
  are the exact ones.
- Stale line fixed: "11pt dot above 150km" died with the dot renderer in `868aa35`.
- Runbook note: after the mutated run finished, `xcodebuild` stayed alive with the
  results final; killed by PID (matches the 2026-09-16 hang).

### 2026-09-21 (App Review rejection 5.2.5, WeatherKit attribution)

- Found: 1.0 (6) rejected under 5.2.5. Apple's message: the reviewer could not confirm WeatherKit attribution (Apple Weather mark + legal source link) and wants a physical-device screen recording showing where WeatherKit is used, in App Review notes, for every future submission.
- Decided: harden the attribution and ship a new build rather than reply-only. The old mark was 12pt, `.tertiary`, with only a chevron as the legal link. Now 20pt full contrast plus a labelled "Other data sources" link (`8339996`); the device UI test asserts both.
- Observed on iPhone 16 Pro: the device UI test failed with the legal-link id deliberately broken (live WSW 4 mph reading on screen, mark assertion passing), then passed unmodified in 7.7s.
- Uploaded from `562604b` via exportArchive; ASC refused 1 and 7 (`previousBundleVersion: 7`, so a 7 exists that this log did not create) and accepted **build 8**.
- Found: `1ced71d` (NDBC throwing URL) left `WAFishMapTests` uncompilable, so the unit suite had not run since. Fixed in `8339996`; 275 tests pass.

### 2026-09-21 (Workflow Audit & URL Safety)

- **CI Restored:** Configured Xcode Cloud (`ci_scripts/ci_post_clone.sh`) to replace the disabled GitHub Actions runners. Enforces the strict iOS 26 SDK requirement seamlessly using Apple Developer compute.
- **Testing Fixed:** `scripts/run_sim.sh` now correctly accepts a `test` argument, aligning with the `README.md` instructions and restoring command-line UI testing.
- **Safety:** Replaced force-unwrapped static URLs in `NDBCLoader` with throwing `invalidURL` constructions to prevent silent upstream parsing crashes.

### 2026-09-20 (rating ramp: one definition, contrast measured, closure becomes a shape)

- Decided: the ramp keeps deferring to Apple's system colours. The plan expected
  the stops to be too close in lightness and had granted a platform-deference
  exception for hand-picked literals. Measured on device instead: every adjacent
  pair clears ΔL* 12 in both appearances (slow→fair 27.3/27.3, fair→good
  14.4/15.8, good→prime 13.3/13.3), so the exception was not needed and was not
  taken. `RampLightnessTests` holds the numbers and fails the build if the gap
  closes.
- Decided: `FishingRating.color` returns `DS.Rating` and the four literals in
  `ColorRamp.swift` are gone. There were two ramps; the views drew the one that
  could not adapt, so the dark map drew the light ramp.
- Decided: the rating colour is no longer the badge's text colour. Label and
  wash moved together on one slider, so every state failed 4.5:1 in light and
  Fair reached 1.38:1. Label is `.primary`; the ramp keeps the fill and the
  stroke. Dark passed throughout beforehand, which is why this survived: a fix
  checked only in dark would have looked complete.
- Decided: **"season may be closed" no longer draws as a pale balloon.** This
  reverses the 2026-09-16 map-legibility decision (now in STATUS-ARCHIVE.md). That marker put the rating colour on
  the glyph, which measured 1.51:1 for Fair and 2.31:1 for Good against a 3:1
  floor. Neither fix that kept colour on the glyph worked: reaching 3:1 needs a
  glyph at L* ≤ 61.7, which means darkening Fair by 22.5 points until it is no
  longer yellow; and washing the balloon instead collapses the stops to ΔL* 3-9,
  failing the ramp's own gate. So the balloon now always carries the rating at
  full strength, and closure is carried by a badge subview
  (`SiteMarkerView.applyClosureBadge`) — a shape, so colour does one job.
  A subview rather than a badged `glyphImage` because a cluster's glyph is its
  member count, and overwriting it would trade one fact for another.
- Decided: the marker glyph's ink is picked by measured contrast against the
  balloon, not fixed to white. White failed on the light end of the ramp (Fair
  1.51:1, Good 2.31:1). A hardcoded list of "the light stops" would go stale the
  moment a token moves, and the stops are themselves dynamic.
- Observed: `** TEST FAILED **` from a compile error with zero tests run is
  indistinguishable from a firing assertion if only the verdict line is read.
  This happened twice in one session and nearly got written up as a successful
  control both times. Check the error count and the case count before reading
  any red as evidence.
- Observed: `withKnownIssue` wrapped around both appearances failed with "Known
  issue was not recorded", because the dark case genuinely passed. It caught its
  own misuse, which is the behaviour to want from it.
- Not done: nothing here has been looked at. The arm's-length check on the
  regional frame in both appearances is slice 6 and is the real gate. The
  numbers say the proxies pass; they do not say the map reads better.

### 2026-09-20 (slice 6: the frames were looked at, and the gate does not pass)

- Decided: the glyph ink rule is "white unless white fails 3:1", not "whichever
  ink contrasts more". The maximising version turned every glyph black,
  including Prime and Slow where white already clears the floor (3.57 and 3.52
  in light). It passed the contrast gate and looked wrong: white on a saturated
  marker is the platform's own convention. Caught only by looking at the frames,
  which is the entire argument for this slice existing.
- Observed: the ink rule works on screen. Orange carries black (white measures
  2.31 on it), Prime carries white (3.57). That second channel also helps Prime
  separate from Good, which was not planned for.
- Observed: the dark frame now draws the dark ramp. It previously drew the light
  one, because the literals could not adapt. Slice 1 confirmed by eye.
- **Not passed: slice 6's arm's-length gate.** The failure is in the observation,
  not demonstrably in the ramp:
  - Light frame is a genuine regional view and shows Fair, Good and Prime.
    Fair separates from Good clearly. Prime separates from Good, but weakly --
    consistent with their ΔL* of 13.3, the narrowest pair in the ramp.
  - Dark frame landed at a much tighter zoom and shows only Fair and Good. Two
    of four ratings at a non-regional zoom cannot answer "do the ratings
    separate in dark". It is not evidence either way.
  - Slow never appears in any frame, so the Prime/Slow collision flagged when
    the ramp was measured (within half an L* of each other, differing by hue
    alone) is still completely untested on screen.
  - The closure badge never appears in any frame, so the 14pt mark on a marker
    drawn at 0.8 has not been seen at all.
  - The light frame is roughly 85% Good. Separation reads there because the
    other ratings are rare exceptions, which is a much weaker test than a mixed
    map.
- Observed: the camera is not deterministic between runs of
  `scripts/app_store_screenshots.sh`. Two runs twenty minutes apart produced
  different regions and different zooms from the same 15 s wait, so the frames
  are not comparable to each other and cannot be a repeatable gate as they
  stand.
- Next: the gate needs a frame that contains all five states at a fixed camera.
  The `-uiTesting` seam already exists for the sheets and is the obvious place
  to add it. Until then slice 6 is open, and the plan's fallback (option C, a
  ring channel on Prime) should not be adopted or rejected -- there is no
  observation to justify either.

### 2026-09-20 (slice 6 passes, on a frame built to make it answerable)

- Decided: the ramp gate gets its own frames, `docs/design/ramp-check/`, taken
  at a pinned camera and a pinned month. The App Store frames could not answer
  it: they reframe themselves from the location fix, so two runs produced
  different regions and zooms, and in September they are ~85% Good, which tests
  nothing. `-uiTestingRegion lat,lon,span` is the fourth and last argument on
  `UITestSeam`, and it exists for the same reason the other three do.
- Decided: November at 47.95,-123.00 span 1.3. November is the one month that
  puts all four ratings in adjacent Puget Sound areas — Prime in 10/11/12, Good
  in 8-2 and 13, Fair in 8-1 and 9, Slow in 5/6/7 — so one frame holds the whole
  ramp.
- Observed: the span is load-bearing. At 2.0 the frame came back as a violet
  heat map with no pins at all, because `MapDetailLevel` hands pins over to the
  density overlay past 400 km of camera distance. That is the app working as
  designed, and it would have read as "the pins disappeared" to anyone who did
  not check the threshold.
- **Slice 6 passes.** Prime, Good, Fair and Slow are all separable at arm's
  length in both appearances, which is more than the three bands the plan asked
  for.
- Observed, and it corrects an earlier worry: the Prime/Slow collision flagged
  when the ramp was measured — within half an L* of each other — does not
  matter on screen. Red and blue differ so strongly in hue that equal lightness
  never confuses them. Lightness was the wrong thing to worry about for that
  pair.
- Observed: the weak pair is **Good against Fair**, not Prime against Good.
  Orange and yellow are adjacent warm hues, and since slice 4 both carry black
  glyphs, the ink channel gives no help telling them apart. They do separate,
  but they are what would fail first if a stop moved.
- Not tested, and the real remaining risk: **colour-blind reading.** Prime, Good
  and Fair are three adjacent warm hues separated mostly by lightness, which is
  the case deuteranopia and protanopia collapse. Slow is safe. The plan's
  fallback (option C, a ring channel) is the answer if this matters, and the
  gate as worded does not test it, so nothing here says it is fine.
- Observed: the closure badge works in both appearances. It inverts correctly
  (black circle in light, white in dark), stays legible on a marker drawn at
  0.8, and does not collide with a cluster's member count — which was the reason
  it is a subview rather than a badged glyph image.
- Still not verified: the 44pt tap target. It is a geometry assertion; an edge
  tap on hardware is the other half.

### 2026-09-20 (detail-sheet graphics, and slice 7's chrome trim)

- Decided: river flow draws as a range strip with a marker, never a bar.
  `flowRating` is non-monotonic on purpose -- bony and blown out are both
  unfishable -- so a filled bar would encode more-is-better, which is the wrong
  claim. `trackPosition` interpolates through the five percentile stops rather
  than along the cfs axis, because flow distributions are skewed: on a
  plausible day the median is 400 of a 1600 range, so a linear axis would put
  it a quarter along instead of halfway.
- Decided: the season ribbon rotates to start at the current month rather than
  anchoring on January. A November-to-February season splits into two
  disconnected blobs at opposite ends of a fixed strip, which is the most
  misleading case it could have. Every card rotates identically, so species
  stay comparable on one sheet. Both the contiguous run and the January-anchored
  split are asserted, so the reason is a test rather than a comment.
- Decided: a typical-size bar was considered for the species card and rejected.
  The silhouette already scales with weight, several weights are flagged
  unverified in `SpeciesSize`, and halibut beside rainbow trout has no honest
  shared axis.
- Observed: the ribbon's risk mark shipped white on first draft, which is the
  same 1.51:1 defect slice 4 fixed on the map. Caught by looking at the rendered
  sheet, not by any test. Fixed by reusing `SiteMarkerView.glyphTint(on:)` so
  the ribbon and the map cannot drift apart, with a test pinning both to one
  rule. Second time today that looking found something every green check missed.
- Observed: the shipped App Store river frame was a screenshot of an error
  message. `-uiTesting` loads the bundled fixture and never calls USGS, so the
  sheet could only render "couldn't reach USGS". `fixtureFlow` gives it the
  gauge's own p75 -- deliberately off centre, where a marker pinned at the
  median would hide an axis that was not being applied at all.
- Decided (slice 7): the header is one row. The light-hint sentence moved to the
  info popover, the duplicated sun/moon glyph is gone, and date and time sit
  behind one button that opens a graphical picker. The compact `DatePicker`'s
  pills ignore `controlSize` and were what forced the bar onto two lines.
- Decided (slice 7): a cluster is named for its lead member only. MapKit's
  default "<first member> +N more" draws under a badge already reading N, and
  those labels were most of the regional frame's clutter. The count survives on
  the badge and in the accessibility value.
- Still blocked on a human, unchanged: the ASC resubmit and the on-device
  VoiceOver pass.

### 2026-09-17 (Rivers watchdog kill)

- Found: tapping Rivers could kill the app. Not an exception — a FRONTBOARD
  `0x8BADF00D` **scene-update watchdog** termination, "exhausted real (wall
  clock) time allowance of 10.00 seconds", 28.1s of CPU. Three such reports sit
  on the device; **two of the three** (`WAFishMap-2026-09-16-152618`,
  `WAFishMap-2026-09-17-142141`) carry the identical triggered-thread stack:
  `syncRivers` -> `MKMapView.addOverlays` -> `MKOverlayContainerView
  _considerAddingDrawable:inAddRect:` -> `NSConcreteMapTable objectForKey:`.
  The third, 35s after the first, is in SwiftUI environment machinery — a
  follow-on while still thrashing.
- Decided: the overlay **count** is the cost, not the geometry. `rivers.json`
  holds 1,319 rivers made of **18,287 reaches**, and `syncRivers` added one
  `MKPolyline` per reach in a single `addOverlays` call on the main thread.
  Reaches that share a colour and a width now go in together as
  `MKMultiPolyline`, so the same 49,693 coordinates reach the map as roughly a
  dozen overlays — bounded by the number of distinct styles, which no amount of
  hydrography can grow. `39c757e`.
- Verified, matched pair on one iPhone 16 Pro, same probe, same conditions: a
  poll loop whose floor is 30s took **48.1s and 48.8s** before the change and
  **30.9s** after. Main-thread blocking on the toggle goes from ~18s to ~0.9s,
  against a 10s watchdog allowance. `riverSheetOpened=true` on both, so rivers
  still draw and are still selectable.
- Honest limit: **the kill itself was never reproduced on demand.** Tapping
  Rivers on the pre-fix build survived every attempt, at the regional span the
  camera eases to and pulled back to the whole state. So this is the *mechanism*
  measured before and after, plus two crash stacks naming it — not a reproduced
  crash made to disappear. The precondition that turns ~18s of blocking into one
  contiguous >10s scene update is still unknown.
- Found: `riverTap` finds the nearest river from the model, never from overlay
  hit-testing, so per-reach overlay identity was never load-bearing. The two
  coordinator tests that told rivers apart by `MKShape.title` now tell them
  apart by style.
- Done: merged as #46 (`5bdbc6d`), archived Release and uploaded to ASC
  (`** EXPORT SUCCEEDED **`, `UPLOAD SUCCEEDED with no errors`). The archived
  binary carries `RiverMultiPolyline`, checked with `strings` on the product
  rather than inferred from the repo. ASC refused CFBundleVersion 6 as already
  used, so Xcode retried with the next free number; **that number was not
  observed** — no issuer id on this machine for the ASC API, and the delivery
  log never prints it. Confirm it in ASC rather than assuming 7.
  Re-checked 2026-09-17: the number is not recoverable locally by any route.
  Every archive's Info.plist reads CFBundleVersion 1 (Organizer rewrites it at
  export, not in the archive), no exported ipa was kept, `DistributionLogs/` does
  not exist and the only altool logs are from 09-02. An ASC API key is on disk
  (`~/.appstoreconnect/private_keys/AuthKey_9528366F2G.p8`) but the issuer id is
  not, and appstoreconnect.apple.com has no signed-in session in Chrome. It takes
  Daniel's sign-in.
- Note: this is **not** iPad work. `FishingMapRepresentable.swift` is
  byte-identical on `main`, so 1.0 (6), in App Store review at the time, has the
  defect. Decided to fix on `main` and upload a replacement build.
- Note: `-only-testing:` naming a **Swift Testing** function ran **zero** tests
  and still printed `** TEST SUCCEEDED **`. It was nearly accepted as proof that
  a mutation had not broken anything; only the whole-suite run caught it. Filter
  to the target, then read the `Test run with N tests` line.

### 2026-09-16 (1.0 (6) submitted for App Store review)

- Decided: ship iPhone-only (#43, `TARGETED_DEVICE_FAMILY = 1` on the app
  target). ASC blocked Add for Review on missing 13-inch iPad screenshots, and
  the iPad layout was never verified. Test targets stay 1,2.
- Decided: build 6 archived from the #43 branch with release Xcode; the archived
  app reads `UIDeviceFamily [1]` and empty `NSPrivacyCollectedDataTypes`. ASC
  refused 5 (-19232) and accepted 6.
- Submitted 1.0 (6) at 3:18 PM, observed as Waiting for Review, manual release.
  ASC App Privacy published as Data Not Collected (observed after reload).
- ASC listing changed: support URL -> `support.html` (live, carries the contact
  email Guideline 1.5 needs); keyword "WDFW" replaced by "trout,lakes"; review
  notes rewritten (the old ones pointed reviewers at `-uiTesting`, which they
  cannot set). `docs/app-store/listing-draft.md` now matches ASC.

### 2026-09-16 (build 4 uploaded; Apple API review items landed)

- Decided: build 4 archived from main 66c16ba with release Xcode and uploaded;
  ASC refused 3 (-19232) and accepted cfBundleVersion 4 (ContentDelivery.log).
  Carries data batch 2 (#32), recenter on live location (#33), Grant walleye
  reservoirs (#34), unified Maps directions URL on 18.4+ (#35), glass area
  labels (#36), Baker Lake removal (#37), lake species filter (#38, #39).
- Decided: the MapCoordinatorTests "hang" was another session's UI-test launch
  killing the unit-test host on a shared simulator (reproduced, rc=65 after
  607s). No code change; the one-session-per-simulator rule is in the ios-build
  runbook.
- Unverified: #35's route rendering (Maps stopped at its first-run ads sheet);
  #33's live-location path has unit tests but no UI coverage.
- Open, from the Apple API review: the privacy label declares Precise Location
  collected while the prompt says location stays on device (your call, ASC and
  PrivacyInfo change together).

### 2026-09-16 (inland launches rated only on species their WDFW lake lists)

- Decided: a launch matched by `Lake.match` to a lake with a WDFW species list
  keeps only statewide/county species that list supports
  (`FreshwaterGuide.fishery(county:waterbody:lakeSpecies:)`, explicit
  `wdfwLakeSpecies` map; unmapped species such as Rock Bass are kept, waterbody
  rows are never filtered). Pin and sheet both read `fishery(for:)`.
- Observed, September, live WDFW launches (477; 452 inland; 199 lake-matched with
  species): ratings went from 199 Good to 179 Good, 12 Prime, 6 Fair, 2 no data.
  Species lists changed at 172 of 199. Colour stays mostly Good because Rainbow
  Trout and Largemouth Bass both carry September as a good month.
- Decided: cutthroat stays dropped at eastern lakes. WDFW's only cutthroat layer
  is "Coastal Cutthroat", listed at 0 of 325 lakes east of -120.5; keeping it
  would put 49 Prime on mostly bass/walleye water with no data behind it, the
  over-claim this filter exists to remove. Piers are not lake-matched and unchanged.

### 2026-09-16 (Baker Lake sockeye row removed: no launch reaches it)

- Decided: drop `byWaterbody["Baker Lake"]` and its `waterbodySites` entry. The
  WDFW launch layer (MapServer/0, 477 of 477 rows) has no "Baker Lake", "Baker
  Lake Resort", "Horseshoe Cove" or "Kulshan Campground" (only "Baker River",
  below the dams), and the pier layer (63 rows) has no Baker name; Moses Lake and
  Billy Clapp Lake in the same query do match. The season-risk stamp test now
  decodes an inline guide and was watched failing with the byWaterbody stamp removed.

### 2026-09-16 (data pass, second batch)

- Decided: applied the settled UNSUPPORTED calls and the sourced additions from
  `docs/research/2026-09-16-datapass-{unsupported-verdicts,additions}.md`.
  Removed the statewide kokanee row (65/653 lakes) and the Grant and Okanogan
  smallmouth rows; Area 13 squid best Dec-Jan, Area 9 squid good from
  September; reworded the Area 2-2 fall Chinook note (its source is a
  secondary report, so it defers to WDFW). Added Area 7 spot shrimp, summer
  hatchery Chinook in Areas 10 and 11, halibut in Areas 9 and 1, Area 6 summer
  squid and Area 1 black rockfish.
- Corrected four agent-proposed rows against their own sources before applying
  (Area 10 Chinook had no June/September, Area 7 shrimp no July, Area 9 halibut
  June is open, Area 1 rockfish months had no source). Two halibut notes were
  reworded because `noSpeciesNoteStatesADate` rejects "Aug-Sep".
- Not added: Area 12 summer Chinook (south of Ayock Point only; the map cannot
  split Area 12), Area 7 summer Chinook (no dated source), statewide perch and
  crappie (fail the statewide rule), Area 2 surfperch (no month source), spot
  shrimp in 8-1 to 13 (closed 2025 and 2026). Grant walleye stays but rates at
  trout-only lakes; per-reservoir rows filed as a task.

### 2026-09-16 (final data pass against WDFW)

- Decided: a month a fishery is closed, or release-only for that species, is
  not a good or best month, even though the rating is editorial timing. Rows
  whose fishery does not exist were removed: Area 13 chum (release-only), Area
  13 crab and crab snaring (closed until further notice), Area 12 lingcod
  (closed year-round), Area 7 blackmouth (closed Oct 1-May 14). A salmon month
  was only changed where the 2025-26 agreed fisheries and the 2026-27 proposals
  agree, so it is not a one-year quirk.
- Applied every WRONG item from the three reports in `docs/research/`
  (2026-09-16-datapass-{puget,coast,freshwater}.md, each with source URLs and
  quotes), plus the UNSUPPORTED items with a clear fix: Areas 10/11 blackmouth
  best April, Area 7 halibut good Aug/Sep, the Area 5 "odd days" and Area 13
  "winter/spring only" clauses, softer rock bass and Mason perch notes, Yakima
  channel catfish removed, and seasonRisk rows for ocean coho, black rockfish
  and halibut September.
- Freshwater county rows that described one waterbody were removed rather than
  reworded (Stevens/Ferry kokanee, walleye and net-pen rainbow; Douglas
  triploids and walleye; Spokane redband; King coho; Chelan Chinook; Yakima
  smallmouth; Kittitas wild rainbow and cutthroat), so those launches fall back
  to the statewide rows. Same rule as the Spokane River refusal.
- Not done: the OMISSION lists (new species such as spot shrimp, summer
  hatchery Chinook, statewide perch and crappie) need their own sourcing; and
  UNSUPPORTED items left for judgement (statewide kokanee, Grant/Okanogan
  smallmouth, Grant walleye, Area 2-2 fall Chinook note, squid timing in 9/12/13).
- Verified: every edit asserted the old value before writing (67 plus notes);
  unit suite 264 tests passed, rc=0, with the built bundle's fisheries.json
  byte-identical to the edited file.

### 2026-09-16 (launch indexing profiled on device)

- Decided: launch indexing needs no further work. No A7 device can run an iOS 18
  app (the floor is A12), so it was profiled on the paired iPhone 16 Pro (A18
  Pro, iOS 27.0) instead: Release build, `xctrace` Time Profiler over a 25 s
  launch, symbolicated with the build's dSYM, inlined frames resolved per
  address with `atos -i`. Main-thread CPU: `indexWaterbodies` 31 ms (28 ms of
  it `Lake.match`), `indexSitesToAreas` 8 ms, `indexPiersToAreas` 1 ms, about
  40 ms in all. (The simulator timings above are not a baseline for this:
  `indexSitesToAreas` was timed there before its fix and not after.) Bigger launch costs are decoding:
  GeoJSON collections 82 ms, protected areas 56 ms, USGS flows 54 ms, rivers
  43 ms. Control: `loadRiverStats`, which xctrace named itself, read 33 ms both
  ways. Not measured: an A12 phone, the oldest that can run the app,
  which will be slower by an unknown factor.

### 2026-09-16 (Silver Lake is not North Silver Lake)

- Decided: direction words (upper/lower/north/south/east/west) are still
  ignored when looking for a shared lake name, but must agree between launch
  and lake. The Spokane County "Silver Lake" launch sits 67 m from Silver
  Lake's NHD shore and 144 m from North Silver Lake's (a separate 71-acre
  lake, whose WDFW point is inside that polygon), yet matched North Silver
  because Silver Lake's own point is outside reach. Against all live launches
  the rule changes 3 of 206 matches, each to no lake facts: Silver Lake,
  Caliche Lakes (was Upper Caliche) and Elton Pond (was Elton Pond North).
  None is shown rather than a guess.

### 2026-09-16 (same-name rivers split; guidance tests merged in)

- Decided: a river name splits into separate features where its NHD pieces
  sit more than 40 km apart (unrelated rivers 77-236 km; gaps inside one
  river at most 24.6 km). Split runs get creek-style ids; only the run
  nearest the name's USGS gauge is `gauged` and owns flow stats and colour.
  Split rivers, like creeks, never resolve a waterbody note. 6 names -> 13
  runs; 1302 of 1312 features unchanged. The 4 new tests fail with
  `isSplit` forced false. 956fcde.
- Decided: took the site/pier/river/popover guidance UI tests from the
  unmerged `test/guidance-on-every-sheet` branch but not its heat change,
  which zero-weights poor and unrated spots: a product change, not a fix.
  Its river preselect was renamed to `River.ID` for the MKMapView view.
- Observed: Harper Pier (CLOSED) draws a gray pin and a gray Closed badge
  on live data. The iPad buoy reload fix is unit-green but not seen on an
  iPad (one simulator at a time).
- Observed: no `Simulator.app` exists in either installed Xcode; the running
  Simulator window was launched from a since-replaced bundle, so it cannot be
  reopened by path or bundle id. An auto-commit hook also committed session
  work under its own messages twice (efb3a8b, cd6ef01).

### 2026-09-16 (launch indexing measured)
- Decided: filter rivers once per `indexWaterbodies` pass, not per site. Measured
  with a throwaway Swift Testing timer on the real bundled rivers (1,312), lakes
  (653) and guide, plus 480 synthetic inland launches, iPhone 17 Pro simulator on
  Apple silicon (not an A7 device), 5 runs: `indexWaterbodies` min 142.3 / median
  146.4 ms before, 100.8 / 102.3 ms after; `indexSitesToAreas` 107.7 / 109.9 ms.
  The per-site `filter` alone was 36.7 / 37.1 ms, about 25% of the pass.
  Resolved counts unchanged (256 waterbodies, 215 lakes). `indexSitesToAreas`
  got the same fix afterwards (6be7588), not re-timed. The timer ran 2.5 s, so it was not kept; A7 profiling stays open.

### 2026-09-16 (privacy manifest declares nothing, on purpose)

- Decided: `WAFishMap/PrivacyInfo.xcprivacy` is all-empty: no tracking, no
  collected data, no required-reason APIs. Grep found no UserDefaults, file
  timestamp, boot-time or disk-space calls, and no third-party packages. The
  user's location never leaves the device: WeatherKit is queried with the
  launch site's coordinate, and WDFW/NOAA/USGS/NDBC requests carry only fixed
  queries or station ids. Adding any of those APIs, an SDK, or a request that
  sends the user's position means updating the manifest and the App Privacy
  answers together. Verified the file ships in the built .app.

### 2026-09-16 (privacy manifest matches ASC Location answers)

- Supersedes the empty collected-types decision above for nutrition-label
  consistency. ASC App Privacy declares Precise Location, App Functionality,
  not linked, not tracking. `PrivacyInfo.xcprivacy` now declares the same
  `NSPrivacyCollectedDataTypePreciseLocation` entry. Required-reason API
  array stays empty (still no UserDefaults / file-timestamp / boot-time /
  disk-space). WeatherKit and map providers receive coordinates needed for
  the request (plan site or area/station), not a retained user profile — same
  story as `docs/app-store/privacy-policy.md` and the live GitHub Pages URL.
  Tracking remains false; no tracking domains.

### 2026-09-16 (Location is not collected; reverts adda11f)

- Decided: the manifest and ASC answer declare no collected data. Apple counts
  data as collected only when it leaves the device. The user's fix drives the
  camera only (`FishingMapView` recentre); `PlanWeatherView` and
  `DirectionsButton` send the launch's `site.coordinate`, and WDFW/NOAA queries
  are statewide or by station. Adding a request that carries the user's fix
  means re-declaring Precise Location in both places.

### 2026-09-16 (the Oregon marine polygon is hidden, not seeded)

- Decided: drop WDFW's "Oregon" area (North of Falcon, WAC field "Oregon's
  Rules") in `MapScope.filter(marineAreas:)`. Oregon regulates those waters, so
  seeding Washington guidance there would be wrong, and the user confirmed the
  app is Washington only. Matched on `areaName`, not a WAC prefix, so a WDFW
  format change cannot empty the whole layer. `MapScopeTests` failed with the
  filter reverted and passed with it; unit suite 208/31 passed, rc=0.

### 2026-09-16 (GitHub Actions billing dropped)

- Decided: removed the GitHub Actions billing item from TASKS, Known broken and
  Next Up at Daniel's request. PR #4 already merged (13c45d4); CI stays unrun
  until billing is revisited.

### 2026-09-16 (strict-concurrency warnings cleared)
- Decided: clear them with isolation annotations, not code changes. The
  immutable statics (USGS date formatter, two test regexes) are
  `nonisolated(unsafe)`; test suites calling main-actor statics and the XCUITest
  class are `@MainActor`. Clean build-for-testing: 0 concurrency warnings, 5
  unrelated lint warnings left. Unit suite 198/29 passed, rc=0 (`30fd9d9`).
- `indexWaterbodies()` cost on the live bundle is still unmeasured (plan Step 5):
  three simulator attempts died to contention (server died, boot timeout,
  shutting down). The instrumented build sits detached in `../wa-fish-map-timing`.
- The project CLAUDE.md names the simulator `iPhone`; no such device exists now,
  only `iPhone 17 Pro`.

### 2026-09-16 (flow stats checked against USGS, not just on screen)

- Decided: "Stamp the remaining 6 flow-stat gates" was never defined (coined once
  on 2026-09-03). Redefined as a source check and built as
  `scripts/verify_river_stats.py`: every bundled percentile row compared with
  nwis/stat, and each river's live reading traced to the band it draws.
- First run: 69 of 77 rivers matched exactly; 8 had drifted because USGS rolled in
  water year 2026 (Chehalis 1/15 p50 5320 -> 5180). Regenerated `river_stats.json`,
  same 77 rivers and same gauges; re-run 0 drift. The stale table was the failing
  input, the regenerated one the passing input.
- Swift resource tests not re-run (simulator held by another session); their
  invariants (12 months, 5 ascending percentiles, >=10 years, 10 Feb-28-only
  gauges) were checked on the new file in Python.

### 2026-09-16 (the waterbody river tier, and the Spokane row refused)

- Shipped the river waterbody tier (plan
  `docs/superpowers/plans/2026-09-16-river-waterbody-tier.md`, five slices). An
  inland launch or pier now inherits a river's `byWaterbody` rows when it sits
  within 150 m of that river's line: `River.nearest` (pure, confluence-aware),
  a curated-first resolver on `FreshwaterGuide`, and a precomputed
  `FishingMapModel.indexWaterbodies` index so pins never re-scan geometry on
  render. The reachability gate in `NoteScopeTests` now accepts an exact river
  name from `rivers.json` as well as a curated facility, with a misspelled-river
  control proving it still fires.
- **Refused the Spokane River row (plan Task 5, Step 2b — no data change.)** A
  single river-wide note is not defensible: the WA reach's trout rule changes
  reach by reach. Above Nine Mile Dam to the Idaho line is selective-gear,
  release-all-but-hatchery, closed Mar 16 to late May (the classic wild-redband
  fly water). Long Lake and Little Falls reservoirs run landlocked-salmon rules.
  The lower Spokane Arm of Lake Roosevelt is year-round, limit 5, adipose-clip
  retention. Gear, season, and bag structure all differ, so "catch-and-release
  for wild redband" is true only on the top reach and cannot ride the whole
  river. Sources: WAC 220-312-050 entries #308/#197/#187/#191
  (https://app.leg.wa.gov/wac/default.aspx?cite=220-312-050,
  https://www.law.cornell.edu/regulations/washington/WAC-220-312-050); Spokane
  Falls TU reach guide (https://spokanefallstu.org/guide-to-fishing-the-spokane-by-marc-fryt/)
  and Lake Roosevelt redband rule
  (https://spokanefallstu.org/columbia-river/new-fishing-rules-effect-lake-roosevelt-protect-redband-rainbow-trout/).
  If a row is ever wanted, scope it to "Spokane River above Nine Mile Dam" as
  its own curated waterbody, not to the river name.
- So no river ships a `byWaterbody` row yet; Baker Lake (a curated lake) stays
  the only row. The tier's plumbing is proven by unit tests
  (`WaterbodyResolverTests`, `FishingMapModelTests.anInlandLaunchBesideARiverGetsTheRiversRows`),
  not by a screenshot — there is no river row to photograph, which is the honest
  state, not a skipped step.

### 2026-09-16 (finished means a public App Store release)

- Decided: the project's end state is a public App Store release, not a private
  TestFlight beta. The plan runs in four phases: feature-complete, release hardening
  (privacy manifest, attribution, offline states, accessibility), store listing,
  then ship. Its 19 new items are in `TASKS.md`. Plan file:
  `~/.claude-work/plans/twinkling-gliding-neumann.md`.

### 2026-09-03 (the inbox was 11% ours, and none of ours was news)

- Drained this project's share of the capture queue: 214 of 1,965 rows, now 0.
  Backup at `~/.claude/pending-suggestions.tsv.bak-20260903-225852`; the queue
  itself is down to 1,751.
- Nothing was filed, and that is the result rather than a shortcut. All 214 rows
  were read. Every finding is already in this decision log or is transient
  narration ("PR #4 is open with 38 commits"), and every proposal is done, is
  already a `TASKS.md` item, or was an instruction to the assistant mid-turn
  ("Report the device result the moment it lands"). Two looked like live defects
  and were checked against the code rather than assumed: Boston Harbor's
  freshwater misclassification is fixed and asserted in `FishingMapModelTests`,
  and the walleye "Prime at 11:59 PM" note names `bestTime`, which is display-only
  and reaches `SiteDetailSheet` but never the rating.
- The task was mis-scoped, which is why it looked enormous. The queue is
  **global**, not this repo's: `~/.claude/pending-suggestions.tsv` spans 117
  sessions across every project, and `inbox.py file` writes to `~/TASKS.md` by
  default. Filing it here would have moved other repos' work into this one. What
  is left is theirs to drain: 497 home, 461 unattributed, 190 headwaynurse, 169
  `.claude`, 96 radio, 58 Tools.
- The capture hook produces roughly one row per two assistant turns and nothing
  consumed it, so the queue is a transcript rather than a backlog. Read for what
  a session might have dropped, not as a list to work through.
- Method note, because the first attempt reported nothing and looked like it
  worked: `inbox.py` derives a row id from the line **including its trailing
  newline**. Hashing the stripped line produced 214 plausible six-hex ids that
  matched nothing. The tool refused on the first one, and the row count was
  unchanged - which is the only reason it was caught.

### 2026-09-03 (the camera residual was never about the load)

- Closed the "pre-load residual", and the description of it in Known broken was
  wrong. The WDFW load had nothing to do with it. `userGesture` set
  `userMovedCamera` through `DispatchQueue.main.async`, so the claim landed one
  runloop turn after the touch, while every reader of the flag is synchronous -
  the `onChange` that eases to a location fix, and the initial fit. Any fix
  delivered in the same turn as a gesture read `false` and recentred a camera
  the user had just moved. Pre-load was simply when a first fix is most likely,
  not the condition.
- Fixed by writing the flag synchronously. The hop is still correct in
  `regionDidChangeAnimated` and stays there: MapKit can raise that from inside
  `updateUIView`'s own `setRegion`, whereas UIKit dispatches a gesture action
  outside SwiftUI's update pass, so there is nothing to hop off.
- Observed failing first. The three new `MapCoordinatorTests` went red on the
  two claims and green on the control before the fix, which is what separates
  "claims the camera synchronously" from "claims it for any recognizer at all".
  A constant binding cannot see a write, so the tests bind the flag to a box.
  171 tests -> 174, all passing, `** TEST SUCCEEDED **`.
- Standing lesson, since this is the second stale Known-broken entry this week:
  a disclosed residual is a hypothesis with an expiry date. Reproduce it before
  writing a fix for it - this one had been narrowed twice by unrelated commits
  and its stated cause no longer matched the code at all.

### 2026-09-03 (four counties, checked against WDFW rather than recalled)

- Decided: Pierce, Mason and Thurston get freshwater overrides; **Kitsap keeps
  the statewide default on purpose.** Every species present in more than 15% of
  Kitsap's 13 WDFW lowland lakes is already one of the statewide four (Rainbow
  76%, Largemouth 53%, coastal cutthroat 30%). Recording that so the item is not
  reopened as unfinished - a county with no entry is now an answer, not a gap.
- The evidence is WDFW's own lake database, not recall. Its lowland-lakes view
  takes `county[]` and `species` as term ids, so a species can be counted across
  every lake in a county: Yellow Perch is in 73% of Thurston lakes, 60% of
  Pierce, 40% of Mason and 7% of Kitsap. Rock Bass is the sharper signal - WDFW's
  own species page names King, Pierce, Snohomish and Thurston and calls it "not
  common in the state", which is exactly what a county tier is for.
- King and Snohomish were scraped as the control. Without them there was no way
  to tell a defensible bar from an arbitrary one, and they disagree: King's
  Yellow Perch override sits at 100% of its lakes, Snohomish's Smallmouth at
  10%. So the tier is editorial, not threshold-driven, and the new rows were
  chosen to sit at or above the stronger of the two.
- Fixed while verifying, both shipped defects rather than improvements:
  - King's Yellow Perch peaked in Aug-Oct. WDFW says the bite is "best in the
    summer after they finish spawning in April-May" and "begins to decline in
    the fall". Corrected to Jun-Aug best, May/Sep good, and the new counties
    carry the corrected months rather than inheriting the wrong ones.
  - Spokane's Rainbow Trout note read "Liberty, Newman, and other lowland
    lakes." Those are two specific Spokane County lakes, so the note was wrong
    at every other freshwater site in the county - the same defect
    `NoteScopeTests` was built for, in prose its regex does not match. This is
    the second instance of the "Potholes" class, and it confirms the rule binds
    the editor and not just the test.
- Observed, not inferred: WDFW's live layer returns `CountyName` as a bare name,
  and the four keys match exactly against 477 statewide sites (Pierce 15, Mason
  23, Thurston 18, Kitsap 12). A key like "Pierce County" would have made the
  override silently never fire. Suite: 171 tests in 26 suites pass, UI target 4
  with 1 device-gated skip, `** TEST SUCCEEDED **`.

### 2026-09-03 (rivers are lines, and a line cannot be contained)

- Decided: add rivers to the map in three slices - draw them, colour them by
  live USGS flow, then make them tappable. The design is in
  `~/.claude/plans/sorted-conjuring-hollerith.md`.
- The structural reason this is not a small change: every fishable thing in the
  app is a *point* inside a *polygon*, and `MarineArea.contains(_:)` is how a
  point earns its colour. A river is a line that crosses counties and holds
  different fish at the mouth than at the headwaters, so no containment test can
  answer what it is worth today.
- Colour comes from live USGS flow, not curated guidance. Rivers close by river,
  by reach, by run, sometimes mid-week by emergency rule, so an editorial rating
  on a river is a far stronger claim than the same rating on a marine area.
  Flow is a fact that holds whether or not the river is open, which is the same
  standing tides and NDBC wave height already have.
- Flow reuses the existing blue-amber-orange-red ramp rather than minting a
  fourth colour vocabulary. The mapping is deliberately non-monotonic: blown out
  and bone dry both read Slow, the fishable window reads Prime.
- Ungauged named rivers draw neutral gray, the colour that already means "no
  rating available" on inland launches. Borrowing the nearest basin gauge was
  rejected - a tributary can fish well on a day its mainstem is unfishable, and
  that is exactly the case where a manufactured reading does harm.
- Geometry is bundled, not fetched. WDFW's `MajorFishingArea` MapServer has no
  hydrography layer, so this is a new source either way; bundling sidesteps the
  `exceededTransferLimit` guard and draws with no network.
- The four default-covered counties (Pierce, Mason, Kitsap, Thurston) moved out
  of Next Up prose and into `TASKS.md` as a tracked item, so "if desired" stops
  being a reason it never gets looked at.

### 2026-09-02 (an invitation is only as good as the inbox it lands in)

- Pauline cannot activate her App Store Connect invitation: it was sent to
  `romulopauline@yahoo.com`, an address she no longer has access to. Nothing in
  App Store Connect reports this. Her row simply stays grey and pending, and
  the Add Testers dialog keeps offering one name, which reads like a bug in the
  group rather than a dead mailbox.
- The generalisable part: the internal route's cost is not the invitation, it
  is that the invitation must reach an inbox the person still reads *and* be
  the Apple Account their iPhone signs in with. Two conditions, neither
  visible from the console, both silent when unmet.
- Also ruled out tonight, so they are not re-explored: Sandbox test accounts
  (in-app purchases only), Sandbox Family Sharing (same), the Safari Web
  Extension packager (wrong software kind), adding testers directly to a build
  (still external, still needs review), and the Business tax/bank forms (they
  enable payment, they do not create a legal entity, and the Free Apps
  Agreement is already Active). None of these distribute an app.
- `/Applications/Xcode.app` is Xcode 26.6 and cannot run on this macOS 27.0
  beta; `Xcode-beta.app` (27.0) is what `xcode-select` points at and what every
  build used. Re-downloading from the App Store cannot help, since the store
  only ships the stable build. Left for the user to delete by hand (root-owned).
- Xcode Cloud declined for now: it removes a constraint (one shared Mac) that a
  single developer does not have, and it is metered past 25 compute hours.
  Revisit when 90-day TestFlight expiry starts costing a manual rebuild.

### 2026-09-02 (TestFlight: both routes, because external made them wait)

- Decided: run internal testing *as well as* external. External was chosen
  first and is still in flight, but App Store Connect will not let anyone join
  a public link until Beta App Review approves the build, and the wait was the
  thing being optimised against. Internal has no review at all.
- Invited Joseph Decena and Pauline Romulo as App Store Connect users with the
  `Developer` role. Both landed on `All Apps` access rather than WA Fish Map
  only; accepted knowingly, since it is the account's only app. Revisit if a
  second app ever ships.
- Cost of this route, recorded so it is not rediscovered: each person needs an
  Apple Account on the team and has to activate an emailed invitation, which
  expires in about 7 days. That is exactly what the external route avoided.

### 2026-08-31 (species-first)
- Decided: recolor, do not hide. Exact name match. Reuse the date picker.

### 2026-08-31 (marker clustering)
- Decided: keep the heat toggle. Clusters replace overlapping pins, not the wash.
- Decided: same lon/lat grid as heat, tap zooms into the cell, color is the
  best rating in the cell. No MKMapView rewrite.

### 2026-08-31 (tide predictions)
- Decided: day's high/low table, not live stage. The map already has a plan date;
  live height fights a future Saturday.
- Decided: nearest bundled NOAA station (170 WA + Columbia-mouth), not a runtime
  catalog (`state=WA` is ignored and returns 3,500 US stations) and not one
  station per marine area (wrong at the edges).
- Decided: marine only, fail open, same "not a tide book" posture as WDFW.

### 2026-08-31 (season/closure + map design)
- Decided: cap, do not hide. A closure-prone species keeps its card and its
  place in "Biting now" but cannot reach Prime. Hiding it would cost the user
  the information that sends them to WDFW.
- Decided: cap only in flagged months, not blanket per species, so a fishery
  reliably open at its peak still reaches Prime.
- Decided: curate centrally by species name, not `verifyMonths` on all 134 rows.
  Substring matching knowingly over-flags (Lingcod, Crab, Coho, Sockeye,
  Chinook); over-flagging is the safe direction for a "verify" signal, and
  `"seasonRisk": "none"` is the per-row escape hatch.
- Decided: the rating ramp is thermal (blue → amber → orange → red) as four
  explicit stops. Sampling a blue-to-red line ran the midtones through magenta,
  which reads as a different scale and put Good and Prime adjacent in the
  reddest stretch.
- Decided: the heat overlay draws real grid cells, not circles. Circles 10-28km
  across in an 11.3km cell had to overlap, and translucent overlap composites
  rather than maxes, so two mediocre neighbours out-darkened one hot cell — the
  layer encoded how many cells held data. Diagnosis came from a peer session and
  its arithmetic was verified against the source here.
- Decided: rank each cell against the others instead of normalising to the
  densest. One outlier crushed every ordinary cell to the floor.
- Decided: mute the basemap while heat is on. A translucent fill takes its
  colour from what is under it, so one band read pink over city, brown over
  forest, violet over water. Hue-shifting the bands compensated and looked
  garish; draining the ground fixed the cause.
- Decided: the Stop-hook auto-commit is off. It swept unreviewed work into
  commits and pushed them three times in one session, each under a generic
  fallback message. `~/bin/auto-commit.sh` stays on disk; `auto-push.sh` still
  runs.

Older entries: [STATUS-ARCHIVE.md](STATUS-ARCHIVE.md).

### 2026-08-30 (data-update review)
- Reviewed how data updates: geo layers self-update per launch (live fetch,
  bundle fallback); fisheries.json is release-only by design. Fixed the gaps:
  - Rewrote scripts/verify_wdfw_live.py for the statewide contract (17 live
    AreaNames, fisheries.json schema/months/areaName membership, layer counts
    vs maxRecordCount, fixture anchors). Verified both ways: passes on real
    data, fires on a mutated copy (bogus area + month 13), mutation asserted.
  - Added .github/workflows/ci.yml: ubuntu contract job (push/PR + weekly cron
    for WDFW drift) + macOS xcodebuild test job.
  - App now rejects truncated ArcGIS responses (exceededTransferLimit at either
    level -> WDFWLayerError.truncatedResponse) instead of rendering a partial
    layer as complete; layer 0 is 477/2000 today so headroom is large.
  - load() no longer strands "Loading…" when live fetch and bundle both fail;
    restores the intent of old-main b5a15bc whose content was dropped in the
    history unification. Both behaviors unit-tested (19/19 green).
- Left unpaginated fetch as-is: verifier warns at 80% of maxRecordCount, which
  is the cheap early signal; pagination only if that ever fires.

### 2026-08-30
- Verified `fisheries.json` seasonal facts against WDFW via parallel research.
  Material corrections applied:
  - Blackmouth (resident Chinook): MA 10/11 were "best Nov-Feb" but those areas
    are generally closed then; real fishery is a spring (Mar-Apr) selective
    opener. MA 13 shifted to spring-leaning (best Jan-Apr, good Nov-Dec).
  - Lingcod: inner Puget Sound (MA 5-11) closes ~Jun 15, so July is closed —
    dropped month 7 from goodMonths on all marine lingcod entries.
  - MA 9 summer Chinook: June typically closed — dropped from goodMonths.
  - Grant Co walleye (Potholes): fishes best post-spawn (Jun-Aug), not May-Jun.
- Deferred minors (squid Oct, MA 13 cutthroat Dec) were already present in the
  data — no change needed.

### 2026-08-30 (statewide seed)
- Extended `fisheries.json` statewide: added marine areas 1, 2, 2-1, 2-2, 3, 4,
  5, 6, 7, 8-1, 8-2 (11 new) and freshwater counties King, Snohomish, Spokane,
  Stevens, Ferry, Douglas, Yakima, Kittitas, Whatcom (9 new). Data WDFW-checked
  via direct web research (subagents hit the account session limit, so research
  ran in the main loop).
- Signature fisheries per region: coastal ocean salmon (Jun-Sep) + Mar-Oct
  bottomfish + albacore + razor clams; strait summer Chinook/coho + halibut +
  spring blackmouth; north Sound coho/pinks/blackmouth; Lake Roosevelt
  kokanee/walleye, Rufus Woods triploids, Baker sockeye, Yakima smallmouth, etc.
- Left Pierce/Mason/Kitsap/Thurston on the statewide default (not distinct
  enough to seed). Only the "Oregon" area polygon stays unseeded.
- Verified all 16 areaName values match the live WDFW layer-6 set; JSON valid;
  all months 1-12; tests green.

### 2026-09-01 (UI test target, zoom clamp, piers, waterbody tier)

- The verify badge is now **observed**, not inferred. `WAFishMapUITests` launches
  the app with `-uiTesting -planMonth 7`, which loads the bundled fixture and
  preselects Boston Harbor, and asserts the badge is on screen. That retires the
  Known-broken entry it had carried since it shipped. Injected taps are not
  involved: the seam preselects the site, which is why this finally worked after
  a session of unreliable tap injection.
- The UI assertions do not hardcode how many species a month flags. The first
  draft did, reimplementing `inSeason(month:)` in the test, and was wrong in both
  directions — 3 badges where it expected 2, 2 where it expected 1. A test that
  restates the rule it checks cannot catch that rule being wrong. It now asserts
  the badge is present and that badges are fewer than species listed: selective,
  not unconditional.
- `.accessibilityIdentifier` on a card *container* collapses it into one
  accessibility element and hides the badge inside. Marking the species name
  instead keeps both queryable. Cost one red run to find.
- Decided: pins stop being drawn past 400km (`MapDetailLevel`) and the density
  overlay is forced on there, because MapKit's clustering declutters collisions
  but has no notion of a badge being unreadable. The legend follows what is
  drawn, not the toggle — a rating legend over a heat map lies.
- Piers are indexed against MPAs where piers load, not in the MPA block: piers
  arrive after that layer, so an index built there would run against an empty
  list and every assertion would pass for the wrong reason.
- NDBC readings are per-field, not per-observation: station 46088's newest row
  carries a wave height and `MM` for water temperature, with the real
  temperature one row older. Each reading keeps its own timestamp. `MM` is
  absence — read as zero it would report flat calm water at freezing.
- Corrected twice on WeatherKit, both times by checking instead of reasoning.
  "Blocked on a paid account" was wrong (the membership is paid); "the
  capability must be enabled by hand in the portal" was also wrong
  (`-allowProvisioningUpdates` enabled it and minted the profile). The live
  fetch still fails on the simulator for an unrelated reason — ad-hoc signing,
  no profile, no JWT — so the feature ships verified at build and unverified at
  runtime, and says so.
- The graphify post-commit hook is installed in all 11 repos that have a graph,
  and new repos get a guarded template hook via `init.templateDir`. Deliberately
  not a global `core.hooksPath`: that overrides every repo's own `.git/hooks`
  and would silently disable the gitleaks and claude-dir-guard hooks in `~/`.
- The freshwater tier gained `byWaterbody` keyed by a curated facility list.
  Substring-matching facility names against waterbody names was rejected — it is
  the same prose-matching guess `NoteScopeTests` exists to prevent.

### 2026-09-01 (camera gestures, protected-area default)

- Decided: `SiteDetailSheet.protectedAreaCheck` defaults to `.unavailable`, not
  `.clear`. `.clear` renders "not in a protected area" for a check that never
  ran, which is a safety claim asserted from the absence of a result. An
  unavailable check must read as unknown.
- `userGesture` guarded on `.began`/`.changed`, states a discrete recognizer
  never enters, so the double-tap and two-finger-tap recognizers were attached
  but could not fire and tap zooms did not count as a user camera move. The
  guard is now `Coordinator.isCameraMove(_:)`, covered by
  `WAFishMapTests/CameraGestureTests.swift`.
- Corrected: that commit extracted the guard and wrote the test but never
  changed the predicate, which still accepted only `.began`/`.changed`. The
  refactor shipped and the fix did not, so tap zooms still went uncounted. The
  commit said in its own message that the suite was unfinished when it landed;
  the run that followed failed on `discreteTapStatesCountAsACameraMove()` and
  the failure sat unread until a stale background task reported it. `.ended` is
  now accepted (`.recognized` is `.ended`), 108 tests in 18 suites pass. A test
  written alongside a fix does not prove the fix is in the commit.
- `appliedSelectionID = nil` moved above the visibility guard in the deselect
  handler. MapKit drops the selection whether or not the pin is on screen, so
  leaving the applied id set meant `syncSelection`'s guard held forever and a
  pin panned back into view never re-highlighted.

### 2026-09-01 (MKMapView migration)

- Decided: migrate the SwiftUI `Map` to a `UIViewRepresentable`-hosted
  `MKMapView`. SwiftUI's Map exposes neither annotation clustering nor tile
  overlays; the hand-rolled grid clustering produced an unreadable badge
  pile-up statewide. Native `clusteringIdentifier` replaced it and the
  scaffolding was deleted (202 lines).
- Decided: no third-party basemap or chart tiles. Esri's ocean basemap is a
  full basemap, not an overlay, so drawing it means hiding Apple's and losing
  the road and ramp labels that get a user to the water. OpenSeaMap composites
  but adds little. Sticking with Apple; depth remains Navionics' job per the
  WA fishing split already in CLAUDE.md. The tile-overlay half of the
  migration's rationale is retired; clustering was the real motivation.
- Found: `anchor.fill` is not an SF Symbol, so every boat-launch pin has drawn
  as a default marker since the first commit (537a292) on both the SwiftUI and
  MapKit paths. Observed by calling `UIImage(systemName:)` on the simulator,
  not by reading docs. `SiteMarkerGlyphTests` now resolves every `Kind` case
  against the real symbol table.
- Found: WDFW layer 4 carries six `TypeOfMPA` values, not the three the plan
  sampled. "Fishing may be prohibited or limited here" is false for
  `Voluntary` (WDFW asks, prohibits nothing) and `Health Closure` (biotoxin,
  different authority), affecting 4 of 44 areas. Wording is now type-dependent
  with a neutral fallback that asserts no rule.


### 2026-09-01 (layered icon, hand-authored)
- The `.icon` bundle is generated by `scripts/make_icon.swift`, not by Icon
  Composer's GUI. Two things I reported earlier were wrong and are corrected
  here: Xcode *does* ship an `icon.json` template (per platform, e.g.
  `iPhoneOS.platform/.../Icon Composer Icon.xctemplate/`) - I had only searched
  inside Icon Composer.app - and there *is* a CLI. Neither the GUI handoff nor
  the schema guesswork was necessary.
- `ictool` renders a bundle to PNG in any appearance and is how to check one
  without a device. It is NOT the same-named shim in `Developer/usr/bin`, which
  rejects the arguments:
  `"/Applications/Xcode-beta.app/Contents/Applications/Icon Composer.app/Contents/Executables/ictool" WAFishMap/WAFishMap.icon --export-image --output-file /tmp/i.png --platform iOS --rendition Default --width 1024 --height 1024 --scale 1`
  Renditions: Default, Dark, TintedLight, TintedDark, ClearLight, ClearDark.
- It landed as **two** vector layers (tail, body) plus a document gradient
  `fill`, not the three SVG layers the task title assumed. The background has to
  be the document fill because only a document fill is substituted for the Dark,
  Tinted and Clear appearances; drawn as a foreground group it rendered the mark
  nearly invisible, which the first ictool render showed outright.
- The eye is a punch-out in `body.svg` (even-odd, eye as a subpath hole) rather
  than a dark layer, so it survives the recoloured appearances. Confirmed on all
  six renditions.
- `AppIcon.appiconset` retired: the `.icon` emits the legacy sizes too
  (`WAFishMap60x60@2x.png` etc.), and Info.plist now carries
  `CFBundleIconName = WAFishMap`. The flat raster moved to `icon/icon_1024.png`,
  outside the app target. `.ios-build/` added to `.gitignore` (2,419 untracked
  files that were never ignored).
- Observed: `Assets.car` in the device build carries the `IconImageStack`,
  both `IconGroup` rows and the Any/Dark/Tintable renditions; the app is
  installed on Daniel's iPhone (iOS 27.0), confirmed by
  `devicectl device info apps`, not by the install log. Still NOT observed: the
  icon on a home screen. Simulator springboard navigation needs injected
  gestures, which remain unreliable here, and DeviceHub exposes no accessibility
  window to drive "View Screen" from a script.

### 2026-09-01 (layered icon layers)
- `scripts/make_icon.swift` now also emits `icon/background.svg`,
  `icon/tail.svg` and `icon/body.svg` from the same constants and the same
  CGPaths as the flat PNG, so the layered icon and `icon_1024.png` cannot
  describe different shapes. The PNG is byte-identical across the change.
- The eye is a punch-out in `body.svg` (even-odd, eye as a subpath hole), not
  its own dark layer: the system recolours foreground layers for the tinted and
  clear appearances, where a dark dot would vanish but a hole still reads.
  Layers are background / tail / body so the system gives the tail its own
  depth instead of the flat icon faking it.
- The script reads the SVGs back, rasterises them through NSImage and asserts
  against the bitmap. First attempt was a check that could not fail: it sampled
  through `svgPlace`, the same transform that drew the file, so removing the
  y-flip moved drawing and sample together and passed. Rewritten to measure the
  drawn bboxes and the *enclosed* transparency, compared against `expectedX`/
  `expectedY` derived from `markBounds`/`scale` rather than the transform.
  Known-bad runs now fail as they should: no flip (eye centre y 520 vs 504),
  no eye subpath ("the eye is filled, not punched through"), swapped gradient
  stops.
- `icon.json` is NOT hand-authored. Its schema is Apple's, undocumented, absent
  from disk, and `icrtool` has no CLI; a guessed document can compile and still
  render wrong. The `.icon` bundle comes from Icon Composer.
- Open: `WAFishMap.icon` not yet assembled, so nothing is wired into the build
  and the app still ships the flat icon.

### 2026-09-01 (app icon)
- The icon had no vector source - only a hand-made PNG from 4edb1e1 - so the
  three known defects (tail meeting the body at a point, mark off-centre, eye
  half outside the head) were unfixable without redrawing it. Added
  `scripts/make_icon.swift`, which draws the mark with CoreGraphics and
  regenerates icon_1024.png. Swift over an SVG pipeline because this Mac has no
  rasterizer (rsvg/inkscape/magick/cairosvg all absent) while the Xcode
  toolchain is already required.
- Composition is derived, not nudged: one transform centres the union bbox of
  body+tail on the canvas at 62% width. The tail's apex sits 145pt *inside* the
  body, so the two white fills merge instead of touching.
- The script checks its own bitmap before writing and exits non-zero on
  failure: a ring outside the eye must be all body, a flood fill from the tail
  must reach the nose, and the mark's bbox must be centred at the intended
  width. Each check was exercised against a known-bad input (eye pushed out,
  overlap negative, transform offset, width 80%) and observed to fail, and
  against the good geometry and observed to pass.
- Still open: the layered OS27 icon (3 SVG layers, Icon Composer) is a separate
  item and needs vector layers this script does not emit.

### 2026-09-01 (waterbody-scoped notes)
- Executed the waterbody-scoped-notes plan: NoteScopeTests gate committed
  failing (b630fa7), data fixed (d26c4ca), rule recorded in CLAUDE.md
  (82ac5e7). The gate caught 16 offenders, not the 2 the plan expected - the
  whole 2026-08-30 county seed named its waterbodies.
- Reworded 14 county notes to county-true prose; removed 4 entries instead:
  Chelan/Snohomish/Whatcom Kokanee (duplicated the statewide default once the
  lake name was gone; the county merge inherits it) and Whatcom Sockeye (only
  true of Baker Lake - out of the file until a waterbody tier exists; the
  seasonRisk "Sockeye" row stays for its return).
- Widened the gate regex with "Woods" (Rufus Woods slipped it); "Potholes"
  cannot be prose-matched, fixed as data, noted in CLAUDE.md.
- Grant walleye rewording tripped the date-guard by reintroducing
  "(spawn is Apr-May)" from an older text - the guard works; date dropped.

### 2026-09-02 (TestFlight: external chosen first)

- Decided: put the brother in the `insideout` **external** group rather than
  invite him as an App Store Connect user with a `DEVELOPER` role. External
  costs a one-time Beta App Review; internal would have cost him an account
  seat, given him visibility into the account, and required him to accept a
  user invitation. Every later build now reaches him without another review.
- Test Information: `Sign-in required` left **unchecked**. The app has no
  accounts, so there are no reviewer credentials to supply; leaving it checked
  blocks the form and invites a rejection for credentials that do not work.
- Recorded because it retires the old Next Up item, which described the
  internal route and the `POST /v1/userInvitations` call that was never made.
- Open question deliberately not answered: TestFlight builds expire at 90 days,
  so keeping the app on his phone means re-uploading before each expiry. The
  App Store alternative stays gated on verifying `fisheries.json` against WDFW.

### 2026-09-02 (TestFlight: nobody was a tester)

- "I don't see it in the TestFlight app" was not a build problem. Build 1 was
  `VALID`, `READY_FOR_BETA_TESTING`, export compliance already answered. The app
  had zero beta groups, the account had zero beta testers, and the build was
  attached to nothing. Nothing was wrong; nothing had been asked for.
- **Being the Account Holder does not make you a TestFlight tester.** An internal
  tester is a `betaTester` record whose email matches an App Store Connect user,
  in an internal `betaGroup` the build is attached to. Creating that chain is
  three POSTs, so the previous entry's "the rest is browser-only" was wrong.
- The tester email is the Apple Account on the developer account,
  `danieldecena@icloud.com`, not the address used elsewhere for this work. A
  TestFlight signed in to the other account would show nothing however correct
  the server state is.
- `isInternalGroup` is settable on `POST /v1/betaGroups`, confirmed against the
  schema Apple publishes for `BetaGroupCreateRequest.Data.Attributes` before the
  write, not after. The script still deletes the group if Apple hands back an
  external one, because an external group routes the build to App Review.
- **A swallowed 403 reads exactly like an empty relationship.** The first pass
  asked `GET /v1/builds/{id}/betaGroups`, defaulted the error body to `[]`, and
  reported "attached to no groups" — the right conclusion by luck. Apple refuses
  that direction outright (`the relationship 'betaGroups' does not allow
  'GET_RELATED'`); the edge is only readable as `GET /v1/betaGroups/{id}/builds`.
- The confirmation is Apple's own state change, not the absence of an error:
  `internalBuildState` moved `READY_FOR_BETA_TESTING` -> `IN_BETA_TESTING` across
  the writes.
- A tester at state `INVITED` is invited, not testing. TestFlight lists nothing
  for them until the emailed invitation is accepted, so a fully correct server
  state — internal group, tester, build attached, `IN_BETA_TESTING` — still
  shows an empty TestFlight. `POST /v1/betaTesterInvitations` re-sends it, and
  the state went `INVITED` -> `INSTALLED` once it was accepted. **The tester
  state is the only field that answers "can they run it".**
- The App Store Connect key is a **team** key: its JWT carries `iss`. Signed as
  an individual key (`sub: "user"`, no `iss`) it returns a bare 401 identical to
  a revoked key, which cost a detour re-deriving credentials that were fine.

### 2026-09-02 (TestFlight: build 1 uploaded)

- Archive and upload must use the **release** Xcode. App Store Connect rejects a
  beta toolchain with `90534: Unsupported SDK or Xcode version`. Set
  `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` for those commands
  only — switching `xcode-select` globally would drag the device script with it,
  and that one wants the beta.
- Xcode 26.6 shipped with no iOS platform; `xcodebuild -downloadPlatform iOS`
  fetched 8.5GB before it could build for iOS at all.
- `altool` reported failure while the shell pipeline reported success, because
  `tail` was the last command. The only thing that caught it was
  `GET /v1/apps/{id}/builds` returning zero. An upload receipt is not evidence a
  build arrived; the build list is. Confirmed `version=1 state=VALID` two minutes
  after the successful upload.

### 2026-09-02 (root cause: two WeatherKit capability type strings)

- **Fixed.** The App ID carried a legacy `WEATHERKIT` capability record. The
  portal minted profiles from it, so `codesign -d --entitlements` showed the
  entitlement present on the installed binary and every check we ran looked
  green, but `weatherkit.apple.com/v3/token` would not honour it. Re-registering
  the capability produced a second record, `WEATHER_KIT`, and the token issued on
  the first attempt. The device test went from failing in 68-79s to passing in
  7.7s.
- Corroboration, found only because the write failed: the App Store Connect API
  will *read* `WEATHERKIT` back but rejects it on `POST`, and its accepted enum
  does not contain it at all. That is a legacy value which can still exist on an
  identifier and can no longer be issued.
- Why this took four sessions: every individual check was green. Entitlement in
  the profile, capability visible in the portal, licence accepted, quota active,
  service reachable. The failure lived in the *disagreement* between two
  representations of the same capability, which no single check could see. What
  finally localised it was the REST control — same service, different credential
  path, returning 200 with real data while the device got 401 — which proved the
  fault was neither the app nor the service but the binding between them.
- Mistake worth keeping: the re-registration was run as DELETE-then-POST without
  first verifying the POST would be accepted. The DELETE succeeded, the POST was
  refused, and the capability sat removed until it was restored by hand in the
  portal. Read enum and write enum were not the same set. Verify the reverse
  operation before running the irreversible half.

### 2026-09-02 (the REST control: WeatherKit works, the device path does not)

- Finding: WeatherKit serves team 877MLS29T9. `GET /api/v1/availability` returned
  200 with `forecastHourly` among the datasets, and the weather endpoint returned
  25 real hours for Boston Harbor — 7 mph at 194 degrees, which is the `SSW 7 mph`
  the app's wind row would have drawn. The device path returned a bare 401 for the
  same coordinate minutes earlier.
- Decided: the control had to sit on the surface that failed. MapKit JS was
  considered and rejected — its auth is unrelated, so a green MapKit would have
  said nothing about WeatherKit. The REST API is the same host and the same
  service, differing only in credential path, which is what makes the contrast
  mean something.
- Refused to guess the Service ID. A token whose `sub` is not a registered
  Services ID is rejected with the same bare 401 as the bug, so trying candidates
  would have manufactured exactly the false confirmation the control exists to
  prevent. Same reason the pre-existing `AuthKey_5Z2966W5U2.p8` was not used: a
  `.p8` carries no record of which service it belongs to, and every Apple key is
  P-256, so the file cannot answer it.
- The signer was proved before it was aimed at Apple: signed with a throwaway
  P-256 key and the output decoded to check the documented header
  (`alg`/`kid`/`id`), the four claims, and a 64-byte raw r||s signature. A
  malformed token would also have produced a 401.

### 2026-09-02 (WeatherKit fault localised to token issuance)

- Tried and failed: the device-side entitlement cache reset. Rebooted the phone,
  deleted the app (absence confirmed via `devicectl device info apps`, not
  assumed), rebuilt and re-ran 2026-09-02. Identical result: the sheet renders
  "Wind and rain unavailable right now." and all three assertions fire. The
  documented remedy for a correct server side does not apply here.
- Noted: the run immediately after the delete proved nothing and was discarded.
  Its label dump held only map chrome — no sheet, no `Wind & rain` — because a
  fresh install re-prompts for location, so `PlanWeatherView` never rendered and
  no fetch was attempted. A failure count alone would have read as confirmation;
  the dump is what showed it was a different failure entirely.
- Finding: every layer below token issuance is green;
  `https://weatherkit.apple.com/v3/token` still returns a bare 401 for
  `com.danieldecena.WAFishMap`.

  **The capability is already enabled — do not re-do it, and do not wait on
  propagation.** The signed profile Apple issued and embedded in the device build
  carries the entitlement:

      $ security cms -D -i ~/Library/Developer/Xcode/DerivedData/WAFishMap-*/ \
          Build/Products/Debug-iphoneos/WAFishMap.app/embedded.mobileprovision \
        | plutil -extract Entitlements xml1 -o - -
      <key>com.apple.developer.weatherkit</key><true/>

  The portal cannot emit a profile containing that entitlement unless WeatherKit
  is enabled on the identifier, so that step is verified complete by artifact.
  The ~30-minute propagation window has therefore also already elapsed.

  **The licence agreement is not it either.** Checked in the portal 2026-09-02:
  Apple Developer Program License Agreement issued 2026-08-18, **accepted
  2026-09-01**. No banner, nothing pending. The Paid Apps Agreement does read
  "Pending User Info", but that gates *payouts* — it wants a bank account and a
  W-9 — and the Free Apps Agreement is Active. Do not submit banking details to
  test this; it does not gate service entitlements.

  **Every layer visible from a browser is green.** Certificates, Identifiers &
  Profiles → Services → WeatherKit shows an active plan: 500,000 calls/month,
  **0 used, 0 calls in the last 30 days**, "You don't have any calls within this
  period." A team without WeatherKit provisioned has no plan page at all. So the
  service is provisioned, the quota is untouched, the entitlement is in the
  signed profile, and the agreement is accepted.

  That localises the fault precisely: **the failure is at token issuance**, not at
  capability, quota, or agreement. Nothing has ever authenticated, which is why
  usage is zero — a 401 dies before it reaches the quota.

  Remaining hypothesis is propagation, and the dates support it: the membership
  renewed 2026-09-01 (renewal date 2027-09-01), the PLA was accepted 2026-09-01,
  and the failing device run was 2026-09-02. The account's current agreement is
  one day older than the bug. Forum thread 807586 describes this exact shape —
  entitlement present in the profile, key created, still 401s, survives clean
  builds and reinstalls.

  Next, in order:

  1. Device-side cache reset — reboot the iPhone, delete WAFishMap, rebuild to
     device, re-run `./scripts/verify_weatherkit_device.sh`. Entitlement data
     caches on the phone, and this is the documented fix when the server side is
     already correct. Five minutes.
  2. If it still returns a bare 401, this is Apple's to fix. File code-level
     support (included with the membership) with: Team ID `877MLS29T9`, bundle
     `com.danieldecena.WAFishMap`, entitlement present in the embedded profile,
     PLA accepted 2026-09-01, WeatherKit plan active with 0 calls, bare 401 from
     `https://weatherkit.apple.com/v3/token` on a signed device build. That is
     not a "did you enable it" ticket.

  Do not re-check the capability or the agreement. Both are verified, by artifact
  and by portal respectively, and re-checking them has already cost two rounds.
  A pass is also the first known-GOOD input this test has ever had.

Everything else open lives in `TASKS.md`.

### 2026-09-02 (WeatherKit narrowed to token issuance; two hypotheses killed)

- Corrected: "Authorise the App ID for WeatherKit" had sat in Next Up as work to
  do. It was already done, and a local artifact proved it — Apple's portal cannot
  emit a provisioning profile carrying `com.apple.developer.weatherkit` unless the
  capability is enabled, and that profile was already embedded in the device build
  on disk. One `security cms -D -i ... | plutil -extract Entitlements` closed the
  item and skipped a documented ~30-minute propagation wait. Rule added to
  CLAUDE.md: check what local artifact would already be different before filing an
  action item that lives in someone's browser.
- Killed: the licence-agreement hypothesis, which this file had named as the live
  branch. The Program License Agreement was accepted 2026-09-01. The Paid Apps
  Agreement reads "Pending User Info", but that gates payouts, not services, and
  chasing it would have meant submitting bank and tax details to test a guess.
- Narrowed: the WeatherKit service page shows an active 500,000-call plan with
  0 calls in 30 days. Service provisioned, quota untouched, entitlement in the
  signed profile, agreement accepted — so the fault is specifically at token
  issuance. Nothing has ever authenticated.
- Live hypothesis is now propagation since the 2026-09-01 renewal, the failing run
  being one day later. Next step is a device-side entitlement cache reset; after
  that it is a code-level support ticket, not local debugging.
- Method note: three rounds of this were spent re-checking things that were
  already verifiable. The evidence was on disk and in the portal the whole time.

### 2026-09-02 (WeatherKit answered: Apple returns 401)

- Finding: WeatherKit fails on hardware for the same reason it fails on the
  simulator, and neither reason is the one assumed. The simulator's ad-hoc
  signing was a real obstacle, but removing it changed nothing: the token
  endpoint returns 401 with an empty body on a correctly-entitled, correctly-
  signed device build. The question "does the live path work on a phone" is now
  answered — no — and the remaining work is an account-level authorisation, not
  code. Nine sessions of this being filed as "needs a device" ended in one run.
- Decided: keep the swallowed-error Logger permanently. It is what turned a mute
  "unavailable" into a 401 with a URL in under a minute, on a device where no
  debugger was attached. Reading the daemon's own subsystem out of the same
  archive gave the status code the app never sees.
- Corrected: the 2026-09-02 simulator control run proved less than first claimed.
  Two of its three assertions used `staticTexts.containing(predicate)`, which
  filters by *descendant*; a StaticText is a leaf, so those two could never have
  matched anything and would have "failed correctly" against any input at all.
  Sourced from the SDK, not from memory — `XCUIAutomation.framework/Headers/
  XCUIElementQuery.h`: `containingPredicate:` is "elements that contain a
  descendant matching the specification", `matchingPredicate:` "applies the
  specified attributes or predicate to the receiver".
  Only the third, an identifier lookup, was sound. Fixed to `matching(...)`, and
  the failure message now dumps every label on screen — which is the only reason
  the device run could be diagnosed from its output. The valid known-bad
  observation is now the device run itself, where all three fired and the dump
  showed "Wind and rain unavailable right now.".
- Noted: a device run that failed at 67s showed two failures and one at 79s
  showed three, because at 67s the section was still spinning. A fixed timeout
  around a live fetch makes the failure count itself unstable; the label dump,
  not the count, is what identifies the state.

### 2026-09-02 (device signing, WeatherKit diagnosability)

- Decided: scope `CODE_SIGN_ENTITLEMENTS` to the app target instead of the
  project. It sat on the two PBXProject-level configs, so all three targets
  inherited it and both test bundles claimed `com.apple.developer.weatherkit`
  under bundle ids whose App IDs have no such capability. Ad-hoc simulator
  signing hides this completely, which is why it survived every green run to
  date. `xcodebuild build-for-testing -destination 'generic/platform=iOS'`
  reproduces it with no hardware attached and was the whole diagnosis:
  `error: Entitlement com.apple.developer.weatherkit not found and could not be
  included in profile ... (in target 'WAFishMapUITests')`. A device
  `xcodebuild test` had therefore never been possible — the verification had no
  route that did not end in reading a screenshot.
- Decided: the success sentinel for the weather section is the "not an
  observation" footer, not the `planWeatherSection` identifier. That identifier
  is on the header `Text`, so it renders in every state including the spinner and
  the failure string; asserting on it would have passed while nothing had loaded.
  The footer renders only when a `PlanWeather` exists.
- Decided: log the error `PlanWeatherView.load()` was discarding. The `catch`
  bound `error` and threw it away, and the app had no logging at all, so a JWT
  refusal and a dropped network rendered the same single string and were
  indistinguishable afterwards. One `Logger` line now attributes the failure from
  the app's own subsystem rather than from WeatherDaemon's.
- Decided: `verify_weatherkit_device.sh` refuses ambiguity rather than picking a
  device. It filters `devicectl` to physical devices and exits if there are zero
  or more than one, then checks pairing and Developer Mode before building. The
  2026-09-01 attempt was lost precisely to an iPad silently standing in for the
  iPhone and then dropping out mid-build.
- Noted: `xcodebuild ... | tail -60` reports the exit status of `tail`, so the
  first device-signing run looked like a success (exit 0) while the log said
  `TEST BUILD FAILED`. Only the text was the observation. Later runs use
  `set -o pipefail`.


### 2026-09-16 (lake facts on the launch sheet)

- Decided: lake facts from WDFW's 2014 lakes points, matched by acreage reach + name check; distance alone matched Lyle Lake to Herman Lake.

### 2026-09-16 (camera, clusters, creeks, failed reads)

- Decided: the camera is bounded to Washington (cameraBoundary plus a 3,200 km
  zoom-out cap; 1,600 km cut off the coast). Clusters draw a fixed 1.2x, chosen
  over main's count-based scaling. #17, 9b3a4fb.
- Decided: creeks ship split into connected runs with unique ids (same-name
  creeks are separate features) and never resolve a waterbody. Stream order is
  judged per run, not per segment, which had silently dropped Clover and
  Issaquah creeks. 1,025 creeks. Unrated water drew at 45% gray / 0.6 pt and was
  invisible, which read as missing data; now 75% / 1.2 pt floor. #17.
- Decided: an empty WDFW layer, MPA layer, pier fetch or USGS fetch is a failed
  read, never "0 sites", "clear" or "gauge not reporting". Mutation-checked. #18.
- Closed: "map never frames Washington without a fix" (#16, #17) and the
  `claude/goal-followups` branch (merged as #14).

### 2026-09-16 (shore snap, VoiceOver labels, cluster scale)

- Decided: marine area matching snaps to the nearest area within 150 m when a point
  is in no polygon. Live WDFW: 29 of 63 piers outside every area (28 within 1 m),
  saltwater launches 22-108 m out; nearest real lake launch 639 m. Dash Point now
  reads Marine water with tides. 7b904bd.
- Decided: pins, clusters, legends and badges carry VoiceOver text. Pin text is
  unit-tested; the legend label was seen in a UI run; pin labels on screen were not
  (XCUITest pinch rotates instead of zooming). a8d5464.
- Decided: clusters scale 1.1/1.2/1.3x by count, applied in prepareForDisplay
  because MapKit reset a transform set earlier. Seen larger on screen. 023680d.
- Observed: UI test runs reinstall the app and leave the shared simulator without
  location; restore with `simctl privacy grant` and `simctl location set`.

### 2026-09-16 (map legibility: outlines, breadth colour, closed piers, directions, fish size)

- Decided: "season may be closed" draws as an outlined marker (pale balloon,
  rating colour on the glyph), never gray. Gray already means no guidance, and
  the app holds no authoritative closure data. For All, outlined only when every
  top-rated species (or cluster member) is flagged. 3ba2b1e.
- Decided: the All-species colour is the rounded mean of the top three species,
  not the max. September painted every marine area Prime (each has 1-4 peak
  species) and every statewide-inland launch Prime via Cutthroat. Per-species
  ratings unchanged. Inland pins now read uniformly Good in September because
  the statewide freshwater list is the same everywhere; that is data, not code. 6fc64b8.
- Decided: WDFW flags closed piers only by "(CLOSED)" in the pier name (3 live:
  Anacortes Municipal, Harper, Luhr's Beach Dock). Those pins fade gray and carry
  no rating; the sheet shows a Closed badge. Launch "Closed to vehicles <dates>"
  text stays free text in the sheet, not parsed ("4th Friday in April"). d2ece00.
- Decided: directions use a maps.apple.com driving link, not MKMapItem, whose
  coordinate init is iOS 26 only (target is 18). Observed: Maps opened a driving
  route to Dockton Park Pier incl. the Tahlequah ferry. Return to the app is
  iOS's own top-left "< WAFishMap" breadcrumb; the sheet is still open on return.
- Decided: species rows show `fish.fill` sized log-scale by a hand-entered,
  unverified typical weight (SpeciesSize.swift); shellfish/squid get none. Not
  yet seen on screen: the shared simulator was being driven by another session. 721937e.
- Season open/close sources (research, not built): WDFW emergency-rule RSS feed
  and date-range rule search; the annual pamphlet (PDF, July 1-June 30); no
  season fields found in WDFW ArcGIS layers checked; Fish Washington app has no
  public API; reuse terms unconfirmed. Any use must stay "verify with WDFW".
- Water emphasis (answered, not built): the Rivers/Heat toggles already mute the
  basemap; rivers.json carries 287 named rivers only, so "full streams" needs a
  new hydrography source (USGS NHD / WA DNR), a data-size decision.
- Observed: the shared iPhone 17 Pro simulator is used by another session's test
  runs (crash reports from a HeatMapTests test that does not exist here), and
  MapCoordinatorTests' recentre test hung 10 minutes in a full run. Run targeted
  suites, or give each worktree its own simulator.
