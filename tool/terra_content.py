"""Validate and layer optional content without changing the shipped art directory."""

from __future__ import annotations

import argparse
import json
import re
import sys
import xml.etree.ElementTree as ET
from collections import Counter, defaultdict
from dataclasses import dataclass
from io import BytesIO
from pathlib import Path
from zipfile import BadZipFile, ZipFile

ROOT = Path(__file__).resolve().parents[1]
TERRA = ROOT / "terra"
MODS = TERRA / "mods"
STOCK = "stock"
PACK_ID = re.compile(r"[a-z][a-z0-9_-]{0,47}")
MAP = re.compile(r"mapCSV_([a-zA-Z_]+)([2-9]|10)?_(Tiles|Specials)\.csv")
# Use the same site names as the Dart campaign, including sites where the
# supplied game builds a procedural floor unless a pack supplies a CSV.
MAP_NAMES = frozenset(
    re.findall(
        r"""readMap\(\s*['"]([^'"]+)['"]""",
        (ROOT / "lib/terra/simulation/sites/build_map.dart").read_text(encoding="utf-8"),
    )
) | {"Plaza"}
TABLES = {
    "animals": "animal",
    "armors": "armortype",
    "clips": "cliptype",
    "creatures": "creaturetype",
    "loot": "loottype",
    "masks": "masktype",
    "vehicles": "vehicletype",
    "weapons": "weapontype",
}
REFERENCE = re.compile(r"(ARMOR|CLIP|CREATURE|LOOT|MASK|VEHICLE|WEAPON)_[A-Z0-9_]+")
MAX_CSV = 70 * 23 * 16


@dataclass
class Content:
    profile: str
    layers: list[str]
    files: dict[str, bytes]
    music: dict[str, Path]
    warnings: list[str]
    custom_layers: set[str]

    def runtime_bytes(self, name: str) -> bytes:
        data = self.files[name]
        if name not in self.custom_layers or not data:
            return data
        # readMapFile emits a cell only at a comma. Terminate column 70
        # when installing edited layers, keeping source CSVs and stock
        # gameplay byte-for-byte unchanged.
        return b"".join(row + b",\n" for row in data.splitlines())


def original_files() -> dict[str, bytes]:
    files = {"init.txt": (TERRA / "init.txt").read_bytes()}
    for path in sorted((TERRA / "art").iterdir()):
        if path.is_file():
            files["art/" + path.name] = path.read_bytes()
    # Keep the new animal table separate from the archived 3.0.2 artwork.
    files["art/animals.xml"] = (TERRA / "animals.xml").read_bytes()
    return files


def layers(profile: str, mods: Path) -> list[str]:
    chain = []
    while profile != STOCK:
        if not isinstance(profile, str) or not PACK_ID.fullmatch(profile):
            raise ValueError(f"Bad pack ID: {profile!r}")
        if profile in chain:
            raise ValueError("Circular pack inheritance: " + " -> ".join(chain + [profile]))
        folder = mods / profile
        if folder.is_symlink() or not (folder / "pack.json").is_file():
            raise ValueError(f"Missing pack: {profile}/pack.json")
        manifest = json.loads((folder / "pack.json").read_text(encoding="utf-8"))
        if not isinstance(manifest, dict) or manifest.get("schema") != 1:
            raise ValueError(f"{profile}: expected schema 1")
        unknown = set(manifest) - {"schema", "name", "description", "extends"}
        if unknown:
            raise ValueError(f"{profile}: unsupported settings {sorted(unknown)}")
        chain.append(profile)
        profile = manifest.get("extends", STOCK)
    return list(reversed(chain))


def xml_document(name: str, data: bytes) -> ET.Element:
    if b"<!DOCTYPE" in data.upper() or b"<!ENTITY" in data.upper():
        raise ValueError(f"{name}: external declarations are not supported")
    # The original loot table uses a decorative triple dash in one comment.
    # Preserve the shipped bytes, adjusting comments only in the validator.
    try:
        return ET.fromstring(re.sub(rb"<!--.*?-->", b"", data, flags=re.DOTALL))
    except ET.ParseError as exc:
        raise ValueError(f"{name}: {exc}") from exc


def index_table(table: str, doc: ET.Element) -> dict[str, ET.Element]:
    if doc.tag != table:
        raise ValueError(f"{table}.xml: expected a <{table}> root")
    records = {}
    for elem in doc:
        if table == "masks" and elem.tag == "default":
            continue
        key = elem.get("idname")
        if elem.tag != TABLES[table] or not key or key in records:
            raise ValueError(f"{table}.xml: unknown record or duplicate ID {key!r}")
        records[key] = elem
    return records


def patch_table(name: str, source: bytes, patch: bytes) -> bytes:
    """Replace named child groups in place, keeping record order and all IDs."""
    table = Path(name).stem
    if table not in TABLES:
        raise ValueError(f"{name}: use a whole file override for this table")
    doc = xml_document(name, source)
    records = index_table(table, doc)
    changes = index_table(table, xml_document("patches/" + name, patch))
    known_tags = {child.tag for record in records.values() for child in record}
    for key, edit in changes.items():
        if key not in records:
            raise ValueError(f"{name}: unknown patch ID {key}")
        target = records[key]
        groups = defaultdict(list)
        for child in edit:
            if child.tag not in known_tags:
                raise ValueError(f"{key}: unknown field {child.tag}")
            groups[child.tag].append(child)
        if not groups:
            raise ValueError(f"{key}: empty patch")
        for tag, fields in groups.items():
            previous = [e for e in target if e.tag == tag]
            start = list(target).index(previous[0]) if previous else len(target)
            for item in previous:
                target.remove(item)
            for i, item in enumerate(fields):
                target.insert(start + i, item)
    return ET.tostring(doc, encoding="utf-8", short_empty_elements=False)


def validate_xml(files: dict[str, bytes]) -> tuple[set[str], Counter]:
    ids, references = set(), Counter()
    for name, data in files.items():
        if not name.endswith(".xml"):
            continue
        doc = xml_document(name, data)
        table = Path(name).stem
        if table in TABLES:
            records = index_table(table, doc)
            if set(records) & ids:
                raise ValueError(f"{name}: ID collision between tables")
            ids.update(records)
        elif doc.tag != "shop":
            raise ValueError(f"{name}: expected <shop>")
        for entry in doc:
            for field in entry.iter():
                text = (field.text or "").strip()
                if REFERENCE.fullmatch(text):
                    references[(name, entry.get("idname", "shop"), field.tag, text)] += 1
    return ids, Counter({k: v for k, v in references.items() if k[-1] not in ids})


def validate_layer(name: str, data: bytes) -> tuple[str, int, str]:
    match = MAP.fullmatch(name)
    if not match or match[1] not in MAP_NAMES:
        raise ValueError(f"Unrecognized Terra Vitae map file: {name}")
    site, floor, kind = match[1], int(match[2] or 1), match[3]
    if len(data) > MAX_CSV:
        raise ValueError(f"{name}: oversized layer")
    if kind == "Specials" and not data:
        return site, floor, kind
    rows = data.decode("ascii").splitlines()
    if len(rows) != 23:
        raise ValueError(f"{name}: expected 23 rows")
    high = 55 if kind == "Specials" else 11
    for y, row in enumerate(rows, 1):
        values = row.split(",")
        if len(values) != 70:
            raise ValueError(f"{name}:{y}: expected 70 cells")
        for x, val in enumerate(values, 1):
            if not val.strip().isdigit() or int(val) > high:
                raise ValueError(f"{name}:{y}:{x}: expected a number in 0..{high}")
    return site, floor, kind


def validate_maps(files: dict[str, bytes]) -> None:
    seen = defaultdict(set)
    for name, data in files.items():
        if name.endswith(".csv"):
            site, floor, kind = validate_layer(Path(name).name, data)
            seen[site].add((floor, kind))
    for site, found in seen.items():
        for floor in range(1, max(p[0] for p in found) + 1):
            if (floor, "Tiles") not in found or (floor, "Specials") not in found:
                raise ValueError(f"{site}: need both layers for floor {floor}")


def map_zip(data: bytes) -> dict[str, bytes]:
    if len(data) > MAX_CSV * 20 + 65536:
        raise ValueError("Oversized map archive")
    output, sites = {}, set()
    with ZipFile(BytesIO(data)) as archive:
        if not 2 <= len(archive.infolist()) <= 20:
            raise ValueError("Expected 1 to 10 paired map floors")
        for member in archive.infolist():
            name = member.filename
            target = "art/" + name
            if (
                member.file_size > MAX_CSV
                or not MAP.fullmatch(name)
                or target in output
                or member.flag_bits & 1
            ):
                raise ValueError(f"Invalid editor ZIP entry {name}")
            content = archive.read(member)
            sites.add(validate_layer(name, content)[0])
            output[target] = content
    if len(sites) != 1:
        raise ValueError("Only one site per editor ZIP")
    validate_maps(output)
    return output


def validate_armies(files: dict[str, bytes]) -> None:
    lobbies = set()
    for line in files["art/Lobbies.txt"].splitlines():
        if not line.strip() or line.startswith(b"#"):
            continue
        parts = line.split()
        lobby = parts[0].replace(b"_", b" ")
        if (
            len(lobby) >= 40
            or len(line) >= 8999
            or any(len(p) >= 200 for p in parts)
            or lobby in lobbies
        ):
            raise ValueError(f"Lobbies.txt: invalid or duplicate name/line {lobby!r}")
        lobbies.add(lobby)
    army = None
    names = set()
    for i, line in enumerate(files["art/Revolutionary_Armies.txt"].splitlines(), 1):
        if line.startswith(b"#") or not line.strip():
            continue
        if len(line) >= 8999:
            raise ValueError(f"Army line {i} too long")
        if line.startswith(b"NewArmy "):
            name = line[11:]
            if not 0 < len(name) < 40 or army or name in names:
                raise ValueError(f"Invalid or duplicate army on line {i}")
            names.add(name)
            army = name
        elif line.startswith(b"EndArmy"):
            if not army:
                raise ValueError(f"Unexpected EndArmy on line {i}")
            army = None
        elif line.startswith(b"Lobby ") and (
            not army
            or line[6:7] not in (b"+", b"-", b"=")
            or line[8:].strip().replace(b"_", b" ") not in lobbies
        ):
            raise ValueError(f"Invalid army/lobby association on line {i}")
    if not names or army:
        raise ValueError("Missing or incomplete civil war armies")


def load(profile: str = STOCK, mods: Path = MODS) -> Content:
    chain = layers(profile, mods)
    files = original_files()
    custom_layers = set()
    music = {p.name: p for p in sorted((TERRA / "art/ogg").glob("*.ogg"))}
    stock_ids, inherited = validate_xml(files)
    creature_order = list(
        index_table("creatures", xml_document("creatures", files["art/creatures.xml"]))
    )
    for layer in chain:
        folder = mods / layer
        replacements, patches = {}, {}
        documents = set()

        def include(name: str, value: bytes, *, replacements=replacements, layer=layer) -> None:
            if name in replacements:
                raise ValueError(f"{layer}: conflicting replacements for {name}")
            replacements[name] = value

        for path in sorted(folder.rglob("*")):
            if path.is_symlink() or not path.resolve().is_relative_to(folder.resolve()):
                raise ValueError(f"Unexpected link in content pack: {path}")
            if not path.is_file():
                continue
            name = path.relative_to(folder).as_posix()
            if name in ("pack.json", "README.md"):
                continue
            if name.startswith("maps/") and path.suffix == ".zip":
                document = map_zip(path.read_bytes())
                site = MAP.fullmatch(Path(next(iter(document))).name)[1]
                documents.add(site)
                for key, value in document.items():
                    include(key, value)
            elif name.startswith("patches/") and path.suffix == ".xml" and path.stem in TABLES:
                if path.name in patches:
                    raise ValueError(f"{layer}: duplicate patch {path.name}")
                patches[path.name] = path.read_bytes()
            elif name == "art/ogg/" + path.name and path.name in music:
                if not path.read_bytes().startswith(b"OggS"):
                    raise ValueError(f"{layer}: bad Ogg recording {name}")
                music[path.name] = path
            elif (
                name == "init.txt"
                or (
                    name in files and path.suffix in (".xml", ".txt") and name != "art/licenses.txt"
                )
                or (name == "art/" + path.name and MAP.fullmatch(path.name))
            ):
                include(name, path.read_bytes())
            else:
                raise ValueError(f"{layer}: unrecognized file {name}")
        # A ZIP describes a whole site. A shorter replacement must not
        # acquire upper floors from the stock game or an inherited pack.
        if documents:
            for key in list(files):
                match = MAP.fullmatch(Path(key).name)
                if match and match[1] in documents:
                    del files[key]
                    custom_layers.discard(key)
        custom_layers.update(key for key in replacements if key.endswith(".csv"))
        files.update(replacements)
        for name, patch in patches.items():
            key = "art/" + name
            files[key] = patch_table(name, files[key], patch)
    validate_maps(files)
    # The game asks for City Plaza. Once a pack opts into Plaza, the lookup needs
    # both layers on every floor, including any inherited from the original.
    if any(key.startswith("art/mapCSV_Plaza") for key in custom_layers):
        for key in list(files):
            if key.startswith("art/mapCSV_Plaza"):
                alias = key.replace("mapCSV_Plaza", "mapCSV_City Plaza")
                files[alias] = files[key]
                custom_layers.add(alias)
    validate_armies(files)
    ids, unresolved = validate_xml(files)
    if stock_ids - ids:
        raise ValueError(f"Missing original IDs: {sorted(stock_ids - ids)}")
    if (
        list(index_table("creatures", xml_document("creatures", files["art/creatures.xml"])))
        != creature_order
    ):
        raise ValueError("Keep the original creature ID order used by C++")
    if unresolved - inherited:
        raise ValueError(f"Unresolved new reference: {next(iter(unresolved - inherited))}")
    warnings = [f"{k[0]} {k[1]}: unresolved {k[-1]} in supplied data" for k in unresolved]
    return Content(profile, chain, files, music, warnings, custom_layers)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("profile", nargs="?", default=STOCK)
    parser.add_argument("--new", action="store_true", help="Create a new, empty pack")
    parser.add_argument("--maps", action="store_true", help="List supported custom site names")
    opts = parser.parse_args()
    if opts.maps:
        print(" ".join(sorted(MAP_NAMES - {"City Plaza"})))
        return
    if opts.new:
        if not PACK_ID.fullmatch(opts.profile) or opts.profile == STOCK:
            raise ValueError("Enter a new lowercase pack ID other than stock.")
        folder = MODS / opts.profile
        folder.mkdir(parents=True, exist_ok=False)
        (folder / "pack.json").write_text(
            json.dumps({"schema": 1, "name": opts.profile}, indent=2) + "\n"
        )
        for sub in ("art", "patches", "maps"):
            (folder / sub).mkdir()
    result = load(opts.profile)
    print(
        f"Checked {result.profile} with {len(result.files)} data files and {len(result.music)} tracks"
    )
    for warning in result.warnings:
        print("Upstream:", warning)


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, BadZipFile) as error:
        print(error, file=sys.stderr)
        sys.exit(1)
