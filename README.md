# WAFishMap

A native iOS map of Washington fishing: every WDFW marine area, every public
launch and fishing pier, rivers, and lakes, each rated by how good the season
is right now.

Fish Washington (WDFW) stays the rulebook. This app shows geography and
curated seasonal timing, never live bag limits or open/closed dates. Every
screen that shows guidance carries a disclaimer and a link to WDFW.

## What it does

- **Statewide map.** All marine areas (layer 6) and all launches (layer 0) are
  fetched live from WDFW, with bundled GeoJSON as the offline fallback. The
  camera opens on the whole state, then eases to the user's location once, and
  only if the fix is inside Washington.
- **Seasonal rating.** Each site is coloured blue, amber, orange or red (Slow,
  Fair, Good, Prime) from hand-curated best and good months in
  `WAFishMap/Resources/fisheries.json`. Species with annually set seasons are
  capped at Fair so they never read as Prime.
- **Pick a species or a date.** Pins, clusters, the density overlay and area
  fills recolour for the chosen species and month.
- **Site sheets.** Tap a launch or pier for NOAA tides at the nearest of 170
  stations, what is biting now, best months, lake facts, sunrise and sunset,
  and a "Before you go" block (emergency rules, Marine Protected Areas).
- **Rivers.** USGS streamflow compared with the river's own percentiles.
  Flow raises or lowers a rating but never takes it to Prime.
- **Conditions.** NDBC buoy waves and water temperature, and plan-time weather
  from Apple WeatherKit.

Scope details and the rules for editing the guidance data are in
[CLAUDE.md](CLAUDE.md).

## Quick start (Mac)

Needs **Xcode 26 or newer**. The chrome calls `glassEffect(_:in:)`, so the app
compiles against the iOS 26 SDK even though it deploys to iOS 18.

```zsh
git clone git@github.com:danieldecena/wa-fish-map.git ~/developer/wa-fish-map
cd ~/developer/wa-fish-map
open WAFishMap.xcodeproj
```

Run on the iOS Simulator from Xcode, or test from Terminal. The script picks
the first available iPhone simulator, so no device name is hardcoded:

```zsh
./scripts/run_sim.sh test
```

See [SETUP.md](SETUP.md) for signing and troubleshooting.

## Tests

| Suite | Run |
| ----- | ----- |
| Swift unit and UI | `./scripts/run_sim.sh test` (unit only: `-testPlan WAFishMapUnit`) |
| WeatherKit on hardware | `./scripts/verify_weatherkit_device.sh` |
| Pin tap and VoiceOver on hardware | `./scripts/verify_pins_device.sh` |
| Web pages (Node, no dependencies) | `node --test "Artifacts/salmon-rivers/test/*.test.js"` |
| Data scripts (Python) | `/opt/homebrew/bin/python3 -m unittest discover -s scripts -p "test_*.py"` |

Two things to know:

- WeatherKit mints its token from the provisioning profile, which a Simulator
  build lacks, so the live wind and rain fetch can only be checked on a phone.
  The script refuses with the specific fix if the iPhone is not attached,
  paired and in Developer Mode.
- `PinVoiceOverProbe` is a known failure in the default plan. It is not a
  regression.

Use `/opt/homebrew/bin/python3` for the scripts; bare `python3` on this Mac is
the system 3.9. CI is Xcode Cloud only (`ci_scripts/ci_post_clone.sh`); there
is no GitHub Actions, so run the suites locally before merging.

## Layout

| Path | What is there |
| ---- | ------------- |
| `WAFishMap/` | The app: `Models/` (pure logic), `Services/` (network loaders), `Map/`, SwiftUI views, `Resources/` (bundled data) |
| `WAFishMapTests/`, `WAFishMapUITests/` | Swift Testing unit tests and XCUITest probes |
| `scripts/` | Data builders (`build_*.py`), live checks (`verify_*`), simulator and device runners |
| `Artifacts/` | Companion web pages, published separately (below) |
| `docs/` | Research notes behind every data change, plans and specs, App Store copy, design notes |
| `STATUS.md`, `TASKS.md` | What works, what is broken, what is next, and the open checklist |

## Changing the data

`fisheries.json` is guidance, not regulation, so a new row needs a WDFW source
recorded in `docs/research/` before it lands. Bump its `updated` field when you
edit it. It also feeds the web page's Typical season mode, so after any change
rerun:

```zsh
/opt/homebrew/bin/python3 scripts/build_typical_sites.py
node --test "Artifacts/salmon-rivers/test/*.test.js"
```

Files with a "generated" header (`typical.js`, `creel.js`, `counts.js`,
`seasons-data.js` and similar) are rebuilt by their script, never edited by
hand.

## Web pages

`Artifacts/` holds published claude.ai pages built from the same data. The app
never reads them.

- **Washington Fishing Map** (`salmon-rivers/`): recent SW Washington salmon
  reports, a Typical season mode that rates about 540 sites with a JS port of
  the app's rating, and Seasons, Spot guides and Creel counts layers.
- **SW Washington Creel Table** (`salmon-catch-table/`): WDFW weekly creel
  counts.
- **Design system** (`design-system/`) and the one-map design canvas
  (`one-map-layers-design/`).
- **Older pages** kept with their published source: the App Store listing, its
  interactive preview, and the "Inside WAFishMap" explainer. Retired pages are
  in `archive/`.

Each folder has its own README and an `artifact.json` holding its published
URL. Pass that URL on every republish, or a second artifact is created and the
old link goes stale. Page check (needs Playwright, see the folder README):
`node Artifacts/salmon-rivers/check-week.mjs`.

## Contributing

Work lands through a branch and a pull request into `main`; the owner merges.
Commit messages are imperative with the reasoning in the body.

## Troubleshooting an empty Xcode navigator

If Xcode shows **Failed to open ContentView.swift** and the project tree is
empty:

```zsh
cd ~/developer/wa-fish-map
zsh scripts/check_xcode_layout.sh
```

If sources are missing, restore them from git:

```zsh
git checkout -- WAFishMap WAFishMapTests
```

If sources exist but Xcode is empty, quit Xcode, clear its caches, and reopen:

```zsh
rm -rf ~/Library/Developer/Xcode/DerivedData/WAFishMap-*
open WAFishMap.xcodeproj
```

Still broken? Recreate the project shell in Xcode (File > New > Project > iOS
App, name **WAFishMap**, save into this folder, SwiftUI + Swift Testing).
Delete any duplicate `WAFishMapApp.swift` or `ContentView.swift` stubs Xcode
generates and keep the ones already in `WAFishMap/`.
