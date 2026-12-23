#!/usr/bin/env python3
"""Write Artifacts/salmon-rivers/lake-outlines.js: the lake outlines the map's water
focus draws and fits.

    build_lake_outlines.py --gpkg PATH  read NHD waterbodies for lakes not yet cached
    build_lake_outlines.py              build from .cache/nhd alone

PATH is the unzipped statewide NHD GeoPackage (about 2 GB zipped, 4.5 GB unzipped):
https://prd-tnm.s3.amazonaws.com/StagedProducts/Hydrography/NHD/State/GPKG/NHD_H_Washington_State_GPKG.zip
The USGS query service was tried first and timed out. The polygons this needs are
cached, so the download can be deleted after one run.

Which lakes: the ones a launch, shore site or pier on the page sits on, by the app's
own rule (Lake.match): exactly one WDFW lake within reach, and a site named for a
lake must name that one. A site on a river or in a marine area is left alone.

Outlines: USGS National Hydrography Dataset, large scale waterbodies (public domain).
WDFW publishes lakes as points only. A polygon is taken when it holds or nearly
touches WDFW's point and either shares the lake's name or is close to its size;
otherwise the lake gets no outline and is listed in the report, never guessed.
"""

import argparse
import json
import re
import sqlite3
import struct
import sys
from math import cos, hypot, pi, radians, sqrt

from build_marine_areas import (
    PAGE,
    ROOT,
    extent,
    projection,
    ring_area,
    rings_of,
    seg_dist,
    simplify_ring,
)

CACHE = ROOT / ".cache" / "nhd"
LAKES = ROOT / "WAFishMap" / "Resources" / "lakes.json"
OUT = PAGE / "lake-outlines.js"

REACH_FACTOR = 1.5  # Lake.swift
REACH_PADDING_M = 400.0  # Lake.swift
SEARCH_M = 100  # how far WDFW's point may sit outside the polygon
AREA_RATIO = (
    2.0  # a polygon with another name must be within this factor of WDFW's acres
)
MAX_BYTES = 260_000
IGNORED = {
    "lake",
    "lakes",
    "pond",
    "ponds",
    "reservoir",
    "the",
    "upper",
    "lower",
    "north",
    "south",
    "east",
    "west",
    "of",
}
QUALIFIERS = {"upper", "lower", "north", "south", "east", "west"}


# ---- the app's rule (Lake.swift) -------------------------------------------


def meters(lat1, lon1, lat2, lon2):
    k = 111_320.0
    return hypot((lat2 - lat1) * k, (lon2 - lon1) * k * cos(radians(lat1)))


def words(name):
    s = name.lower().replace("’", "'").replace("'s", "").replace("saint", "st")
    return [w for w in re.split(r"[^\w]|_", s) if w]


def tokens(name):
    return [w for w in words(name) if w not in IGNORED]


def within_one_edit(a, b):
    if abs(len(a) - len(b)) > 1:
        return False
    if len(a) > len(b):
        a, b = b, a
    i = 0
    while i < len(a) and a[i] == b[i]:
        i += 1
    return a[i + (len(a) == len(b)) :] == b[i + 1 :]


def names_agree(facility, lake):
    if not re.search(r"\b(lake|lakes|pond|ponds|reservoir)\b", facility, re.IGNORECASE):
        return True
    if set(words(facility)) & QUALIFIERS != set(words(lake)) & QUALIFIERS:
        return False
    a, b = tokens(facility), tokens(lake)
    if not a or not b:
        return words(facility) == words(lake)
    return any(
        x == y or (len(x) >= 3 and len(y) >= 3 and within_one_edit(x, y))
        for x in a
        for y in b
    )


def match(site, lakes):
    reach = []
    for lake in lakes:
        acres = lake.get("acres")
        if not acres or acres <= 0:
            continue
        radius = sqrt(acres * 4046.86 / pi)
        d = meters(site["lat"], site["lon"], lake["latitude"], lake["longitude"])
        if d <= REACH_FACTOR * radius + REACH_PADDING_M:
            reach.append(lake)
    if len(reach) != 1 or not names_agree(site["name"], reach[0]["name"]):
        return None
    return reach[0]


# ---- inputs ----------------------------------------------------------------


def read_json(name, pattern):
    """The JSON value a generated page file holds at `pattern`."""
    m = re.search(pattern, (PAGE / name).read_text())
    if not m:
        sys.exit(f"could not read {pattern} from {name}")
    return json.loads(m.group(1))


def page_sites():
    """Typical season sites that sit on no river and in no marine area."""
    sites = read_json("typical.js", r'"sites":(\[.*?\}\])')
    on_river = read_json("rivers-tap.js", r'"siteRiver":(\{.*?\})')
    return [s for s in sites if not s.get("area") and s["id"] not in on_river]


def cache_path(lake):
    return CACHE / f"{lake['latitude']:.6f}_{lake['longitude']:.6f}.json"


def wkb_polygons(blob):
    """The rings of a GeoPackage (multi)polygon as [polygon][ring][(lon, lat)]."""
    envelope = {0: 0, 1: 32, 2: 48, 3: 48, 4: 64}[(blob[3] >> 1) & 7]
    at = 8 + envelope

    def head():
        nonlocal at
        order = "<" if blob[at] else ">"
        kind, count = struct.unpack_from(order + "II", blob, at + 1)
        at += 9
        return order, kind % 1000, 2 + {0: 0, 1: 1, 2: 1, 3: 2}[kind // 1000], count

    def polygon(order, dims, rings):
        nonlocal at
        out = []
        for _ in range(rings):
            (n,) = struct.unpack_from(order + "I", blob, at)
            at += 4
            flat = struct.unpack_from(f"{order}{n * dims}d", blob, at)
            at += 8 * n * dims
            out.append(
                [
                    (round(flat[i], 5), round(flat[i + 1], 5))
                    for i in range(0, n * dims, dims)
                ]
            )
        return out

    order, kind, dims, count = head()
    if kind == 3:
        return [polygon(order, dims, count)]
    if kind != 6:
        raise ValueError(f"not a polygon: WKB type {kind}")
    polys = []
    for _ in range(count):
        order, _, dims, rings = head()
        polys.append(polygon(order, dims, rings))
    return polys


def near(polys, lat, lon, within):
    """Whether the point is inside a polygon, or within `within` metres of its edge."""
    kx = 111_320.0 * cos(radians(lat))
    for rings in polys:
        inside = False
        for ring in rings:
            px, py = (ring[-1][0] - lon) * kx, (ring[-1][1] - lat) * 111_320.0
            for x, y in ring:
                qx, qy = (x - lon) * kx, (y - lat) * 111_320.0
                if seg_dist((0.0, 0.0), (px, py), (qx, qy)) <= within:
                    return True
                if (py > 0) != (qy > 0) and px - py * (qx - px) / (qy - py) > 0:
                    inside = not inside
                px, py = qx, qy
        if inside:
            return True
    return False


def extract(db, lake):
    """Cache the waterbodies at WDFW's point, as GeoJSON features."""
    lat, lon = lake["latitude"], lake["longitude"]
    dlat = SEARCH_M / 111_320.0
    dlon = dlat / cos(radians(lat))
    rows = db.execute(
        "select w.gnis_name, w.areasqkm, w.SHAPE from rtree_NHDWaterbody_SHAPE r"
        " join NHDWaterbody w on w.OBJECTID = r.id"
        " where r.minx <= ? and r.maxx >= ? and r.miny <= ? and r.maxy >= ?",
        (lon + dlon, lon - dlon, lat + dlat, lat - dlat),
    )
    features = []
    for name, sqkm, blob in rows:
        polys = wkb_polygons(blob)
        if near(polys, lat, lon, SEARCH_M):
            features.append(
                {
                    "properties": {"gnis_name": name, "areasqkm": sqkm},
                    "geometry": {"type": "MultiPolygon", "coordinates": polys},
                }
            )
    cache_path(lake).write_text(json.dumps({"features": features}))


def choose(lake, body):
    """The one polygon that is this lake, or None."""
    fits = []
    for f in body["features"]:
        p = {k.lower(): v for k, v in f["properties"].items()}
        acres = (p.get("areasqkm") or 0) * 247.105
        if acres <= 0 or not f.get("geometry"):
            continue
        ratio = max(acres / lake["acres"], lake["acres"] / acres)
        name = p.get("gnis_name")
        named = bool(name) and names_agree(f"{lake['name']} lake", name)
        if named or ratio <= AREA_RATIO:
            fits.append((not named, ratio, f["geometry"]))
    return min(fits, key=lambda t: t[:2])[2] if fits else None


# ---- build -----------------------------------------------------------------


def num(v):
    s = f"{v:.3f}".rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


def outline(geometry, proj):
    rings = [[proj(lon, lat) for lon, lat in r] for r in rings_of(geometry)]
    if not rings:
        return None
    x0, y0, x1, y1 = extent(max(rings, key=lambda r: abs(ring_area(r))))
    size = max(x1 - x0, y1 - y0)
    # Finer for a pond than for a lake 80 km long; 1 map unit is about 1.1 km.
    tol = max(0.008, min(0.08, size / 250))
    kept = [
        simplify_ring(r, tol)
        for r in rings
        if max(extent(r)[2] - extent(r)[0], extent(r)[3] - extent(r)[1]) >= size / 25
    ]
    xs = [p[0] for r in kept for p in r]
    ys = [p[1] for r in kept for p in r]
    d = "".join("M" + " ".join(f"{num(x)} {num(y)}" for x, y in r) + "Z" for r in kept)
    return {
        "d": d,
        "bbox": [
            [float(num(min(xs))), float(num(min(ys)))],
            [float(num(max(xs))), float(num(max(ys)))],
        ],
    }


def lake_id(lake):
    return "-".join(words(f"{lake['name']} {lake['county']}"))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--gpkg", help="statewide NHD GeoPackage, for lakes not yet cached")
    args = ap.parse_args()

    lakes = json.loads(LAKES.read_text())["lakes"]
    site_lake, wanted = {}, {}
    for site in page_sites():
        lake = match(site, lakes)
        if lake:
            site_lake[site["id"]] = lake_id(lake)
            wanted[lake_id(lake)] = lake

    CACHE.mkdir(parents=True, exist_ok=True)
    if args.gpkg:
        db = sqlite3.connect(f"file:{args.gpkg}?mode=ro", uri=True)
        for lake in wanted.values():
            if not cache_path(lake).exists():
                extract(db, lake)
    missing = [i for i, l in wanted.items() if not cache_path(l).exists()]
    if missing:
        sys.exit(
            f"{len(missing)} lakes are not cached, rerun with --gpkg: {missing[:5]}"
        )

    proj = projection((PAGE / "geo.js").read_text())
    entries, dropped = {}, []
    for lid, lake in sorted(wanted.items()):
        geometry = choose(lake, json.loads(cache_path(lake).read_text()))
        shape = outline(geometry, proj) if geometry else None
        if not shape:
            dropped.append(f"{lake['name']} ({lake['county']}, {lake['acres']} acres)")
            continue
        entries[lid] = {
            "name": lake["name"],
            "county": lake["county"],
            "acres": lake["acres"],
            "species": lake.get("species") or [],
            **shape,
        }
    site_lake = {s: l for s, l in site_lake.items() if l in entries}

    data = json.dumps(
        {"lakes": entries, "siteLake": site_lake},
        ensure_ascii=False,
        separators=(",", ":"),
    )
    text = (
        "/* Generated by scripts/build_lake_outlines.py; do not edit by hand. Outlines: USGS National Hydrography Dataset.\n"
        " * Lake facts: WDFW (lakes.json). d and bbox are in the page's map units (geo.js projection). */\n"
        "(function (root, factory) {\n"
        "  if (typeof module === 'object' && module.exports) module.exports = factory();\n"
        "  else root.LAKE_OUTLINES = factory();\n"
        "})(typeof self !== 'undefined' ? self : this, function () {\n"
        "  'use strict';\n"
        f"  return {data};\n"
        "});\n"
    )
    size = len(text.encode())
    print(
        f"{len(wanted)} lakes with a site, {len(entries)} outlined, {len(site_lake)} sites, {size} bytes"
    )
    print(f"no outline ({len(dropped)}): " + "; ".join(dropped))
    if size > MAX_BYTES:
        sys.exit(f"over {MAX_BYTES} bytes: raise the tolerance")
    OUT.write_text(text)


if __name__ == "__main__":
    main()
