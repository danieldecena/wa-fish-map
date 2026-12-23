# handoff.md — 1.1 waits at App Review; statewide pins are merged and on TestFlight as build 1.1 (3)
_Updated: 2026-12-23 01:41 · Session 1 · Status: IN PROGRESS · Branch/commit: origin/main b477825_
_History: keep 10 snapshots · committed_

## 01 THE GOAL
- WAFishMap: native iOS map of Washington fishing spots with curated seasonal guidance. Read `CLAUDE.md` first; it owns scope and editing rules.
- This session started as: finish the spotlight selection work (tap an area, river, lake or pin: the map dims around it and a card docks at the bottom). It grew into shipping 1.1.
- Definition of done for 1.1: approved by Apple and released by Daniel. Release type is MANUAL, so approval alone publishes nothing.
- Locked constraints:
  - Daniel merges. Merge a PR only when he says so for that PR.
  - Submissions to Apple (beta review or App Store review) need his yes each time. `submit-beta` is never run without it.
  - iPhone only (no iPad).
  - Only one iOS simulator at a time; another session may be using it. Never shut it down.
  - Seasonal ratings are guidance, not regulation (see `CLAUDE.md`).

## 02 CURRENT STATE
- Verified at 2026-12-23 about 01:40:
  - App Store: 1.0 READY_FOR_SALE; 1.1 WAITING_FOR_REVIEW, carrying build 1.1 (2), which does NOT have the statewide pins.
  - TestFlight: 1.1 (3) VALID and IN_BETA_TESTING, internal group only, built from b477825. Not sent to the outside group `insideout`.
  - `origin/main` b477825 = merge of PR 173.
- Works, per tests and simulator: statewide pins (`showsPins` in `WAFishMap/Models/MapDetailLevel.swift`, pins up to every distance while `heatEnabled = false`); spotlight card (`Spotlight/SelectionCard.swift`); pin-wins-the-tap (`isNearPin` in `Map/FishingMapRepresentable.swift`, 65 pt reach, 0.4 s wait).
- Last full test run (branch of PR 173, iPhone Air simulator): 472 unit tests in 67 suites passed; 27 UI tests, 3 skipped, 0 failures; `rc=0`.
- Not verified anywhere on a real phone: the spotlight card, a tap near a pin, VoiceOver, the Apple Weather mark, statewide pins.
- Broken: nothing known from this session.
- Progress: spotlight work done and merged; 1.1 submitted; statewide pins done, merged, on TestFlight.

## 03 FILES INVOLVED
### Source
- `WAFishMap/Models/MapDetailLevel.swift` — `pinMaxDistance = 400_000`; `showsPins(atCameraDistance:heatEnabled:)` returns `!heatEnabled || distance < pinMaxDistance` — modified, done
- `WAFishMap/Models/MapLayers.swift` — `heatEnabled = false` hides the heat map — read only
- `WAFishMap/FishingMapView.swift` — one-row top bar, icon-only date button (`planDateButton`), card and tooltip overlays, VoiceOver announcement — done
- `WAFishMap/Map/FishingMapRepresentable.swift` — `syncSpotlight`, `syncMargins`, `syncCamera`, `route(tapAt:in:)`; `isNearPin` with `pinReachPoints = 65`, `pinPickWait = 0.4`, `lastPinPick` — done
- `WAFishMap/Spotlight/SelectionCard.swift`, `WAFishMap/Spotlight/PinTooltip.swift` — docked card (fixed height) and pin label — done
- `WAFishMap/Models/SpotlightSelection.swift`, `SpotlightCamera.swift`, `SpotlightAnnouncement.swift`, `CardContent.swift` — selection, camera, spoken text, card pages — done
### Tests
- `WAFishMapTests/MapDetailLevelTests.swift`, `WAFishMapTests/MapCoordinatorTests.swift` — modified, done
- `WAFishMapUITests/SpotlightUITests.swift` (new), `GuidanceOnEveryCardUITests.swift` (renamed) — done
- `WAFishMapUITests/PinVoiceOverProbe.swift` — comment updated; `CLAUDE.md` lists it as a known failure in the default plan
### Config, docs, store
- `docs/superpowers/specs/2026-12-13-spotlight-selection-design.md` — "Decisions on the Mac" wins
- `docs/superpowers/plans/2026-12-13-spotlight-selection.md`, `2026-12-23-statewide-pins.md` — both carried out
- `docs/app-store/listing-draft.md` — listing copy, review notes, how screenshots were captured
- `docs/app-store/screenshots/asc-6.5/` — six 1284x2778 images, uploaded to the 1.1 version
- `scripts/app_store_screenshots.sh` — comments still describe the old sheets; not run since
- `~/developer/app-ship/ship.py` (`status|upload|wait|internal|submit-beta wafishmap`), settings `apps/wafishmap.json`, log `runs/wafishmap.jsonl` (uncommitted lines there)
### Data and results
- `docs/screenshots/2026-12-23-statewide-pins/` — before and after pictures
- `docs/research/2026-12-23-river-reports.md` — from a side session this session started

## 04 WHAT CHANGED
### Session 1 — 2026-12-13 to 2026-12-23
- PR 163 — spotlight: dim, outline, glow, camera fit and restore, docked card replacing the iPhone sheets, pin label, one-row top bar, accessibility (spoken selection, 44 pt buttons, opaque surfaces under Increase Contrast), pin wins a tap.
- PR 164 — new screenshots. PR 165 — version 1.0 to 1.1. PR 166 — tidy TASKS. PR 167 — date button is a calendar icon.
- PR 168, 169 — river ratings through Dec 19, live web map version 64 (done by a side session, `refresh-river-catch-repo`; the publish and the Cowlitz date are its report, UNVERIFIED here). PR 170 — retaken screenshots. PR 171 — review notes name the top bar icons. PR 172 — record the submission. PR 173 — pins at every zoom.
- App Store Connect: created version 1.1, uploaded six screenshots, attached build 2, entered "What's New", removed the heat overlay line from the description, replaced the review notes, submitted 1.1 for review WITHOUT a screen recording (Daniel's choice: "Submit without it"). 1.0 was read back unchanged.
- TestFlight: builds 1.1 (1), (2), (3), internal only.
- Outside the repo: added the Xcode MCP server at user scope (asked for); shut down two other sessions' simulators with Daniel's approval.
### Temporary hacks to clean up
- None in source. Leftover build folders in `.claude/worktrees/spotlight-selection` (`DerivedData/`, `DerivedData-device/`).

## 05 WHAT FAILED + WHY [!] DO NOT REPEAT
- **Approach:** write only `layoutMargins.bottom` on the map view. **Result:** safe area added again into the other sides each time; zoom ended behind the card or far out. **Why:** writing one side re-bakes the safe area. **Status:** DEAD END — RULED OUT (session 1). Write all four sides.
- **Approach:** remove spotlight overlays with the camera still. **Result:** stale dim and ring stayed painted. **Why:** MapKit does not repaint. **Status:** DEAD END (session 1). Set the renderer `alpha = 0` before removing.
- **Approach:** let the card size itself per page. **Result:** height 190-330 while paging. **Status:** RULED OUT (session 1). Fixed height.
- **Approach:** act on every map tap at once. **Result:** a tap 19 pt below a pin selected the pin and the water. **Status:** fixed by waiting `pinPickWait` when the tap is near a pin; do not remove the wait.
- **Approach:** 44 pt header buttons with default spacing. **Result:** "Marine Area 13" wrapped to two lines. **Status:** fixed with negative header padding.
- **Approach:** capture store screenshots by hand with taps. **Result:** an outside tap picked the Mineral Lake pin. **Status:** DEAD END; use a temporary XCUITest (method in `listing-draft.md`), then `git checkout` it.
- **Approach:** XCUITest element lookup by "Boston Harbor". **Result:** no such element; used a coordinate tap. Frame 02 is therefore the Marine Area 13 card, named `02-south-sound-card.png`.
- **Approach:** trust `TEST SUCCEEDED` for screenshot capture. **Result:** six blank maps saying "Location is off". **Why:** permission was lost. **Status:** reset location authorization, tap "Allow While Using App", assert the label is absent, and look at the images.
- **Approach:** upload a new TestFlight build as 1.0. **Result:** "Invalid Pre-Release Train. The train version '1.0' is closed". **Status:** DEAD END. The same will happen to 1.1 once it is approved; the next build then needs 1.2.
- **Approach:** signed commit while 1Password would not sign ("1Password: failed to fill whole buffer"); the 1Password environments plugin cannot sign. **Status:** ask Daniel to unlock; save unsigned only if he approves. Signing worked later.
- **Approach:** install straight to the phone. **Result:** phone "unavailable" to devicectl (build itself succeeded). **Status:** used TestFlight.
- **Approach:** `ship.py upload` for a specific copy. **Result:** it has no source flag; it builds `project_dir` (the main checkout, on `readme-refresh`). **Status:** point `apps/wafishmap.json` at a clean copy of `origin/main` for the upload, then restore it byte for byte. The `testflight-shipper` agent does this.
- **Approach:** simulator destination by shell variable id. **Result:** blocked by a hook. **Status:** use `name=iPhone Air` or `simctl ... booted`.
- **Approach:** write a file in the main checkout or another worktree from a worktree session. **Result:** write guard refuses. **Status:** work in the session's own copy.
- Wrong statement made to Daniel and corrected: "1.1 goes public on approval". It does not; release is manual.
- Harmless flake seen once: UI launch failed with "no process ID"; passed on rerun.

## KEY DECISIONS
- Areas, rivers and lakes always fit the camera; a pin pans only if out of view and never zooms in — the spec's "Decisions on the Mac" wins over "zoom only if not visible" (session 1).
- A tap near a pin goes to the pin only — Daniel: "Pick only the pin" (session 1).
- Tapping a dimmed pin group dismisses and keeps the zoom; the alternative left a dimmed map (session 1).
- Outline renders about 3 pt though the spec says 1.5; Daniel chose to go on (session 1).
- iPad check dropped — "no ipad" (session 1).
- Pins show on the statewide map while heat is hidden — Daniel picked it; MapKit's own clustering was enough, so no new grouping was added (session 1).
- 1.1 submitted without a screen recording; record one only if Apple asks (session 1).
- Build 3 went to the internal group only (session 1).

## EVIDENCE & DATA
| Check | Result |
|---|---|
| Unit tests at session start | 416 passed |
| After spotlight and accessibility | 470 unit, 27 UI (3 skipped) passed |
| Pins test before fix | rc=65, only the two new tests failed (9 issues) |
| Full plan after pins fix | 472 unit, 27 UI (3 skipped), 0 failures, rc=0 |
| Statewide view after fix | about 20 badges; about 13 zoomed far out; tapping "90" zoomed to its spots |
- Six new UI tests were each seen failing with the app deliberately broken.

## USER FEEDBACK & PREFERENCES
- "Don't merge anything; I merge." Later merges were each an explicit "merge it" / "Merge".
- Plain replies: outcome first, plain words, short, no em dashes, no git terms, no emoji.
- Ask through question cards, not questions in chat text (a hook rejects those). He often works over Remote Control from his phone.
- "make it a one row tool bar", "make cards not change size when switch pages", "make the calendar just calendar icon".
- "That was blocked too, and I won't work around the rule."
- Show screenshots of visual changes, light and dark.
- "no ipad".

## 06 NEXT STEP
1. Find out 1.1's state at Apple (App Store Connect, or read `appStoreVersions` by importing `client()` from `~/developer/app-ship/ship.py`; `ship.py status` does not show it). Do not release or submit anything without Daniel's yes.
2. Daniel tries 1.1 (3) on the phone: statewide pins (zoom out), spotlight card, tap near a pin, VoiceOver, Apple Weather mark.
3. If Apple rejects 1.1: fix, attach build 3 or newer (it has the pins), resubmit on his yes. If approved: he releases it; the pins then need a 1.2.
4. Around Jan 1: re-read river rules and reports; Lower Columbia coho goes release-only and the map will not say so until the rating is updated (TASKS.md, Puget Sound river reports line).
5. Tidy stale lines on request: `STATUS.md` "Known broken" (screenshots) and "Next Up" (retake screenshots), `TASKS.md` "Retake the App Review recording".

## RISKS & OPEN QUESTIONS
- Releasing 1.1 as it stands ships build 2, without statewide pins.
- Cowlitz river report goes gray after Dec 26 unless refreshed.
- Main checkout `~/developer/wa-fish-map` is on `readme-refresh`: 3 commits not in main, 60 behind. Not this session's work; do not switch or merge it unasked.
- Old open PRs: 106, 61, 47 (draft), 45 (DO NOT MERGE), 8.
- The repo is PUBLIC on GitHub: anything committed, this file included, can be read by anyone.
- This file is on branch `handoff-2026-12-23` (backed up online, deliberately not merged), not on main. Read it with `git show origin/handoff-2026-12-23:handoff.md`.
- Questions needing Daniel: none.

## QUICK START
    # Key files to read first
    CLAUDE.md
    docs/superpowers/specs/2026-12-13-spotlight-selection-design.md
    WAFishMap/Map/FishingMapRepresentable.swift
    TASKS.md   (read origin/main's copy, the main checkout is behind)
    # Data files
    WAFishMap/Resources/fisheries.json  (ratings)   WAFishMap/Resources/lakes.json  (lake facts)
    # Verify current state, from a clean copy of origin/main
    xcodebuild -scheme WAFishMap -destination 'platform=iOS Simulator,name=iPhone Air' -derivedDataPath ./DerivedData -skipPackagePluginValidation -testPlan WAFishMap test > test.log 2>&1; rc=$?
    ~/developer/app-ship/ship.py status wafishmap
    # Next action: check 1.1's review state at Apple

## RESUME INSTRUCTIONS
1. Read this file fully.
2. Check the files in 03; flag any drift from this handoff.
3. Do NOT retry anything in 05 unless the user says so.
4. Read the key files, then 2–3 adjacent files not listed (configs, shared utils): this file covers what the last session focused on, not everything that matters.
5. Continue from 06, step 1, after the user's go-ahead.
