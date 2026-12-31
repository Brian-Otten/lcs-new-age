"""Content regression tests using the user-supplied tables and editor map format."""

import json
import unittest
from io import BytesIO
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile

from terra_content import (
    MAP_NAMES,
    TERRA,
    load,
    map_zip,
    original_files,
    validate_layer,
    xml_document,
)


class TerraContentTest(unittest.TestCase):
    def setUp(self):
        folder = TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.mods = Path(folder.name)

    def pack(self, name="local", parent="stock"):
        root = self.mods / name
        for kind in ("art", "patches", "maps"):
            (root / kind).mkdir(parents=True)
        (root / "pack.json").write_text(json.dumps({"schema": 1, "extends": parent}))
        return root

    def test_stock(self):
        stock = load()
        self.assertEqual(stock.files, original_files())
        self.assertEqual(load("example").files, stock.files)
        self.assertEqual(len(stock.files), 56)
        self.assertEqual(len(stock.music), 36)
        self.assertEqual(len([k for k in stock.files if k.endswith(".csv")]), 32)
        self.assertIn("TerraVitaeHouse", MAP_NAMES)
        self.assertIn("Movies", MAP_NAMES)

    def test_overlay(self):
        base = self.pack("base")
        child = self.pack("local", "base")
        (base / "patches/clips.xml").write_text(
            '<clips><cliptype idname="CLIP_38"><name>Base name</name></cliptype></clips>'
        )
        (child / "patches/clips.xml").write_text(
            '<clips><cliptype idname="CLIP_38"><name>Test name</name></cliptype></clips>'
        )
        (base / "init.txt").write_text("pagekeys=page\n")
        content = load("local", self.mods)
        self.assertEqual(content.layers, ["base", "local"])
        self.assertIn(b"pagekeys=page", content.files["init.txt"])
        key = "art/clips.xml"
        old = xml_document(key, original_files()[key])
        result = xml_document(key, content.files[key])
        self.assertEqual([x.get("idname") for x in old], [x.get("idname") for x in result])
        self.assertEqual(result[0].findtext("name"), "Test name")
        self.assertEqual(result[0].findtext("ammo"), old[0].findtext("ammo"))
        self.assertNotEqual(old[0].findtext("name"), "Test name")
        self.assertEqual(original_files()["art/loot.xml"], content.files["art/loot.xml"])

    def test_cyclic_and_invalid_parent(self):
        self.pack("local", "local")
        with self.assertRaisesRegex(ValueError, "Circular"):
            load("local", self.mods)
        self.pack("other", "../stock")
        with self.assertRaisesRegex(ValueError, "Bad pack ID"):
            load("other", self.mods)

    def test_unrecognized_records_and_references(self):
        folder = self.pack() / "patches"
        for key, body, error in [
            ("CREATURE_UNKNOWN", "<weapon>WEAPON_NONE</weapon>", "unknown patch ID"),
            ("CREATURE_BOUNCER", "<error>8</error>", "unknown field"),
            ("CREATURE_BOUNCER", "<weapon>WEAPON_DOES_NOT_EXIST</weapon>", "Unresolved"),
        ]:
            (folder / "creatures.xml").write_text(
                f'<creatures><creaturetype idname="{key}">{body}</creaturetype></creatures>'
            )
            with self.assertRaisesRegex(ValueError, error):
                load("local", self.mods)

    def test_preserve_record_order(self):
        p = self.pack() / "art/creatures.xml"
        p.write_bytes(
            (TERRA / "art/creatures.xml")
            .read_bytes()
            .replace(b"CREATURE_BOUNCER", b"CREATURE_TEST")
        )
        with self.assertRaisesRegex(ValueError, "Missing original IDs"):
            load("local", self.mods)

    def test_legacy_empty_layers_and_extra_specials(self):
        for name in ("Reservation", "Plaza"):
            validate_layer(f"mapCSV_{name}_Specials.csv", b"")
            with self.assertRaisesRegex(ValueError, "23 rows"):
                validate_layer(f"mapCSV_{name}_Tiles.csv", b"")
        movies = "mapCSV_Movies_Specials.csv"
        raw = (TERRA / "art" / movies).read_bytes()
        validate_layer(movies, raw)
        with self.assertRaisesRegex(ValueError, "0..55"):
            validate_layer(movies, raw.replace(b"55", b"56"))

    @staticmethod
    def archive(files):
        data = BytesIO()
        with ZipFile(data, "w") as archive:
            for name, raw in files.items():
                archive.writestr(name, raw)
        return data.getvalue()

    def test_map_archive(self):
        files = {p.name: p.read_bytes() for p in (TERRA / "art").glob("mapCSV_WhiteHouse*.csv")}
        data = self.archive(files)
        self.assertEqual(len(map_zip(data)), 6)
        root = self.pack()
        (root / "maps/mapCSV_WhiteHouse.zip").write_bytes(data)
        self.assertEqual(load("local", self.mods).files, original_files())
        missing = dict(files)
        del missing["mapCSV_WhiteHouse2_Tiles.csv"]
        with self.assertRaisesRegex(ValueError, "both layers"):
            map_zip(self.archive(missing))
        with self.assertRaisesRegex(ValueError, "Invalid editor ZIP"):
            map_zip(self.archive({**files, "../extra": b"x"}))
        (root / "art/mapCSV_WhiteHouse_Tiles.csv").write_bytes(files["mapCSV_WhiteHouse_Tiles.csv"])
        with self.assertRaisesRegex(ValueError, "conflicting"):
            load("local", self.mods)

    def test_bad_army_association(self):
        root = self.pack()
        data = (TERRA / "art/Revolutionary_Armies.txt").read_bytes()
        (root / "art/Revolutionary_Armies.txt").write_bytes(
            data.replace(b"Lobby + Sierra Club", b"Lobby + Missing")
        )
        with self.assertRaisesRegex(ValueError, "association"):
            load("local", self.mods)


if __name__ == "__main__":
    unittest.main()
