# WAFishMap

Native MapKit app. Geography overlay + curated seasonal guidance.

## Scope

**Statewide, live.** `WAFishMap/Models/MapScope.swift` queries WDFW for *all* marine
areas (`where=1=1`, layer 6; the "Oregon" North of Falcon area is dropped in
`MapScope.filter` because Oregon regulates it, so the app is Washington only) and *all* launches (`where=1=1`, layer 0) — no
county/area filter. The camera opens auto-fit (`position = .automatic`), then eases once to a regional
span around the user's first location fix — but only if that fix is inside the
Washington bounding box and the user has not already moved the camera. A fix
elsewhere keeps the statewide framing, since the data is Washington-only.
`cameraCenter` is only a pre-load fallback. Do not paste `where=` strings into
the view.

Launches and piers carry no marine-area code, so each is matched to its area by
`MarineArea.matching(_:in:)`: point-in-polygon first, else the nearest area within
150 m (`shoreSnapMeters`). WDFW draws areas to the shoreline and records a pier or
ramp at its landward end, so containment alone read 29 of 63 piers as freshwater.
Indexed in `FishingMapModel.indexSitesToAreas`/`indexPiersToAreas`. Inland/lake
launches match no area → **neutral (gray) rating**, by design.

## Seasonal guidance

`WAFishMap/Resources/fisheries.json` holds hand-curated, per-area species and
their best/good months. It drives:

- the blue→amber→orange→red marker/rating (`FishingRating`, computed by month in
  `Fishery.swift` — pure and unit-tested; the *view* injects `Calendar` month, the
  logic never reads the clock)
- the tap-a-launch card (`Spotlight/SelectionCard.swift`): NOAA high/low tides
  for the nearest station, what's biting now, best months, and the protected-area
  notice.
- the card's "Lake facts (WDFW)" page, from bundled `lakes.json`
  (`scripts/build_lakes.py`), matched by `Lake.match`. It refuses ambiguous and
  name-contradicted matches, because showing the wrong lake breaks the scope
  promise below.

Editing rules:

- It is **guidance, not regulation.** Every screen that shows it carries the
  disclaimer and a WDFW deep link (`wdfwURL`). Keep both. On the card that is the
  shield button on every page and the Rules and sources page behind it.
- Bump `updated` when you change the data.
- Every area and county was checked against WDFW in the 2026-09-16 data pass
  (`docs/research/2026-09-16-datapass-*.md`). A new row needs the same: a WDFW
  source recorded in `docs/research/` (see the 2026-10-18 Skagit and Puyallup
  coho notes for the shape) before it lands.
- New fishing facts found in conversation go **into this file** in its existing
  format — never into a new, separate database.
- Changing `fisheries.json` also changes the web page's Typical season mode:
  rerun `scripts/build_typical_sites.py` and the Node tests (see "Web pages"
  below), or `test/typical.test.js` fails on the stale snapshot.

## Not this app

Fish Washington is still the rulebook; this app defers to it. No scrape, no
**live** bag limits, no season/closure dates presented as authoritative, no public
catch heatmap. The rating is editorial seasonal *timing*, not a claim that a
fishery is open — always route the user to WDFW to confirm.

## Notes are scoped, and the scope is a promise

`fisheries.json` carries notes at three tiers, and a note is shown at every
site in its tier:

- `areas[]` — one WDFW marine area. Naming a place here is correct; area 10's
  "Elliott Bay / Central Sound spring selective fishery" is true of area 10.
- `freshwater.byCounty` — a whole county. King County holds Lake Washington,
  Lake Sammamish, Lake Dolloff and the Green River, so a note naming one of
  them is wrong at the other three.
- `freshwater.species` — the entire state.
- `freshwater.byWaterbody` — one lake or river. Lakes resolve through the
  curated `waterbodySites` list; rivers resolve by name to any site within 150 m
  of the river line. A river is one feature end to end, so a river row must be
  true along the whole river — the Spokane River was refused on 2026-09-16
  because its rule changes reach by reach (see `STATUS-ARCHIVE.md`, 2026-09-16).

`WAFishMapTests/NoteScopeTests.swift` fails the build when a county or
statewide note names a waterbody. It shipped catching a real defect: Lake
Dolloff's Yellow Perch card read "Lake Washington; huge population" because
the note sat on the King County override. The regex is prose matching —
"Potholes"-style names without a Lake/River noun slip it, so the rule binds
the editor, not just the test.

A claim only true of one lake or river belongs in `freshwater.byWaterbody`,
keyed by an exact lake facility (via `waterbodySites`) or an exact river name
from `rivers.json` — never prose-matched. It must still be true everywhere that
key resolves: a whole lake, or a whole river end to end.

## Apple's docs are a tool call, not a memory

An `apple-docs` MCP server is registered globally (`~/.claude/mcp/apple-docs/`).
Check API facts against it rather than recalling them — signatures, deprecations
and availability move every release, and this project targets iOS 18.0, which is
newer than most training data.

- `get_apple_doc(page)` — full page with declaration and per-platform availability.
  Takes a bare symbol (`MKMapView`), a `Framework/Symbol` path, or a docs URL.
  Works for every framework, indexed or not.
- `search_apple_docs(query, framework?)` — when you don't know the symbol's name.
  Search covers Swift, SwiftUI, MapKit, Foundation, UIKit, XCTest, XCUIAutomation
  and CoreLocation; `index_apple_framework` adds others.

Two things that will otherwise cost a build cycle:

**Fetching `developer.apple.com` directly returns an empty shell.** The site renders
client-side, so a plain fetch gets the title and nothing else. Appending `.md` to a
documentation URL returns real markdown — that is what the server does, and why it
succeeds where a raw fetch quietly returns a stub you might mistake for the page.

**UI automation is no longer in XCTest.** `XCUIElement`, `XCUIElementQuery` and
their kin live in `XCUIAutomation`; every `XCTest/XCUI*` path 404s. The server
retries across frameworks and will find it, but write the right one. For the
record, since it was checked against Apple and belongs here:
`XCUIElementQuery.containing(_:)` matches elements *containing a descendant* that
satisfies the predicate — it filters by descendant, not by the element's own
attributes. That is the whole reason it composes differently from `matching(_:)`.

Quote declarations from the docs. Do not reconstruct them from memory.

## Building this app: the runbook owns the how

Any `xcodebuild`, `simctl` or `devicectl` run here goes through the **`ios-build`
skill** first, routine ones included — its destination and exit-status rules
prevent failures rather than only explaining them afterwards. Source lives in
`~/.claude/skills/ios-build/`, and the same content is a maintained page at
<https://claude.ai/artifact/L1ruhjyy8eZpN5zZ4phPWT>. Most of
what is in it was paid for on this project. Do not re-derive it.

Four are restated here in one line each, because a skill that has not loaded
cannot warn you off the thing you are about to do:

- **An exit status must not travel through a pipe.** `xcodebuild ... | tail`
  reports tail's status, and a failed build once read as exit 0 here. Capture to
  a file and take `rc=$?` from the command itself — `status` is read-only in zsh.
  A wrapper's or a harness's exit code is not the build's either: one reported
  `completed (exit code 0)` for a run whose log said `exit=65 ** TEST FAILED **`.
- **An assertion that cannot match is not a passing assertion.** Two of three
  assertions in a run reported as a control queried elements that could never
  match anything, so they were incapable of failing. Green, and worthless. Watch
  a check go red before you trust its green.
- **Keep the error you caught.** `catch { }` rendering one fixed string kept
  WeatherKit mislabelled as "needs a physical device" across nine sessions.
  `401 {reason: NOT_ENABLED}` and a bare 401 are different causes wearing the
  same status code, and only the preserved body separates them.
- **Check the artifact before filing a manual step.** "Enable WeatherKit on the
  identifier" sat in Next Up while a signed profile already on disk proved it was
  done. Signed profiles, lockfiles and build outputs are testimony about remote
  state — read them before writing an action item that lives in a browser.

The simulator destination should be dynamically resolved. Use `scripts/run_sim.sh` instead of hardcoding `name=iPhone 17` or `name=iPhone`, as those device models may not exist on the current runtime.

## Toolchain Requirement

Although the deployment target is iOS 18.0, the build host MUST use **Xcode 26 or newer** (iOS 26 SDK). The `GlassCard` component references `glassEffect(_:in:)`, which will fail to compile on older Xcode versions even behind `#available` checks.

## Subsystem Architecture

- **USGS Streamflow**: Driven by `RiverLoader` and `USGSFlowLoader`. Computes percentiles via `RiverFlowStats` (p10/p25/p75/p90) and intentionally caps flow rating below `Prime`. Features use a 22pt fingertip hit-test tolerance for selection.
- **NDBC Buoys & NOAA Tides**: Buoy observation polling is handled by `NDBCLoader` (wave height, water temperature). Tides use a 170-station model.
- **WeatherKit**: PlanWeather implements a 1-hour cache expiry. Note that WeatherKit simulator provisioning is unsupported; testing requires physical device verification via `scripts/verify_weatherkit_device.sh`.
- **Marine Protected Areas (MPAs)**: Polygon logic punches holes in marine areas and resolves status via a 3-tier system (`inside / clear / unavailable`).
- **Season Risk**: The `seasonRisk` table in `fisheries.json` intentionally caps annual rule-variable species to `.fair`.


## CI is Xcode Cloud only

GitHub Actions was removed (`b7f8f23`, billing). There is no `.github/`. Xcode
Cloud runs `ci_scripts/ci_post_clone.sh`; which test plan its Test action uses
is set in App Store Connect, not in the repo. Verify locally before merging.

## Web pages (not the app)

`Artifacts/` holds published claude.ai pages. The app never reads them, and
none of them changes what the app shows. Each folder's `artifact.json` is the
**binding**: its `url` must be passed on every republish, or a second artifact
is minted and the old link goes stale. Read the live version before publishing
(edits have been made outside the repo), and record the new version id after.

| Folder | Page | Source of truth |
|--------|------|-----------------|
| `salmon-rivers/` | Washington Fishing Map: one map (Recent reports, Typical season, Spawning) with Seasons, Spot guides and Creel counts layers; the old Week, Year, Spots and Counts paths redirect into it (2026-10-26) | its README; the Seasons layer's data is `seasons/seasons.json`, built by `scripts/build_fishing_year.py` into `seasons-data.js` |
| `salmon-catch-table/` | SW Washington Creel Table — WDFW weekly counts | `~/database/salmon-rivers/salmon.db` → its README |
| `design-system/` | WA Fish Map design system (Design System type) | `project/` + `index.html`; the type's own files are not copied |
| `one-map-layers-design/` | Washington Fishing Map: one map with layers (Design canvas, 2026-10-26): mockups for the one-map change, not the live map | `project/`; the type's own files are not copied |
| `app-store-listing/`, `interactive-preview/`, `inside-wafishmap/` | Older marketing and explainer pages, still published | `index.html` as published, captured 2026-10-20 |
| `archive/` | Retired pages, kept as last published: `fishing-year-page/` (Washington Fishing Year, now the map's Seasons layer; its `data.js` is frozen) and `three-friends-fishing-hole/` (now the map's Spot guides layer, `salmon-rivers/spots.js`) | `index.html` as published; not rebuilt |

The pages in `archive/` no longer publish: their history is in a
`published-in.json`, not an `artifact.json`, so the main map's binding is the
only owner of its url. A page that still publishes stays at
`Artifacts/<slug>/artifact.json`, one level down: `~/bin/artifact-refs.sh`
(invariants checks 28 and 29) finds bindings only there.

Every fish artifact on the account is in this table. A new one gets a folder
with its `artifact.json` and source the day it is published.

Figma mockup file for the map (one-map layers, guide-pin grouping):
<https://www.figma.com/design/K2rwx7sMdPn2m1oRbEtNcm>. It is a reference only,
never the live page.

Figma component library for the app (Infareds team, built 2026-10-27):
<https://www.figma.com/design/ribqki97SaOhwvwyOsRIj2>. Light/dark color tokens
and components (Rating Badge, Closed Badge, Site Marker, Site Cluster, Layer
Toggle, Rating Legend, Glass Card, Guidance Footer), each description naming
its Swift view and file. Values come from `DesignSystem.swift`, not the
published design system page. Inter stands in for SF Pro, and vector icon
components (`Icon/<symbol name>`) stand in for SF Symbols; Site Marker's pin
icon is a `Glyph` swap. Code Connect is unavailable on the student plans (the
add-mapping call is refused: it needs a Dev or Full seat on an Organization plan),
so the link from design to code is each variable's iOS code syntax
(`DS.Rating.prime`) and each description's Swift file and line. Drift is checked
with `scripts/figma_ds_diff.py` against `docs/design/ds-manifest.json` (refresh it
with `DesignTokenManifestTests`) and a fresh `docs/design/figma-inventory.json`;
`docs/research/2026-10-27-figma-library-drift.md` records the 2026-10-29 run.

Rules that cross from the app into the pages:

- `season.js` ports `FishingRating` from `Fishery.swift`, and
  `test/season.test.js` takes its expected values from named tests in
  `FisheryTests.swift` and `SeasonRiskTests.swift`. **Renaming or removing one
  of those Swift tests fails the Node suite.** Change the rating in Swift and
  JS together.
- Species names on the pages must equal the app's exactly
  (`test/species-vocab.test.js` reads `fisheries.json`).
- Counts (creel) are never ratings, and catch-report colours never share a
  view with seasonal colours. Each page README lists its own rules.

Generated files (`typical.js`, `creel.js`, `counts.js`, `data.js`, `seasons-data.js`, `tides-data.js`, `depth-shading.js`, `geo.js`)
say so in their header. Regenerate them; never hand-edit.

## Tests: four suites

| Suite | Run |
|-------|-----|
| Swift unit + UI (`WAFishMapTests`, `WAFishMapUITests`) | `./scripts/run_sim.sh test` (default plan); unit only: `-testPlan WAFishMapUnit` |
| WeatherKit on hardware | `./scripts/verify_weatherkit_device.sh` |
| Pin edge tap + VoiceOver on hardware | `./scripts/verify_pins_device.sh` (refuses a locked phone; to only build, target `generic/platform=iOS`, since a locked phone's id makes `build-for-testing` hang silently) |
| Web pages (Node, no deps) | `node --test "Artifacts/salmon-rivers/test/*.test.js"`; page check `node Artifacts/salmon-rivers/check-week.mjs` (set `PLAYWRIGHT_CORE` to a `~/.npm/_npx/*/node_modules/playwright-core/index.mjs` whose Chromium build is in `~/Library/Caches/ms-playwright`; a mismatch fails with "Executable doesn't exist"); Seasons data: `scripts/build_fishing_year.py --check` |
| Data scripts (Python) | `/opt/homebrew/bin/python3 -m unittest discover -s scripts -p "test_*.py"` |

Use `/opt/homebrew/bin/python3` for the scripts, as their READMEs do; bare
`python3` on this Mac resolves to the system 3.9. `PinVoiceOverProbe` is a known failure in the default plan (see
STATUS "Known broken") — do not read it as a regression.

## Where things are written down

- `STATUS.md` — what works, what is broken, Next Up, and the recent decision
  log. Older log entries rotate to `STATUS-ARCHIVE.md` (newest first).
- `TASKS.md` — the open checklist. `[you]` marks steps only Daniel can do.
- `docs/research/` — dated source notes behind every data change.
- `docs/superpowers/plans|specs/` — plans and specs for larger changes.
- `docs/NOTES.md` — retro notes from pipeline runs; read before planning a page change.
- `docs/app-store/` — listing copy and the hosted privacy policy source.
- Work lands through a branch and a PR into `main`; Daniel merges.
