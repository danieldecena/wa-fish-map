# WA Fish Map — Spotlight selection and the tooltip card

Design spec, 2026-12-13. Status: **draft for Daniel's review. No code written.**

Scope is the iOS app. Mockups: https://claude.ai/artifact/TX9yFjB44B9ATXs5T6viP8
(six frames: area dark, river, single pin, pin inside a lit area, area light,
card pages). The mockups were not rendered and checked by Claude; Daniel's
review is the check.

References: the Washington Fishing Map page
(https://claude.ai/artifact/9oA145toRsmFcDYurdJbey, version `1797004549-c19e`,
Marine Area 9 selected), and Daniel's screenshots of TestFlight build 1.0 (10)
on 2026-12-13: the dark map and the Redondo Pier sheet.

Written without the repo linked. Statements about the app's code come from
the STATUS.md snapshot of 2026-10-20. Before planning, read CLAUDE.md,
STATUS.md and TASKS.md in the repo and check the MapKit notes below against
the real map code. This file lives in the Claude project only until it is
committed on a branch.

## Why

On the page, tapping Marine Area 9 dims the whole map and leaves the area lit
with a crisp outline. The place appears to float and the sites inside it are
promoted. Selection is shown by the map going quiet, not by added chrome.
Daniel wants the app to select things the same way.

He does **not** want a bottom panel. The page's panel and the app's sheets
(build 10's Redondo Pier sheet fills the screen) cover too much of the map,
read as a heavy slab, carry too much text, and do not lead with what he
wants to know.

## Decisions (Daniel, 2026-12-13)

1. The spotlight applies to **everything selectable**: marine areas, rivers,
   lakes and single pins.
2. Tapping a pin inside a lit area **keeps the area lit**. The card swaps to
   the site and offers a way back.
3. **No bottom panel.** Details show in a miniature floating card, like a
   tooltip, with **pages reached by arrows**.
4. **No footer line on the card.**
5. The spotlight **outline is white**, on a dark casing. Not the accent: the
   app's accent is orange in dark appearance, which is also the Good rating.
6. The arrows walk through **one species per page**.
7. Species pages show the ribbon, best time and bait. The **note line is left
   off the card** to keep it near a quarter of the screen.
8. While a card is open it **replaces the bottom card** (status line, Rivers,
   Heat, legend).

## The rule

One selection at a time. Selecting anything does five things, always in the
same way:

1. Dims the map.
2. Keeps the selection's shape lit, with the white outline.
3. Promotes its members (the sites that belong to it).
4. Fits the camera so the shape sits above the card.
5. Shows the tooltip card in place of the bottom card.

Dismissing (the card's close button, or a tap on empty map) undoes all five
and brings the bottom card back.

## Lit shape and members, by type

| Selected | Lit shape | Members |
| --- | --- | --- |
| Marine area | The area polygon, cut out of the dim. White outline on a dark casing. | Sites the model already matches to the area (containment, else nearest edge within 150 m). |
| Lake | The lake polygon, same treatment. If the app has no polygon for a lake, a clear circle that encloses its ramps. | The lake's sites from the curated `waterbodySites` list. |
| River | The river line, redrawn above the dim in white on a dark casing. No hole. | Launches and piers within 150 m of the line (`River.nearest`). |
| Pin | The pin, drawn above the dim with a white selection ring, inside a small clear circle. | Itself. |

White is not a rating colour and not the accent, so a selection can never be
read as a rating.

## What the dim does to everything else

- Basemap, labels, river lines, area fills and the heat overlay all sit under
  the dim.
- Non-member pins and clusters drop to about one third strength and lose
  their labels. They stay tappable: tapping one switches the selection.
- No non-member label is drawn inside the lit shape.
- Notices and hints unrelated to the selection are hidden while a card is open.
- Dim strength: the mockups use black at 58 percent in dark and 40 percent in
  light. The app's dark map is tinted and busy, so the dim has to be strong.
  Tune on device.

## Member labels

Members show their names. Labels never overlap: when two collide, the better
rated site keeps its label, then the one nearer the centre of the view. A
site that loses keeps its marker and is still tappable.

## The tooltip card

A miniature glass card (the design system's GlassCard) that floats inset at
the bottom of the map, in the bottom card's place. It replaces the detail
sheet for every selection type.

**Size and behaviour**

- Inset 8 pt from the screen edges, above the bottom safe area. About a
  quarter of the screen tall at default text size.
- It never scrolls and never expands into a sheet. Content that does not fit
  goes on another page.
- The map stays fully interactive around it.

**Anatomy**

- Header: name, one line under it (for example "Admiralty Inlet · 6 piers,
  1 shore site"), a WDFW shield button, close button. The shield takes the
  app's accent, which changes with appearance.
- Page area: one page of content.
- Pager: previous and next arrows, each a 44 pt target, with dots between
  them. Swiping the page area also turns the page. Arrows wrap.
- No footer. The shield button is the only standing guidance element: it is
  on every page and jumps to the Rules and sources page.

**Pages** (a page is omitted when it has nothing to show)

1. **At a glance.** "What's biting" as a short list: one row per species in
   season, RatingBadge then name. For an area with one species in season,
   that row plus how many others are not in season this month. For a river
   with a gauge: flow against normal as the existing range strip.
2. **One page per species.** RatingBadge, name, typical size where known,
   the app's own 12-month ribbon (rating-coloured, starting at the current
   month, "?" on season-varies months), month initials under it in place of
   "Now (D) through N next year", best time, bait. No note line.
3. **Conditions.** Marine: tide curve with a "now" line and the next high and
   low. River: flow and water temperature, each with its timestamp. Site:
   daylight, and wind and rain with the Apple Weather mark and legal link
   exactly as they ship today.
4. **Rules and sources.** "Verify seasons and limits at WDFW", the guidance
   text, the guidance-updated date, Directions in Maps for a site. Always
   present, always last.

**Pin inside a lit area.** The card swaps to the site. A back arrow in the
header returns to the area's card. The area stays lit and the pin takes the
selection ring. Close dismisses everything.

## Feel

Timings are the Motion tokens the page already uses.

- **Select:** light selection haptic. Dim fades in over 240 ms (`dur-layer`,
  ease-out). The bottom card cross-fades to the tooltip card over 200 ms
  (`dur-base`). Selection ring pops in 160 ms (`dur-pop`).
- **Camera:** eases over 400 ms (`dur-camera`, ease-in-out) to fit the lit
  shape in the map region above the card, with 24 pt padding. If the shape
  is already fully visible there, the camera does not move. A pin never
  zooms the map in further than it already is.
- **Page turn:** content slides one card width over 200 ms; the header and
  pager stay still.
- **Switch selection:** the card stays in place and its content cross-fades;
  the dim does not flash off and on.
- **Dismiss:** card and dim fade out over 200 ms, the bottom card returns.
  No haptic. The camera stays.
- **Reduce Motion:** the camera jumps instead of easing; pages and the card
  cross-fade.
- **Increase Contrast:** thicker outline, stronger dim, opaque card.

## Rules that bind

- Guidance, not regulation. With the footer removed, the project rule "keep
  the WDFW link and disclaimer" is met by the header shield button on every
  page plus the Rules and sources page, which every card has. **This is a
  weaker form than today's sheets,** where "Before you go" is part of every
  sheet. Three things follow: the App Review notes sentence "Every detail
  sheet shows a disclaimer and links to WDFW" must be reworded, the UI test
  that asserts the disclaimer on every sheet must be rewritten, and the
  design system's map-language rule ("Every detail sheet ends with Before you
  go") and its "bottom sheet on iPhone" line must be updated. If the shield
  button is also removed, CLAUDE.md's rule itself has to change first.
- A rating is always also written as a word. Colour alone is never enough.
- Ratings are seasonal timing, never a claim that a fishery is open.
- Note scope holds: area, county, statewide and waterbody notes appear only
  at their own tier.
- River flow cannot reach Prime.
- WeatherKit attribution (App Review guideline 5.2.5): the Apple Weather mark
  and the legal link show beside the forecast in every state, as fixed in
  build 10. Moving the forecast onto a card page must not hide either one,
  and the review recording has to be reshot.
- Hiding the bottom card hides the legend while a card is open. Every rating
  on the card is written as a word, so the legend is not needed to read it.

## Seen in build 10, outside this spec

- Blurred "Weather" and "Other data sources" text shows through the header
  behind the "Redondo Pier" title. The docs record a fix for this kind of
  bleed-through in September; check whether it regressed.

## Accessibility

- VoiceOver announces the selection and its size ("Marine Area 9 selected,
  7 sites"). The card reads as one group; the pager is an adjustable element
  that says "Page 2 of 6". The shield button is labelled "WDFW rules and
  guidance".
- The lit state is carried by the outline as well as by brightness. Outline
  contrast at least 3:1 against the dimmed map in both appearances.
- Dynamic Type through AX5 with system text styles. Larger sizes make the
  card taller, up to one third of the screen, then reduce rows per page and
  add pages. Type is never shrunk to fit.
- All targets 44 pt.
- The light-appearance accent on the card must clear 4.5:1 as text; the
  mockup uses a darker blue than the system tint for that reason.

## MapKit approach (to verify against the code)

- **Dim with a hole:** one polygon overlay covering the state and beyond,
  with the selected shape as its interior polygon. The app already draws
  marine areas with holes and caches ring groups, so the geometry exists.
- **River:** the same dim with no hole, and the selected line added as its
  own overlay above it.
- **Pins:** member and non-member strength set on the annotation views.
- **Card:** a SwiftUI view layered over the map, not a system sheet, so the
  map keeps taking touches without any sheet configuration.
- Unknown until the repo is read: whether marine areas are tappable today,
  whether lake polygons are bundled, how the muted basemap interacts with an
  extra dim, and how the iPad inspector should relate to the card.

## Testing

- A pure selection model (given a selection, return the lit shape, the
  members and the dimmed set), unit-tested without a map.
- A pure pager model (given content and a text size, return the pages),
  unit-tested: nothing is dropped except the note line, no page overflows,
  empty pages are omitted, and Rules and sources is always last.
- A UI test through the existing `-uiTesting` preselect seam for each type,
  asserting the shield button on every page and the guidance text and WDFW
  link on the rules page.
- The existing WeatherKit device test, updated to find the mark on its page.
- Outline contrast added to the colour-blindness and contrast gate.
- The Reduce Motion path observed on screen.

## Not in this spec

- New data in the app: recent reports, WDFW notices per river, seasons,
  spawning. Later sub-project; each needs a way to update without an App
  Store release.
- Creel count bars and folded sources from the page.
- Fixes to the page itself: ghost labels inside the lit area, the Port Hudson
  Jetty and Fort Worden label collision, heat staying loud under the dim, the
  unrelated "Dashed pins" notice during a selection, and replacing the page's
  own bottom panel with this card. Separate PR.

## Open items

- Daniel's review of the six mockup frames.
- Where the species note goes now that it is off the card (dropped, or behind
  a tap on the species page).
- A river sheet and a Heat-on screenshot from build 10.
- Lake polygons: bundled or not.

## Order of work

1. Daniel approves the mockups and this spec.
2. With the Mac linked: read the repo, run the app in the simulator, correct
   the MapKit section, write the implementation plan, then a branch and a PR
   into main. Daniel merges.
