# River rules re-read for all nine report waters, 2026-12-11

Follow-up to `2026-11-14-river-rules.md`, `2026-11-16-river-rules.md` and `2026-11-17-river-rules.md`. Most rows in `Artifacts/salmon-rivers/rules/river-rules.json` ended on 2026-12-31, so on Jan 1 the sheets would have gone nearly blank. This pass read every water's pamphlet page and WDFW's emergency list on 2026-12-11 and added the rules that apply from Jan 1, 2027. Rule rows were quoted verbatim from the page text (a plain HTTP fetch converted to text, not a model summary). Every pamphlet page is still marked "Last Updated: October 5, 2026".

## Scope of this pass

- Carried: every salmon rule in force on some day from Jan 1 to Mar 31, 2027, plus the standing rules (closed waters, endorsement, night closures, gear) that were already on the sheets.
- `through` never runs past 2027-06-30. The pamphlet says: "This pamphlet is effective **July 1, 2026 through June 30, 2027**" (`https://www.eregulations.com/assets/docs/resources/WA/26WAFW_LR.pdf`, cover page). Rows whose pamphlet dates run past June 30 (the Jan 1 to July 31 rows on the Cowlitz and Kalama) keep the pamphlet's wording but end on June 30, when a new pamphlet takes over.
- Standing rows that ended 2026-12-31 only as a re-read date now run to 2027-06-30.
- Not carried: rules that begin Apr 1 or later (Klickitat spring season, Lower Columbia Apr 1 closure, Drano Wednesday closure, Wind anti-snagging from May 1, Lewis night closure from Apr 1). They are for the next pass, due before Mar 15, when the first new rows end.

## Emergency rules

`https://wdfw.wa.gov/fishing/regulations/emergency-rules`, fetched 2026-12-11 (a plain fetch returned 403 from the site's cache; read through Firecrawl, status 200). December entries: Marine Areas 9 and 12 shellfish beaches, razor clam digs Dec 5 to 11. November entries: Chehalis basin rivers, Nooksack chum, Salmon River and Upper Quinault and Hoh steelhead, Hanford Reach steelhead, Calawah and Bogachiel, Naselle and Willapa, Lower Columbia River steelhead fishery update, Upper Green closure rescinded. None names the Cowlitz, Lewis, Kalama, Washougal, Wind, Klickitat, Drano Lake or the Skagit. The Skagit and Cascade Nov 1 to 15 notice and the Marine Area 12 salmon notice have left the list.

"Lower Columbia River steelhead fishery update" (Nov 13), re-read: "**Action:** Closes angling for and retention of steelhead. **Species affected:** Steelhead. **Effective date:** Jan. 1– March 31, 2027. **Location:** Columbia River from The Dalles Dam to Highway 730". Upstream of the map's Tongue Point to Bonneville reach, steelhead only. No row changes.

## Cowlitz River

Source: Columbia Basin Rivers Special Rules: A-C, `https://www.eregulations.com/washington/fishing/columbia-basin-rivers-special-rules-a-c`, "COWLITZ RIVER - COWLITZ/LEWIS CO.". Every stretch from the mouth to 400 ft below the barrier dam:

- Salmon, "Jan. 1-July 31 | Min. size 12”. Daily limit 6 including no more than 2 adults. Release all salmon other than hatchery Chinook and hatchery coho."
- Mill Creek to the barrier dam, All species: "Fishing from any floating device prohibited." (no dates, so all year). "Apr. 1-Nov. 30 | Night closure. Anti-snagging rule." Ended; begins again Apr 1.
- Closed waters 400 ft below the barrier dam to the hatchery intake; endorsement. Unchanged.

Carried: an "All salmon" row, "Jan 1 to July 31: 6 salmon a day (12 in or longer), no more than 2 adults. Only hatchery Chinook and hatchery coho, which have a clipped adipose fin, may be kept." (through June 30). The floating-device rule is now its own row to June 30. The Mill Creek row that ended Nov 30 is removed (the builder refuses a row that ended before its `checked` date).

## Lower Columbia, Tongue Point line to Bonneville Dam

Source: Columbia Basin Rivers Special Rules: Columbia River, `https://www.eregulations.com/washington/fishing/columbia-basin-rivers-special-rules-columbia-river`.

Tongue Point line to the west end of Puget Island, Puget Island to the Longview Bridge, Longview Bridge to the Warrior Rock line, Warrior Rock line to the I-5 Bridge (all four identical), salmon and hatchery steelhead:

- "Jan. 1-Last Day of Feb. | Salmon min. size 12”. Daily limit 6 including no more than 2 adult salmon or 2 hatchery steelhead or 1 of each. Release all salmon other than hatchery Chinook."
- "Mar. 1-Mar. 31 | Salmon min. size 12”. Daily limit 6 including no more than 1 adult salmon and 1 hatchery steelhead or 2 hatchery steelhead. Release all salmon other than hatchery Chinook."
- "Apr. 1-May 15 | Closed." Not carried (after Mar 31).

I-5 Bridge to the Fir Point line, Fir Point line to Beacon Rock, Beacon Rock to the Hamilton Island line, Hamilton Island line to the Bonneville powerhouse reach, the Tanner Creek mouth area and the reach to 600 ft below the fish ladder: "Jan. 1-Mar. 31 | Daily limit 2. Release all salmon."

Sand Island (near Rooster Rock), the channel between the island and the Oregon shore: "Jan. 1-Apr. 30 | CLOSED WATERS."

All reaches: "Night closure and barbless hooks required (salmon, steelhead, and sturgeon only)" and the endorsement, all year. Closed waters inside the south navigation lock and from 600 ft below the fish ladder to the dam, all year.

Carried: Tongue Point line to the I-5 Bridge, two Chinook rows (Jan 1 to Feb 28; Mar 1 to 31) and a Coho release row (Jan 1 to Mar 31); I-5 Bridge to Bonneville Dam, Coho and Chinook release rows "Jan 1 to Mar 31: release all salmon. Hatchery steelhead only, 2 a day."; the Sand Island closure to Apr 30. Night closure and barbless, the dam closures and the endorsement now run to June 30. The Nov 1 to Dec 31 rows stay to Dec 31.

## Lewis River (North Fork)

Source: Columbia Basin Rivers Special Rules: L-N, `https://www.eregulations.com/washington/fishing/columbia-basin-rivers-special-rules-l-n`, "LEWIS RIVER - CLARK/COWLITZ/SKAMANIA CO.". Mouth to the East Fork, East Fork to Johnson Creek, Johnson Creek to Colvin Creek, Colvin Creek to the power lines below Merwin Dam, salmon: "Jan. 1-Apr. 30 | Min. size 12”. Daily limit 6 including no more than 1 adult. Release all salmon other than hatchery Chinook."

Carried: Chinook row "Jan 1 to Apr 30: 6 salmon a day (12 in or longer), no more than 1 of them an adult. Only hatchery Chinook may be kept." and Coho release row, both mouth to the power lines below Merwin Dam, through Apr 30. Closed waters and endorsement to June 30. The Johnson Creek to Colvin Creek night closure row (ended Nov 30) is removed; "Apr. 1-Apr. 30 | Anti-snagging rule. Night closure." begins after this pass's window.

Seen, not carried: Colvin Creek to the power lines, "Dec. 16-Dec. 31 | Min. size 12”. Daily limit 6. Up to 3 adults including no more than 1 Chinook may be retained. Release all salmon other than Chinook and hatchery coho." The map's Oct 1 to Dec 31 rows stop at Colvin Creek; this 16-day reach above it was out of scope for a Jan 1 pass.

## Wind River

Source: Columbia Basin Rivers Special Rules: T-Z, `https://www.eregulations.com/washington/fishing/columbia-basin-rivers-special-rules-t-z`, "WIND RIVER - SKAMANIA CO.":

- Mouth to Hwy 14 Bridge: "Nov. 1-Mar. 15 | Daily limit 3 hatchery steelhead. Release all salmon." Already on the map.
- Hwy 14 Bridge to 400 ft below the Shipherd Falls ladder: "Nov. 1-Mar. 15 | Min. size 20”. Daily limit 3 hatchery steelhead. Release all salmon." Already on the map.
- Both stretches: "Mar. 16-June 30 | Min. size 12”. Daily limit 6 including no more than 2 adult salmon or 2 hatchery steelhead or 1 of each. Release wild Chinook and wild coho." and "Mar. 16-June 30 | Night closure." (below Hwy 14 the night-closure row also carries vessel and two-pole rules, not carried).

Carried: an "All salmon" row "Mar 16 to June 30: 6 salmon a day, with no more than 2 adult salmon or 2 hatchery steelhead, or 1 of each (salmon 12 in or longer). Only hatchery Chinook and hatchery coho may be kept." and "Night closure Mar 16 to June 30." Closed waters at the ladder and the endorsement to June 30.

## Klickitat River

Source: Columbia Basin Rivers Special Rules: D-K, `https://www.eregulations.com/washington/fishing/columbia-basin-rivers-special-rules-d-k`, "KLICKITAT RIVER - KLICKITAT/YAKIMA CO.", mouth to Fisher Hill Bridge: "Aug. 1-Jan. 31 | Min. size 12”. Daily limit 6 including no more than 2 adults." and "Aug. 1-Jan. 31 | Night closure. Anti-snagging rule." Both already on the map to Jan 31. The next salmon row is "Apr. 1-Fri. before Memorial Day", after this pass's window (and its text carries a days-of-week rule that would need rewording to keep the page from saying "open").

Carried: nothing new. Closed waters (Fisher Hill Bridge to 400 ft above the Lyle Falls fishway) and the endorsement to June 30. From Feb 1 the sheet shows only those two rows until the next pass.

## Drano Lake

Source: Westside Lakes Special Rules: A-E, `https://www.eregulations.com/washington/fishing/westside-lakes-special-rules-a-e`, "DRANO LAKE - SKAMANIA CO.":

- Salmon and hatchery steelhead, "Jan. 1-Mar. 15 | Daily limit 2 hatchery steelhead. Release all salmon."
- "Mar. 16-June 30 | Min. size 12". Daily limit 2 hatchery steelhead or 2 salmon, or 1 of each. Release all salmon other than hatchery Chinook."
- "Mar. 16-Oct. 31 | Night closure."
- Not carried: "2nd Wed. in Apr.-June 30 | CLOSED Wednesdays" (after the window); two-pole and vessel rules (not salmon limits).

Carried: "Jan 1 to Mar 15: release all salmon. Hatchery steelhead only, 2 a day." (release); a Chinook row and a Coho release row for Mar 16 to June 30; "Night closure Mar 16 to Oct 31." (through June 30). Endorsement to June 30.

## Kalama River

Source: Columbia Basin Rivers Special Rules: D-K, "KALAMA RIVER - COWLITZ CO.". Every stretch from the mouth to 1,400 ft below the Kalama Falls fishway: "Jan. 1-July 31 | Min. size 12”. Daily limit 6 including no more than 2 adults. Release all salmon other than hatchery Chinook and hatchery coho." The rack closure ("CLOSED WATERS - from Modrow Bridge downstream to a set of markers approx. 1000’ below the temporary rack, while rack is installed") has no dates.

Carried: an "All salmon" row for Jan 1 to July 31 (through June 30). Closed waters at the fishway, the rack closure and the endorsement to June 30.

## Skagit River

Source: Puget Sound & Coastal Rivers Special Rules: S-Z, `https://www.eregulations.com/washington/fishing/puget-sound-coastal-rivers-special-rules-s-z`, "SKAGIT RIVER - SKAGIT/WHATCOM CO.". The salmon rows from the mouth to the Marblemount Bridge are Aug 16 to Sept 30, Oct 1 to 31, July 1 to 31, Sept 1 to 30, Sept 16 to 30 and July 1 to 15 / Sept 16 to Oct 31 by reach. None runs past Oct 31 and none begins before July 1. The Nov 1 to Jan 31 rows are Dolly Varden and bull trout. No Skagit entry is on the emergency list.

Carried: the one row now reads "WDFW lists no salmon season here from Nov 16 to June 30, in the pamphlet or in its emergency rules. Check WDFW before you fish." through June 30. It states the absence found in both sources, as the Nov 16 row did.

## Washougal River

Source: Columbia Basin Rivers Special Rules: T-Z, "WASHOUGAL RIVER - CLARK CO.". Mouth to the County Line ramp and County Line to the Salmon Falls bridge: salmon "Aug. 1-Dec. 31" only; "Mar. 16-Apr. 15 | Closed." for all game fish. Mouth to County Line, All species: "Night closure." (no dates, so all year). Both stretches: "Year-round | CLOSED WATERS - from 1,000’ (or posted markers) below to 200’ above the temporary weir when the weir is installed in the river." Salmon Falls bridge upstream: closed waters. No Washougal entry on the emergency list.

Carried: "WDFW lists no salmon season here from Jan 1 to June 30, in the pamphlet or in its emergency rules. Check WDFW before you fish." (the Skagit precedent). The night-closure row is reworded to "Night closure all year." for the mouth to the County Line ramp; its "Anti-snagging rule through Oct 31" clause had ended and is dropped. Weir closure, Salmon Falls closure and endorsement to June 30.

## Result

`checked` is 2026-12-11 for all nine waters. `scripts/build_river_rules.py --check` passed, then rebuilt `river-rules.js`. On 2027-01-02 every sheet has at least one salmon rule beyond the standing rows (spot-checked in a browser at `?today=2027-01-02`).

Tests changed: `test/river-rules.test.js` emptied Drano and the Skagit on 2027-01-01 or 2027-02-01; both now empty on 2027-07-01, after the pamphlet. A new test fails if any water has only standing rows on Jan 2 or a row outlasts June 30, 2027 (seen failing on the old data). `check-week.mjs` expected the Cowlitz sheet to read "Checked Oct 29" and to have no Rules section on 2027-02-01; it now reads "Checked Dec 11" and empties on 2027-07-01.

## Not confirmed

- The pamphlet pages are dated Oct 5; a rule WDFW published since and not on the emergency list would not show here.
- The Cowlitz and Kalama "Jan 1 to July 31" rows end on June 30 with the pamphlet; the 2027-28 pamphlet may differ.
- Re-read before Mar 15, 2027, when the Wind and Drano winter rows end; add the Apr 1 rules then.
