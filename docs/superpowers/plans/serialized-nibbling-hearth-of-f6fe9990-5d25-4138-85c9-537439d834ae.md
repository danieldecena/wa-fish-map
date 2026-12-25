# WA Fish Map app: four improvements

## Context

The marine colour scale (PR 184) made the map say more, which makes the remaining weak spots easier to see. Daniel chose all four topics below on 2026-12-24, delivered as one change per topic, app first (the web page only follows where the rating rules must match).

1. Piers and shore spots inherit every fish in their marine area, including halibut (Areas 6, 7, 9) and spot shrimp (Areas 7, 12). 21 sites are affected: 19 piers, 2 shore spots.
2. The card never explains why a Good pin can sit over a Prime fish. Its page dots are faint, and at the largest text sizes a badge reads as belonging to the fish above it.
3. A tapped spot's name can cover the "MA 9" area tag.
4. The App Store pictures show the old colours.

## Order and branches

- **Daniel tests once, at the end (2026-12-24).** Do all four without stopping for him or waiting for a merge.
- Stack the work: topic 1 branches from `rating-scale` (or `main` if 183 and 184 are merged), and each later topic branches from the one before, one PR each. The last branch holds everything, so that is the build he tests.
- Add the four titles to `TASKS.md` first. Record decisions in `STATUS.md` with each topic.
- Commit test and code together: the auto-commit hook can save a half-finished edit.

## 1. Right fish at piers

**Source first.** `CLAUDE.md` requires a WDFW source for a fishing fact. Look for WDFW pages on pier fishing, halibut and spot shrimp, and record quotes and links in `docs/research/<date>-boat-only-species.md`. Flag a species only if the source supports it; if none does, leave it alone and tell Daniel. Not flagged: salmon, lingcod, crab and squid, which `docs/research/2026-09-16-pier-species-position.md` lists as pier or shore catches or leaves open.

**App**
- `WAFishMap/Resources/fisheries.json`: add `"boatOnly": true` to the sourced marine rows. Bump `updated`.
- `WAFishMap/Models/Fishery.swift`: decode the optional flag on `SpeciesSeason` (absent means false). Add `AreaFishery.fromShore`, the same area without those rows. Check the flag survives `resolvingSeasonRisk` and `resolvingYear`.
- `WAFishMap/Services/FishingMapModel.swift`: in `fishery(for: FishingPier)`, and in `fishery(for: AccessSite)` when `hasLaunch` is false, return `marine.fromShore`. Pin colour, card, species filter and closure badge all read these two functions, so nothing else changes.
- The area's own card and fill keep all fish. Boat launches are unchanged.

**Web page, same PR, so the two cannot disagree**
- `scripts/build_typical_sites.py`: drop the flagged rows for piers and shore spots, under a separate scope (`shore:9`). `fillArea` in `index.html` picks the first guide scoped `area:9`, so reusing that scope could show the shore list for the whole area.
- Regenerate `typical.js` and update `test/typical.test.js`. Publish only after Daniel says so.

**Expected effect** (measured for 2026 and 2027, if both species are flagged). Fair becomes Slow at these sites, and no other month changes colour:

| Area | Months |
|---|---|
| 6 | April |
| 7 | April, May |
| 9 | March, April, May |
| 12 | June |

**Tests:** a pier in Area 9 lacks halibut while a launch and the area keep it; filtering by Halibut makes that pier neutral, not Slow; a shore spot behaves like a pier; the flag survives both stamping steps.

## 2. Clearer spot card

All in `WAFishMap/Spotlight/SelectionCard.swift`, plus one derived value in `CardData.swift`.

- **Explain the colour.** On the first Fishing page, when no species filter is on and the overall rating differs from the best fish listed, add one line: "Good overall. The colour weighs the best three fish here." Lakes say "averages". It is absent on closed piers, rivers, and cards with no rating or no fish listed.
- **Dots.** Inactive dots move from `.tertiary` to a tone of at least 3:1 on the card in light and dark; the current dot grows from 6 to 8 pt. Reuse the measuring approach in the existing contrast tests.
- **Large text.** Keep the badge above its name, but widen the gap between fish so each badge sits visibly closer to its own name.

**Tests:** unit tests for when the line shows and hides (Good over Prime, Slow over Fair, equal, filtered, closed pier, lake, river). Existing UI tests already cover card size, 44 pt buttons and guidance on every page.

## 3. Cleaner map labels

- `WAFishMap/Map/FishingMapRepresentable.swift`, `viewport(of:picked:spotlight:)`: the obstacle list skips `AreaLabelAnnotation`. Include visible area tags.
- `WAFishMap/Models/TooltipPlacement.swift`: mark an obstacle as a pin or a tag. Pins still matter most, so a tag only breaks ties between places that cover the same pins. This keeps the 2026-12-13 rule that the label never covers a pin while a clear place exists.

**Tests** in `TooltipPlacementTests`: the label moves off a tag when another place is clear; it covers a tag before it covers a pin; existing cases stay green.

## 4. New App Store pictures

Last, from the branch that holds 1 to 3:

- Retake the six frames in `docs/app-store/screenshots/asc-6.5/` (Tacoma, South Sound card, Seattle, San Juans, Spokane, Hood Canal) at 1284x2778 in light mode, on the simulator. `scripts/app_store_screenshots.sh` makes a different set, so use its status bar and wait steps with the `-uiTestingRegion` and `-uiTestingSelect` launch options.
- Look at every frame before keeping it: map fully drawn, no spinner, no sample-data square. The app sat blank for 20 seconds or more at times on 2026-12-24.
- Update `docs/app-store/listing-draft.md`. **Do not upload:** 1.1 is in App Review, and these belong to the next version. Uploading stays with Daniel.

## Verification, for each topic

1. Watch the new tests fail before the change, then pass.
2. Load the `ios-build` skill. Run the `WAFishMapUnit` plan, then the UI tests without the two probes, on the booted simulator, never on the iPhone.
3. Topic 1 also: `node --test "Artifacts/salmon-rivers/test/*.test.js"`, `check-week.mjs`, and the Python script tests.
4. Open the app on the simulator and look, in light and dark:
   - Topic 1: a pier in Area 9 in May, beside the area card.
   - Topic 2: a Good pin with a Prime fish, at normal and at the largest text size.
   - Topic 3: `-uiTestingSelect pinInArea:9`, with the tag clear of the name.

## Hand-off, once all four are done

- Leave the finished app open on the simulator.
- Give Daniel one short test list, one or two taps per topic, saying what he should see.
- List the PRs in merge order. Nothing is merged, uploaded or published to the web before he has tested.

## Not in this plan

- Shore versions of other fish, high-lake timing, new coastal sites: each needs its own sources.
- The shield icon that can read as a warning: a design choice, not yet decided.
- App submission, and any test on the iPhone.
