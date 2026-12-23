# Spotlight card: named sections and a wider card

Status: Daniel chose A on 2026-12-23.

From the 2026-12-23 card critique: 9 to 15 unnamed pages, and a narrow
fixed-width card.

## Sections

The pages and their order stay as they are. Each gets one of four names; a card
shows only the names it has pages for.

| Name | Pages | Area | River | Lake | Pin |
|------|-------|------|-------|------|-----|
| Fishing | what's biting, one per species | yes | yes | yes | yes |
| Spot | protected area, access, directions, lake facts | no | no | yes | yes |
| Conditions | flow; daylight, tides, buoy, weather | yes | yes | no | yes |
| Rules | colour key, rules and sources | yes | yes | yes | yes |

## Section style (A chosen)

- A, recommended: a row of section names under the header. A tap jumps to that
  section; arrows and swipe still turn every page; the dots count only the
  current section. Costs one row of page height.
- B: names only. The dots become "Conditions 2 of 4". No jumping.
- C: each section is one scrolling page, no arrows. Reverses the spec rule that
  the card never scrolls.

## Width

The card takes the screen width less the existing 8 pt margins, capped at
400 pt, replacing the fixed 270 pt (`SelectionCard.width`). Accessibility text
sizes already use the full width.

## Changes (for A)

1. `CardContent.swift`: a section for each `CardPage`. Unit test in
   `CardContentTests`: every card's pages group into contiguous sections.
2. `SelectionCard.swift`: the section row, per-section dots, the new width.
   Raise the 330 pt height floor in `FishingMapView.swift` by the row's height
   if the Apple Weather mark drops out of view.
   Tapping Rules opens the rules text, not the colour key before it.
3. UI tests: the spoken page label stays "Page x of N" for the whole card, so
   the existing tests hold. Add one test that a tap on "Rules" lands in the
   rules section.
4. Amend the 2026-12-13 spec (anatomy, width).

The shield button stays on every page.

Result: at the largest non-accessibility text size the mark did drop out, so the
card grows 44 pt above the default text size only.

## Checks

- Unit and UI tests pass.
- Screenshots of area, river, lake and pin cards: light, dark, largest text.
- Smallest simulator (iPhone 17e): Apple Weather mark and Apple's "Legal" link
  visible. The mark itself only renders on a real phone.

## Not in this change

The shield icon reading as a warning, "Good" pin over a "Prime" row, the
tapped-spot label covering the area tag, badge grouping at large text.
