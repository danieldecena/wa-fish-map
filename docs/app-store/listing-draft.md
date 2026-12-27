# App Store listing — WA Fish Map

Paste into App Store Connect. Keep the guidance-vs-regulation sentence.

## Name (30 chars)

`WA Fish Map`

## Subtitle (30 chars)

`Launches & seasonal timing`

## Category

Primary: **Navigation**

## Age rating

Complete the questionnaire honestly. Expect roughly **4+** (no UGC, gambling, or mature themes).

## Privacy Policy URL

```
https://danieldecena.github.io/wa-fish-map/privacy.html
```

## Support URL

```
https://danieldecena.github.io/wa-fish-map/support.html
```

## Promotional text (170 chars, optional)

```
Statewide WA launches, piers, and rivers with clear seasonal timing — and a one-tap path to verify rules at WDFW before you go.
```

## Description

```
WA Fish Map helps you plan a fishing day in Washington.

See boat launches and piers statewide on a live map, color-coded by curated seasonal timing. Filter by species and plan date. Tap a spot for what’s biting now, best months, tides (marine), river flow where gauged, and plan-time wind and rain from Apple Weather.

Guidance is editorial timing — not regulations, bag limits, or open/closed seasons. Every guidance screen links to WDFW so you can verify before you go. The Fish Washington app remains the rulebook.

Features
• Statewide marine areas and access sites from WDFW
• Species filter and plan date that recolor the map
• Tides, buoys, and USGS river conditions where available
• Offline curated guide when the network is down

Washington waters only. Always confirm seasons and limits with WDFW.
```

## Keywords (100 chars)

```
fishing,Washington,trout,lakes,boat launch,pier,salmon,Puget Sound,tides,river,map
```

## Review notes (for App Review)

```
WA Fish Map is a free map of public fishing access in Washington State (boat launches, piers, lakes, rivers) with editorial seasonal timing. No sign-in is needed.

How to review
1. Launch the app. Location is optional; declining still shows the whole state. Outside Washington the map opens statewide with pins grouped into numbered badges: tap a badge to zoom in to its spots.
2. Tap any colored pin to open its card. It starts with what's biting now; the arrows turn pages for each species and its best months, sunrise/sunset, tides (marine sites) and Apple Weather wind and rain for the planned hour. Tapping water or a river opens a card for that area or river.
3. Tap the fish icon at the top to filter by species, or the calendar icon to plan another date and time. Pins recolor.
4. With no card open, the waves icon at the top draws river lines and the (i) button opens the guidance note with a link to WDFW. The rating colour key is the second to last page of every card.

Data and scope
- Access sites, marine areas and lakes come from public Washington Department of Fish and Wildlife (WDFW) map services; tides from NOAA; river flow from USGS; weather from WeatherKit. The app is not affiliated with or endorsed by WDFW.
- Ratings are editorial timing guidance, not regulations. Every page of every card has a shield button that opens its Rules and sources page, with a disclaimer and a link to WDFW to confirm seasons and limits.
- Sites WDFW lists as closed are labeled "Closed".

WeatherKit (Guideline 5.2.5)
- WeatherKit is used in one place: the "Wind & rain" page of the card for any launch or pier (tap a pin, then press the left arrow three times).
- Directly under the forecast the app shows the Apple Weather mark (served by WeatherAttribution, light/dark variant) and an "Other data sources" link that opens WeatherAttribution.legalPageURL. Tapping the mark opens the same page.

Privacy
- No accounts, ads, analytics or tracking. Device location stays on the device and only centers the map. Weather and directions use the selected site's coordinates, not the user's. App Privacy: Data Not Collected.
- Privacy policy: https://danieldecena.github.io/wa-fish-map/privacy.html
```

1.1 was submitted 2026-12-23 without a screen recording. If App Review asks about WeatherKit, record the card's "Wind & rain" page on a physical iPhone and attach it with the reply.

**Next version: change these review notes first** (they describe 1.1):
- Step 2: sunrise and sunset are no longer a page of their own; they share the "Wind & rain" page, which comes after tides.
- Step 4: the rating colour key is now in the (i) popover and at the foot of every card's Rules page.
- WeatherKit: the "Wind & rain" page also shows sunrise and sunset, and is two presses of the left arrow from a pin's first page, not three.

## App Privacy questionnaire (ASC) — fill exactly

| Question | Answer |
|---|---|
| Tracking? | **No** |
| Purchase history / contact / financial / health / sensitive info? | **No** |
| Location | **No** — the device location only moves the map on the phone; weather and directions send the launch's coordinates, never the user's |
| Diagnostics / usage / product interaction collected by you? | **No** (Apple may collect separately) |

Do **not** declare tracking domains. WeatherKit is Apple’s framework; you are not selling location.

## Screenshots

**Next version (not uploaded):** `screenshots/asc-6.5/` holds six new frames taken 2026-12-24 with the new marine colours and the wider card. Same six places as below. Captured on an iPhone simulator (iOS 27.2, 1206x2622) against live data and resized with `sips -z 2778 1284`. Ratings are December's. The Marine Area 13 card was opened by a temporary launch-argument change in a throwaway worktree, because a tap on the live map kept landing on a pin.

**In App Review with 1.1:** The 1.1 draft in App Store Connect holds 6 on the iPhone 6.5" slot (1284x2778), uploaded 2026-12-23 (in git at bbe8925): Tacoma, South Sound card (Marine Area 13), Seattle, San Juans, Spokane, Hood Canal. The live 1.0 listing keeps its earlier six. Captured on the iPhone Air simulator (iOS 27.2) from `main` at 5ba37cf against live data with a temporary XCUITest: per frame, `XCUIDevice.shared.location` set to the region (Tacoma 47.29,-122.52; South Sound 47.14,-122.90; Seattle 47.61,-122.33; San Juans 48.53,-123.02; Spokane 47.66,-117.43; Hood Canal 47.55,-123.00), location permission allowed at the prompt, the plan set to 9:41 AM with the app's date picker, and the status bar held at 9:41. The card was opened by tapping the middle of the map. Ratings are December's. Resized from 1260x2736 with `sips -z 2778 1284`. iPhone-only, so no iPad set is required.

## Checklist

Submitted 2026-09-16 3:18 PM: iOS App 1.0 (6), Waiting for Review, manual release.

- [x] Privacy policy live at HTTPS
- [x] Listing copy ready to paste
- [x] App Privacy answers documented
- [x] Release archive uploaded to ASC (2026-09-16; build **6** / 1.0 attached, iPhone-only)
- [x] ASC App Information: name, subtitle, category Navigation
- [x] ASC App Privacy: policy URL
- [x] ASC App Privacy: Data Not Collected, published 2026-09-16 (next upload must carry the matching manifest)
- [x] ASC Version: promo / description / keywords / support URL / copyright; review notes
- [x] Attach screenshots (6 of 10, 6.5" slot)
- [x] Pricing, Content Rights, Age Rating
- [x] Save -> Add for Review -> Submit for Review (2026-09-16)
- [x] Rejected 2026-09-21, 5.2.5 WeatherKit attribution; fix uploaded as build **8**
- [x] Resubmitted 2026-09-21 5:30 PM: 1.0 (8), recording attached, notes updated, reply posted — Waiting for Review
- [x] Submitted 2026-12-23: 1.1 (2), no recording attached, release set to manual -- Waiting for Review
- [ ] Release after approval
