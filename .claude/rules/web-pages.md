---
paths:
  - "Artifacts/**"
  - "docs/design/**"
  - "scripts/figma_ds_diff.py"
  - "scripts/build_fishing_year.py"
---

## Web pages (not the app)

`Artifacts/` holds published claude.ai pages. The app never reads them, and
none of them changes what the app shows. Each folder's `artifact.json` is the
**binding**: its `url` must be passed on every republish, or a second artifact
is minted and the old link goes stale. Read the live version before publishing
(edits have been made outside the repo), and record the new version id after.

| Folder | Page | Source of truth |
|--------|------|-----------------|
| `salmon-rivers/` | Washington Fishing Map: one map (Recent reports, Typical season, Spawning) with Seasons, Spot guides and Creel counts layers; the old Week, Year, Spots and Counts paths redirect into it (2026-10-26) | its README; the Seasons layer's data is `seasons/seasons.json`, built by `scripts/build_fishing_year.py` into `seasons-data.js` |
| `salmon-catch-table/` | SW Washington Creel Table — WDFW weekly counts | `~/database/salmon-rivers/salmon.db` → its README |
| `design-system/` | WA Fish Map design system (Design System type) | `project/` + `index.html`; the type's own files are not copied |
| `one-map-layers-design/` | Washington Fishing Map: one map with layers (Design canvas, 2026-10-26): mockups for the one-map change, not the live map | `project/`; the type's own files are not copied |
| `app-store-listing/`, `interactive-preview/`, `inside-wafishmap/` | Older marketing and explainer pages, still published | `index.html` as published, captured 2026-10-20 |
| `archive/` | Retired pages, kept as last published: `fishing-year-page/` (Washington Fishing Year, now the map's Seasons layer; its `data.js` is frozen) and `three-friends-fishing-hole/` (now the map's Spot guides layer, `salmon-rivers/spots.js`) | `index.html` as published; not rebuilt |

The pages in `archive/` no longer publish: their history is in a
`published-in.json`, not an `artifact.json`, so the main map's binding is the
only owner of its url. A page that still publishes stays at
`Artifacts/<slug>/artifact.json`, one level down: `~/bin/artifact-refs.sh`
(invariants checks 28 and 29) finds bindings only there.

Every fish artifact on the account is in this table. A new one gets a folder
with its `artifact.json` and source the day it is published.

Figma mockup file for the map (one-map layers, guide-pin grouping):
<https://www.figma.com/design/K2rwx7sMdPn2m1oRbEtNcm>. It is a reference only,
never the live page.

Figma component library for the app (Infareds team, built 2026-10-27):
<https://www.figma.com/design/ribqki97SaOhwvwyOsRIj2>. Light/dark color tokens
and components (Rating Badge, Closed Badge, Site Marker, Site Cluster, Layer
Toggle, Rating Legend, Glass Card, Guidance Footer), each description naming
its Swift view and file. Values come from `DesignSystem.swift`, not the
published design system page. Inter stands in for SF Pro, and vector icon
components (`Icon/<symbol name>`) stand in for SF Symbols; Site Marker's pin
icon is a `Glyph` swap. Code Connect is unavailable on the student plans (the
add-mapping call is refused: it needs a Dev or Full seat on an Organization plan),
so the link from design to code is each variable's iOS code syntax
(`DS.Rating.prime`) and each description's Swift file and line. Drift is checked
with `scripts/figma_ds_diff.py` against `docs/design/ds-manifest.json` (refresh it
with `DesignTokenManifestTests`) and a fresh `docs/design/figma-inventory.json`;
`docs/research/2026-10-27-figma-library-drift.md` records the 2026-10-29 run.

Generated files (`typical.js`, `creel.js`, `counts.js`, `data.js`, `seasons-data.js`, `tides-data.js`, `depth-shading.js`, `geo.js`)
say so in their header. Regenerate them; never hand-edit.
