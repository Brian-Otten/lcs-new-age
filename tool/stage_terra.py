"""Assemble the supplied Terra Vitae data, WebAssembly and New Age web UI."""
from __future__ import annotations

import argparse
from hashlib import sha256
import json
from pathlib import Path
import re
import shutil

ROOT = Path(__file__).resolve().parents[1]
TERRA = ROOT / "terra"
PLATFORM = TERRA / "platform"
BUILD = ROOT / "build"
DEFAULT_ID = "stock"


def write_json(path: Path, value: dict) -> None:
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2, sort_keys=True) + "\n", encoding="utf-8")


def game_files() -> dict[str, bytes]:
    files = {"init.txt": (TERRA / "init.txt").read_bytes()}
    for path in sorted((TERRA / "art").iterdir()):
        if path.is_file():
            files["art/" + path.name] = path.read_bytes()
    return files


def stage(web: Path, profile: str = DEFAULT_ID) -> None:
    web = web.resolve()
    if not web.is_relative_to(BUILD) or not (web / "main.dart.js").is_file():
        raise ValueError(f"Build lib/terra/main.dart into a build subdirectory first: {web}")
    if not re.fullmatch(r"[a-z][a-z0-9_-]{0,47}", profile):
        raise ValueError("Invalid content pack ID.")
    files = game_files()
    if profile != DEFAULT_ID:
        raise ValueError("Unknown content pack: " + profile)
    dest = web / "terra"
    dest.mkdir(exist_ok=True)
    for name in ("simulation.js", "simulation.wasm"):
        shutil.copyfile(BUILD / "terra" / name, dest / name)
    for name in ("session.js", "storage.js", "host.js", "worker.js", "vorbis.js"):
        shutil.copyfile(PLATFORM / name, dest / name)
    shutil.copytree(PLATFORM / "vendor", dest / "vendor", dirs_exist_ok=True)
    paths = {}
    for name, data in files.items():
        path = dest / name
        path.parent.mkdir(exist_ok=True, parents=True)
        path.write_bytes(data)
        paths[name] = sha256(data).hexdigest()
    music = sorted((TERRA / "art/ogg").glob("*.ogg"))
    if len(music) != 36:
        raise ValueError("Missing original Ogg tracks")
    (dest / "art/ogg").mkdir(exist_ok=True)
    for track in music:
        shutil.copyfile(track, dest / "art/ogg" / track.name)
    write_json(dest / "content.json", {"profile": profile, "files": paths})
    # Flutter owns the web template. Apply the playable edition's name only
    # to this staged build, leaving the optional New Age comparison untouched.
    page = (web / "index.html").read_text(encoding="utf-8")
    page = page.replace('<base href="/">', '<base href="./">')
    page = page.replace("Terra Vitae development fork running the New Age engine preview",
                        "Liberal Crime Squad – Terra Vitae 3.0.2")
    page = page.replace("LCS TV preview", "Terra Vitae")
    page = re.sub(r"<title>.*?</title>", "<title>Terra Vitae</title>", page)
    script = '<script src="terra/host.js"></script>'
    if script not in page:
        page = page.replace("<body>", "<body>\n  " + script)
    (web / "index.html").write_text(page, encoding="utf-8")
    manifest = json.loads((web / "manifest.json").read_text(encoding="utf-8"))
    manifest.update(name="Liberal Crime Squad – Terra Vitae", short_name="Terra Vitae")
    write_json(web / "manifest.json", manifest)
    print(f"Staged Terra Vitae ({profile}): {len(paths)} simulation files, {len(music)} recordings in {web}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("web", type=Path, default=BUILD / "terra-web", nargs="?")
    parser.add_argument("--pack", default=DEFAULT_ID)
    options = parser.parse_args()
    stage(options.web, options.pack)
