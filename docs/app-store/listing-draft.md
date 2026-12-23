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
1. Launch the app. Location is optional; declining still shows the whole state. Outside Washington the map opens statewide: zoom in on Puget Sound (Seattle/Tacoma) to see colored pins.
2. Tap any colored pin to open its card. It starts with what's biting now; the arrows turn pages for each species and its best months, sunrise/sunset, tides (marine sites) and Apple Weather wind and rain for the planned hour. Tapping water or a river opens a card for that area or river.
3. Tap "All species" at the top to filter, or the date and time pills to plan another day. Pins recolor.
4. With no card open, "Rivers" at the top draws river lines and the (i) button opens the guidance note with a link to WDFW. The rating colour key is the second to last page of every card.

Data and scope
- Access sites, marine areas and lakes come from public Washington Department of Fish and Wildlife (WDFW) map services; tides from NOAA; river flow from USGS; weather from WeatherKit. The app is not affiliated with or endorsed by WDFW.
- Ratings are editorial timing guidance, not regulations. Every page of every card has a shield button that opens its Rules and sources page, with a disclaimer and a link to WDFW to confirm seasons and limits.
- Sites WDFW lists as closed are labeled "Closed".

WeatherKit (Guideline 5.2.5)
- WeatherKit is used in one place: the "Wind & rain" page of the card for any launch or pier (tap a pin, then press the left arrow three times).
- Directly under the forecast the app shows the Apple Weather mark (served by WeatherAttribution, light/dark variant) and an "Other data sources" link that opens WeatherAttribution.legalPageURL. Tapping the mark opens the same page.
- A screen recording on a physical iPhone showing this is attached.

Privacy
- No accounts, ads, analytics or tracking. Device location stays on the device and only centers the map. Weather and directions use the selected site's coordinates, not the user's. App Privacy: Data Not Collected.
- Privacy policy: https://danieldecena.github.io/wa-fish-map/privacy.html
```

Before submitting this text, reshoot the screen recording: the attached one shows the old detail sheet.

## App Privacy questionnaire (ASC) — fill exactly

| Question | Answer |
|---|---|
| Tracking? | **No** |
| Purchase history / contact / financial / health / sensitive info? | **No** |
| Location | **No** — the device location only moves the map on the phone; weather and directions send the launch's coordinates, never the user's |
| Diagnostics / usage / product interaction collected by you? | **No** (Apple may collect separately) |

Do **not** declare tracking domains. WeatherKit is Apple’s framework; you are not selling location.

## Screenshots

ASC holds 6 on the iPhone 6.5" slot (1284x2778): Tacoma, Boston Harbor sheet, Seattle, San Juans, Spokane, Hood Canal. A replacement set was captured 2026-12-22 on the iPhone Air simulator (iOS 27.2) from `main` at d00d2da against live data, after the spotlight card replaced the detail sheet: five maps with `simctl location` set per region (Tacoma 47.29,-122.52; Seattle 47.61,-122.33; San Juans 48.53,-123.02; Spokane 47.66,-117.43; Hood Canal 47.55,-123.00) and 45 s or more from launch to capture, and the Boston Harbor card opened by tapping its pin (location 47.14,-122.90), not the `-uiTesting` seam. It was dark at capture time, so the plan was set to Dec 23 about 9 AM with the app's own date picker on each launch, and the status bar clock was overridden to match. Ratings are December's. Resized from 1260x2736 with `sips -z 2778 1284` into `screenshots/asc-6.5/`; not yet uploaded. iPhone-only, so no iPad set is required.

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
- [ ] Release after approval
