# Show pins on the statewide view

## Context

With location off, or outside Washington, the app opens on a statewide map with **no pins at all**. Pins are hidden past 400 km of camera distance because the heat map used to take over there, and the heat map is now switched off (`MapLayers.heatEnabled = false`), so nothing replaces them. Seen in this morning's test captures. Apple's reviewer is likely to see exactly this. Outcome: the opening map always shows pins, grouped into count badges.

1.1 is waiting for Apple and is not touched. This ships in the next version (or a resubmission if Apple rejects 1.1).

## Change

Work in `.claude/worktrees/spotlight-selection`, on a new branch from `origin/main`.

1. **Test first**, `WAFishMapTests/MapDetailLevelTests.swift`:
   - With heat off, pins show at every distance.
   - Never blank: for heat on and off, at every distance, pins or heat are visible.
   - Existing "pins hidden at 400 km" tests pass `heatEnabled: true` explicitly.
   - Watch the new tests fail before changing the code.
2. **Fix**, `WAFishMap/Models/MapDetailLevel.swift`: give `showsPins` a `heatEnabled: Bool = MapLayers.heatEnabled` argument (the same pattern `showsHeat` uses) and return `!heatEnabled || distance < pinMaxDistance`. Update the two comments that promise the heat overlay, there and above `showsPins` in `FishingMapView.swift`. Turning heat back on restores today's behaviour.
3. **Look at it** on the iPhone Air simulator with location off: the opening view and fully zoomed out, light and dark. MapKit already groups colliding pins (`SiteMarkerView.clusteringIdentifier = "site"`, `SiteClusterView`). If the badges still pile into a mass when zoomed far out, stop and show you the pictures before adding any new grouping.
4. Also on screen: tap a badge at statewide zoom (it should zoom to its pins).
5. **Words that go stale**: the review note "zoom in on Puget Sound to see colored pins" in `docs/app-store/listing-draft.md`, the comment in `WAFishMapUITests/PinVoiceOverProbe.swift`, and the pins item in `TASKS.md` (decided: show them). Nothing is sent to Apple.
6. Open a pull request with before and after pictures. You merge.

## Verification

- `xcodebuild -scheme WAFishMap -destination 'platform=iOS Simulator,name=iPhone Air' -derivedDataPath ./DerivedData -skipPackagePluginValidation -testPlan WAFishMap test > log 2>&1; rc=$?`, pass or fail read from `rc`.
- The screenshots from steps 3 and 4.

## Not included

- Try 1.1 on your phone (yours; nothing here replaces it).
- A new TestFlight build.
