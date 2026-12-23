"""The lake matching copies Lake.swift; these cases are LakeTests.swift's."""

import json
import struct
import unittest

import build_lake_outlines as b


COW = {"name": "Cow Lake", "acres": 100.0}
SQUARE = [
    (-122.0, 47.0),
    (-121.99, 47.0),
    (-121.99, 47.01),
    (-122.0, 47.01),
    (-122.0, 47.0),
]


class NamesAgree(unittest.TestCase):
    def test_same_lake(self):
        for site, lake in [
            ("Steel Lake", "Steele Lake"),
            ("Tim Ponds", "Tims Ponds"),
            ("Lake Saint Clair", "St. Clair Lake"),
            ("Devils Lake", "Lost (Devil’s) Lake"),
            ("North Lake", "North Lake"),
            ("Pond 6-Buena", "I-82 Pond 6"),
        ]:
            self.assertTrue(b.names_agree(site, lake), (site, lake))

    def test_another_lake(self):
        for site, lake in [
            ("Lyle Lake", "Herman Lake"),
            ("Corral Lake", "Potholes Reservoir"),
            ("North Lake", "South Lake"),
            ("Silver Lake", "North Silver Lake"),
            ("Caliche Lakes", "Upper Caliche Lake"),
            ("Elton Pond", "Elton Pond North"),
        ]:
            self.assertFalse(b.names_agree(site, lake), (site, lake))


class Match(unittest.TestCase):
    def test_real_launches(self):
        lakes = json.loads(b.LAKES.read_text())["lakes"]
        for name, lon, lat, want in [
            ("Lake Dolloff", -122.284561, 47.323529, "Lake Dolloff"),
            ("Steel Lake", -122.300005, 47.325877, "Steele Lake"),
            ("North Lake", -122.289173, 47.308077, "North Lake"),
            ("Lyle Lake", -119.203165, 46.895406, None),
            ("Corral Lake", -119.311142, 46.969255, None),
            ("Silver Lake", -117.656981, 47.571883, None),
        ]:
            got = b.match({"name": name, "lat": lat, "lon": lon}, lakes)
            self.assertEqual(got and got["name"], want, name)


class Choose(unittest.TestCase):
    def poly(self, name, acres):
        return {
            "properties": {"gnis_name": name, "areasqkm": acres / 247.105},
            "geometry": {"type": "Polygon", "coordinates": [name]},
        }

    def pick(self, *features):
        got = b.choose(COW, {"features": list(features)})
        return got and got["coordinates"][0]

    def test_the_named_polygon_beats_a_closer_size(self):
        self.assertEqual(
            self.pick(self.poly("Other", 100), self.poly("Cow Lake", 400)), "Cow Lake"
        )

    def test_an_unnamed_polygon_of_like_size_is_taken(self):
        self.assertIsNotNone(b.choose(COW, {"features": [self.poly(None, 130)]}))

    def test_another_size_and_name_is_refused(self):
        self.assertIsNone(self.pick(self.poly("Big River Pool", 5000)))


class GeoPackage(unittest.TestCase):
    def blob(self):
        """A multipolygon with Z and M, as NHD stores it, with no envelope."""
        ring = struct.pack("<I", len(SQUARE)) + b"".join(
            struct.pack("<4d", x, y, 9.0, 9.0) for x, y in SQUARE
        )
        polygon = struct.pack("<BII", 1, 3003, 1) + ring
        return b"GP\x00\x01" + bytes(4) + struct.pack("<BII", 1, 3006, 1) + polygon

    def test_reads_the_ring(self):
        self.assertEqual(b.wkb_polygons(self.blob()), [[SQUARE]])

    def test_near_is_inside_or_close_to_the_edge(self):
        polys = [[SQUARE]]
        self.assertTrue(b.near(polys, 47.005, -121.995, 100))  # inside
        self.assertTrue(b.near(polys, 47.0105, -121.995, 100))  # 56 m north
        self.assertFalse(b.near(polys, 47.013, -121.995, 100))  # 330 m north


if __name__ == "__main__":
    unittest.main()
