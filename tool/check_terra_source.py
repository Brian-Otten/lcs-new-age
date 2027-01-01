"""Audit provenance and check that the compiled game uses the original stock assets."""

from __future__ import annotations

import argparse
import hashlib
import json
import re
from pathlib import Path

from terra_content import MAP_NAMES, TERRA, load
from stage_terra import BRIDGE, SIMULATION


def digest(path: Path) -> str:
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def check(web: Path | None = None) -> None:
    metadata = json.loads((TERRA / "SOURCE.json").read_text(encoding="utf-8"))
    originals = metadata["files"]
    changed = []
    errors = []
    for name, expected in originals.items():
        path = TERRA / name
        if not path.is_file():
            errors.append(f"Missing original {name}")
        elif digest(path) != expected:
            if name.startswith("src/"):
                changed.append(name)
            else:
                errors.append(f"Original data changed: {name}")
    content = load()
    original_maps = re.findall(
        r'loaded\s*=\s*readMap\("([^"]+)"',
        (TERRA / "src/sitemode/sitemap.cpp").read_text(encoding="utf-8", errors="replace"),
    )
    if not original_maps or MAP_NAMES != set(original_maps) | {"Plaza"}:
        errors.append("Map names differ between the Dart game and Terra Vitae 3.0.2")
    art = {name for name in originals if name.startswith("art/")}
    actual = {p.relative_to(TERRA).as_posix() for p in (TERRA / "art").rglob("*") if p.is_file()}
    if art != actual:
        errors.append(f"Unexpected art entries: {sorted(art ^ actual)}")
    if web is not None:
        folder = web / "terra"
        manifest = json.loads((folder / "content.json").read_text(encoding="utf-8"))
        if manifest.get("simulation") != "dart":
            errors.append("The game build does not use the Dart simulation")
        if manifest["profile"] != "stock" or set(manifest["files"]) != set(content.files):
            errors.append("The game build does not use the complete stock profile.")
        expected_files = {**originals, "art/animals.xml": digest(TERRA / "animals.xml")}
        for name in content.files:
            if (
                manifest["files"].get(name) != expected_files[name]
                or digest(folder / name) != expected_files[name]
            ):
                errors.append(f"Stale content in web build: {name}")
        for track in content.music:
            name = "art/ogg/" + track
            if digest(folder / name) != originals[name]:
                errors.append(f"Stale recording: {track}")
        for name in BRIDGE:
            path = TERRA / "platform" / name
            if digest(folder / path.name) != digest(path):
                errors.append(f"Stale browser bridge: {path.name}")
        if digest(folder / "simulation.js") != digest(SIMULATION):
            errors.append("Stale Dart simulation")
        if (folder / "simulation.wasm").exists() or (folder / "session.js").exists():
            errors.append("Unexpected C++ campaign in the Dart distribution")
    if errors:
        raise ValueError("\n".join(errors))
    print(f"Verified {len(originals)} imported files, including {len(art)} unchanged assets.")
    print("Modified source files:", ", ".join(changed))
    if web:
        print(
            f"Verified {len(content.files)} runtime inputs, {len(content.music)} tracks and the simulation."
        )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("web", type=Path, nargs="?")
    check(parser.parse_args().web)
