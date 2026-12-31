"""Audit provenance and check that the compiled game uses the original stock assets."""

from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path

from terra_content import TERRA, load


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
    art = {name for name in originals if name.startswith("art/")}
    actual = {p.relative_to(TERRA).as_posix() for p in (TERRA / "art").rglob("*") if p.is_file()}
    if art != actual:
        errors.append(f"Unexpected art entries: {sorted(art ^ actual)}")
    if web is not None:
        folder = web / "terra"
        manifest = json.loads((folder / "content.json").read_text(encoding="utf-8"))
        if manifest["profile"] != "stock" or set(manifest["files"]) != set(content.files):
            errors.append("The game build does not use the complete stock profile.")
        for name in content.files:
            if (
                manifest["files"].get(name) != originals[name]
                or digest(folder / name) != originals[name]
            ):
                errors.append(f"Stale content in web build: {name}")
        for track in content.music:
            name = "art/ogg/" + track
            if digest(folder / name) != originals[name]:
                errors.append(f"Stale recording: {track}")
        for path in (TERRA / "platform").glob("*.js"):
            if digest(folder / path.name) != digest(path):
                errors.append(f"Stale browser bridge: {path.name}")
        for name in ("simulation.js", "simulation.wasm"):
            if digest(folder / name) != digest(TERRA.parent / "build/terra" / name):
                errors.append(f"Stale simulation: {name}")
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
