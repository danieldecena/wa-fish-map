# Map language

The map is the product. These are the rules that keep it readable at a glance,
all of them enforced somewhere in `WAFishMap/Map/` or `FishingMapView.swift`.

## A pin says three things at once

**Colour** is the rating for the picked month and species. **Glyph** is the kind
of spot: a boat for a launch, an angler for a shore site, a fish for a pier.
**Treatment** is the season's legal state.

| State | Balloon | Glyph | Why |
| --- | --- | --- | --- |
| Open, rated | rating colour | white on Prime and Slow, black on Good and Fair | The normal case. Ink is whichever clears 3:1, white first. |
| Season may be closed | rating colour | as above | A small `exclamationmark.circle.fill` badge sits at the balloon's top right. A shape, so colour still does one job. |
| Closed | rating colour at `pin-closed` | as above | Faded, still tappable — the details stay one tap away. |
| No season data | `rating-unrated` | white | A real state, not a failure. |

## Clusters carry the signal, not just the count

A cluster takes the colour of its **best-rated member**, so a dense area still
reads as worth going to instead of collapsing to one flat red. It draws a fixed
step larger than a single pin — `marker-cluster` against `marker-pin` — so a
count never reads as one spot.

A cluster carries the closure badge only when *every* member carrying its
colour does. One unflagged member at that rating is a spot worth going to. The
badge is a subview, not the glyph, because a cluster's glyph is its count.

Marine-area labels ("MA 9") sit outside the site cluster group on purpose — a
label must never merge into a site badge.

## Markers stay smaller than the labels they sit beside

`MKMarkerAnnotationView` at its own size is too big for this map: at regional
zoom the balloons covered the place names a person navigates by, and the screen
read as a map of pins rather than a map with pins on it. Both marker classes
draw scaled down — `marker-pin`, and `marker-cluster` a step above it — as a
transform, since the class exposes no size. Apply it in both `layoutSubviews`
and `prepareForDisplay`; a dequeued view is not always laid out again before
MapKit shows it, and `layoutSubviews` alone leaves reused markers at full size
on screen.

Scaling happens about the view's centre, which walks the balloon's tip off its
coordinate. Translate by half the height change to put it back — the term is
negative when shrinking, positive when growing, so one helper serves both.

## The legend follows what is drawn, not what is toggled

Zoomed out, the heat overlay is forced on. A rating legend over a heat map lies,
so the chrome swaps to `HeatLegend` whenever the overlay is actually drawing.

The heat key uses four discrete swatches, one per band, because that is exactly
what the map draws. A continuous gradient promised a precision the banded fills
do not have.

## Chrome floats

Control bars sit on a `radius-chrome` card (Liquid Glass on iOS 26,
`ultraThinMaterial` before it, solid under Increase Contrast) so they float
over the map instead of spanning edge to edge. The app is iPhone only.

**A selection dims the map, not the thing selected.** Tapping an area, river,
lake or pin darkens everything else, draws a white outline round it and fits the
camera above a small docked card. The top bar leaves while the card is open.

**The card turns pages; it does not scroll.** One page at a time, at one size,
so the arrows never move. Text too large for the page scrolls inside it rather
than being clipped. A pin tapped inside a lit area gets a small label beside it,
and the card switches to that spot with a way back.

## The line the map must not cross

Overlays are geography, not the rulebook. Every card has a WDFW shield button on
every page and ends on a Rules and sources page: the WDFW link, the guidance
disclaimer and *"Not for navigation or safety decisions."* No colour,
badge or ranking in this system is permitted to imply a season is open.
