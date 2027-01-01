"""Assemble the Terra Vitae data, compiled Dart campaign and New Age web UI."""

from __future__ import annotations

import argparse
import json
import re
import shutil
from hashlib import sha256
from pathlib import Path
from zlib import crc32

from terra_content import STOCK, Content, load

ROOT = Path(__file__).resolve().parents[1]
TERRA = ROOT / "terra"
PLATFORM = TERRA / "platform"
BUILD = ROOT / "build"
BRIDGE = ("storage.js", "host.js", "worker.js", "vorbis.js", "backups.js", "mods.js", "menus.css")
SIMULATION = BUILD / "terra-dart" / "simulation.js"


def write_json(path: Path, value: dict) -> None:
    path.write_text(
        json.dumps(value, ensure_ascii=False, indent=2, sort_keys=True) + "\n", encoding="utf-8"
    )


def install_content(dest: Path, content: Content) -> None:
    paths = {}
    for name in content.files:
        data = content.runtime_bytes(name)
        path = dest / name
        path.parent.mkdir(exist_ok=True, parents=True)
        path.write_bytes(data)
        paths[name] = sha256(data).hexdigest()
    music = content.music
    if len(music) != 36:
        raise ValueError("Missing original Ogg tracks")
    (dest / "art/ogg").mkdir(exist_ok=True)
    for name, track in music.items():
        shutil.copyfile(track, dest / "art/ogg" / name)
    write_json(
        dest / "content.json",
        {"simulation": "dart", "profile": content.profile, "layers": content.layers, "files": paths},
    )
    print(
        f"Staged Terra Vitae ({content.profile}): {len(paths)} simulation files, {len(music)} recordings."
    )


def game_folder(web: Path) -> Path:
    """Keep earlier campaign artifacts out of incremental and pack builds."""
    dest = web / "terra"
    if dest.is_symlink() or dest.resolve().parent != web.resolve():
        raise ValueError(f"Expected a local Terra Vitae output folder: {dest}")
    dest.mkdir(parents=True, exist_ok=True)
    for obsolete in ("simulation.wasm", "session.js"):
        (dest / obsolete).unlink(missing_ok=True)
    return dest


def stage(web: Path, profile: str = STOCK) -> None:
    web = web.resolve()
    if not web.is_relative_to(BUILD) or not (web / "main.dart.js").is_file():
        raise ValueError(f"Build lib/terra/main.dart into a build subdirectory first: {web}")
    content = load(profile)
    dest = game_folder(web)
    shutil.copyfile(SIMULATION, dest / "simulation.js")
    for name in BRIDGE:
        shutil.copyfile(PLATFORM / name, dest / name)
    for page in ("saves.html", "mods.html"):
        shutil.copyfile(PLATFORM / page, web / page)
    shutil.copytree(PLATFORM / "vendor", dest / "vendor", dirs_exist_ok=True)
    install_content(dest, content)
    prepare_page(web)


def prepare_page(web: Path, editor: bool = False) -> None:
    # Flutter owns the common template. Give each installed app its own
    # identity without altering the optional New Age comparison build.
    web = web.resolve()
    if not web.is_relative_to(BUILD) or not (web / "main.dart.js").is_file():
        raise ValueError(f"Expected a compiled Flutter web application inside build: {web}")
    if editor and (web / "terra/content.json").exists():
        raise ValueError("Choose the map editor build directory")
    name = "Terra Vitae Map Editor" if editor else "Liberal Crime Squad – Terra Vitae"
    short = "TV Map Editor" if editor else "Terra Vitae"
    page = (web / "index.html").read_text(encoding="utf-8")
    page = page.replace('<base href="/">', '<base href="./">')
    description = (
        "Edit and export maps for Liberal Crime Squad – Terra Vitae."
        if editor
        else "Play Terra Vitae 3.0.2 in an independent AI-made fork of Liberal Crime Squad: New Age."
    )
    page = re.sub(
        r'<meta name="description" content="[^"]*">',
        f'<meta name="description" content="{description}">',
        page,
    )
    page = page.replace("LCS TV preview", short)
    page = re.sub(r"<title>.*?</title>", f"<title>{name if editor else short}</title>", page)
    script = '<script src="terra/host.js"></script>'
    if not editor and script not in page:
        page = page.replace("<body>", "<body>\n  " + script)
    (web / "index.html").write_text(page, encoding="utf-8")
    manifest = json.loads((web / "manifest.json").read_text(encoding="utf-8"))
    manifest.update(name=name, short_name=short, description=description)
    write_json(web / "manifest.json", manifest)


def build_pack(profile: str) -> Path:
    """Re-use a checked local build without requiring a compiler."""
    from package_game import resources

    if profile == STOCK:
        raise ValueError("Supply --pack NAME with --reuse")
    content = load(profile)
    base = BUILD / "terra-web"
    web = BUILD / ("terra-web-" + profile)
    if web.is_symlink() or web.resolve().parent != BUILD.resolve():
        raise ValueError("Expected a build folder inside the project")
    _, entries = resources(base)
    config = json.loads((base / "terra/content.json").read_text(encoding="utf-8"))
    if (
        config.get("simulation") != "dart" or config.get("profile") != STOCK
        or "terra/simulation.wasm" in entries or "terra/session.js" in entries
        or "terra/simulation.js" not in entries
    ):
        raise ValueError("Rebuild the stock Dart game before installing packs")
    dest = game_folder(web)
    worker = (base / "sw.js").read_text(encoding="utf-8")
    for name in entries:
        if name.startswith("terra/art/") or name in ("terra/content.json", "terra/init.txt"):
            continue
        source, target = base / name, web / name
        if not source.resolve().is_relative_to(base) or not target.resolve().is_relative_to(web):
            raise ValueError(f"Bad resource name {name}")
        if f"{crc32(source.read_bytes()):x}" != entries[name]:
            raise ValueError(f"Stock build has changed. Rebuild before copying {name}")
        target.parent.mkdir(exist_ok=True, parents=True)
        shutil.copyfile(source, target)
    install_content(dest, content)
    # A full map document can have fewer floors than the stock site.
    # Only cache layers listed in the new pack's simulation manifest.
    entries = {
        name: checksum
        for name, checksum in entries.items()
        if not name.startswith("terra/art/mapCSV_")
    }
    entries.update({"terra/" + k: "" for k in content.files})
    for name in entries:
        if name.startswith("terra/"):
            entries[name] = f"{crc32((web / name).read_bytes()):x}"
    manifest = json.dumps(entries, sort_keys=True, ensure_ascii=False, separators=(",", ":"))
    version = f"{crc32(manifest.encode()):x}"
    worker = re.sub(
        r"^const RESOURCES = .*?;$",
        lambda _: f"const RESOURCES = {manifest};",
        worker,
        flags=re.MULTILINE,
    )
    worker = re.sub(
        r"^const VERSION = '[a-f0-9]+';$",
        f"const VERSION = '{version}';",
        worker,
        flags=re.MULTILINE,
    )
    (web / "sw.js").write_text(worker, encoding="utf-8")
    resources(web)
    print(f"Built {profile} from the local game. Start with node tool/play.mjs --terra {profile}")
    return web


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("web", type=Path, default=BUILD / "terra-web", nargs="?")
    parser.add_argument("--pack", default=STOCK)
    parser.add_argument(
        "--reuse", action="store_true", help="Build a mod from the installed stock web build"
    )
    parser.add_argument("--editor", action="store_true", help="Prepare the standalone map editor")
    options = parser.parse_args()
    if options.editor:
        if options.pack != STOCK or options.reuse:
            parser.error("--editor cannot be used with --pack or --reuse")
        prepare_page(options.web, editor=True)
    elif options.reuse:
        build_pack(options.pack)
    else:
        stage(options.web, options.pack)
