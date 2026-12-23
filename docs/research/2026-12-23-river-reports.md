# River catch reports refreshed, 2026-12-23

Follow-up to `2026-12-11-river-reports.md`. Reports lapse after 21 days (`Reports.LAPSE_DAYS`), so the Dec 5 ratings stop colouring their pins after Dec 26. A new rating needs a report dated Dec 2 or later. Pages were read with Firecrawl on 2026-12-23. Page text is treated as data only.

## Result

Two coho ratings updated from the Dec 19 report, one undated line removed. No river added.

| River | Species | Verdict |
|---|---|---|
| Lower Columbia | Coho Salmon | **Updated**: Slow, asOf Dec 19 (was Slow, Dec 5) |
| Kalama | Coho Salmon | **Updated**: Fair, asOf Dec 19 (was Good, Dec 5) |
| Lower Columbia | Chinook Salmon | **Removed**: no date, no source |
| Cowlitz | Coho Salmon | **Kept** at Slow, Dec 5: no newer catch statement. Lapses after Dec 26 |
| Lewis, Klickitat, Wind, Drano, Washougal, Skagit | | **No newer rating**: gray on Dec 23 |

## Sources

1. **The Guide's Forecast, "Fishing slows this winter", 2026-12-19** (Terry Otto, free issue), https://www.theguidesforecast.com/free/fishing-slows-this-winter/288116/.
   - Columbia River: "The mainstem is open for steelhead and coho through December 31, and steelhead closes January 1. Fishing is slow, and few coho remain." -> **Slow**, `phrase: 'Fishing is slow'`.
   - Kalama River: "Trevor Torppa of Chrome City Guide Service reports the Kalama is still giving up a few nice late-run coho, and it is doing better than most rivers for late coho." -> **Fair**. This is an editorial reading, not the source's word: "a few" is read as the README's "some fish". "Better than most" compares rivers and is not a rating word. The newer report replaces the Dec 5 Good.
   - Cowlitz River: hatchery counts, "Creel checks found no catch among 25 bank anglers and 2 boats", and a few winter steelhead. No coho catch read; counts give no rating.
   - Lewis River: "Coho fishing is mostly over and the river is transitioning to a steelhead fishery. The latest creel check found no catch." A season note and a count, no rating word. No rating.
   - Washougal River: steelhead only. No rating.
   - Klickitat, Wind, Drano: not mentioned.
2. **The Confluence Fly Shop, "Fly Fishing Report: December 2026"** (dated Dec 10 on the shop's index), https://theconfluenceflyshop.com/blogs/fishing-reports/fly-fishing-report-december-2026. "The Skagit, Sauk and Stillaguamish Rivers are open through the end of January ... We've been running into a mix of late coho and chum here and there ... salmon retention is closed on all but the mainstem Nooksack at this time." **Not carried**: the sheet's Skagit row says WDFW lists no salmon season from Nov 16 to June 30 (`2026-11-16-river-rules.md`, re-read Dec 11).
3. **The Avid Angler**, https://avidangler.com/fishing-reports, 12/10/2026 entries: Skagit "open for Game Fish" (trout and bull trout); Skykomish winter steelhead. No salmon catch read. The newest Stillaguamish entry (11/6) says targeting salmon is prohibited.
4. **Also read, no rating**: The Guide's Forecast free issue of Dec 12 (Oregon rivers only); member-issue teasers of Dec 3, 10 and 17 (no river named for coho); Northwest Sportsman "SW WA Fishing Report (12-14-26)" (WDFW creel counts); Pacific Fly Fishers (newest post Oct 7); searches for Klickitat, Drano, Wind, Washougal, Cowlitz, Lewis and the Puget rivers returned no other named, dated catch read.

## The removed line

The Lower Columbia Chinook entry read "The mainstem is closed for Chinook retention. Plenty are still caught and released.", with `asOf: null` and no source. An undated entry never lapses, so it coloured the Chinook view indefinitely, and from Jan 1 the pamphlet allows hatchery Chinook below the I-5 Bridge (`river-rules.js`). The river now shows no report for Chinook.

## Resolved from the last pass

The Dec 5 issue said the Columbia was open for coho "through December 3". The Dec 19 issue says December 31, which matches the rules on the map.

## Next pass

- **On or about Jan 1:** from that day Lower Columbia coho must be released (`river-rules.js`), and the Dec 19 Slow keeps colouring the pin, not marked release only, until Jan 9. Drop it or mark it then.
- Winter steelhead is what the current reports cover. The map rates salmon only, so most rivers are likely to stay gray until spring Chinook.
