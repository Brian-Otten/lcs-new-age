"""Bundle the checked local preview with its corresponding Git source tree."""
from __future__ import annotations

import hashlib
import io
import json
from pathlib import Path
import re
import subprocess
from zipfile import ZIP_DEFLATED, ZipFile
from zlib import crc32

ROOT = Path(__file__).resolve().parents[1]
FOLDER = "lcs-terra-vitae"
BUILDS = ("web", "map-editor")


def git(*args: str) -> bytes:
    return subprocess.check_output(["git", *args], cwd=ROOT)


def resources(directory: Path) -> tuple[str, dict[str, str]]:
    worker = (directory / "sw.js").read_text(encoding="utf-8")
    manifest = re.search(r"^const RESOURCES = (\{.+\});$", worker, re.MULTILINE)
    version = re.search(r"^const VERSION = '([0-9a-f]+)';$", worker, re.MULTILINE)
    if not manifest or not version:
        raise ValueError(f"{directory} is missing the offline manifest")
    raw = manifest[1]
    if f"{crc32(raw.encode()):x}" != version[1]:
        raise ValueError(f"Stale manifest in {directory}")
    entries = json.loads(raw)
    for name in ("main.dart.js", "index.html", "assets/AssetManifest.bin", "flutter_bootstrap.js"):
        if name not in entries:
            raise ValueError(f"Missing {name} in {directory}")
    return version[1], entries


def main() -> None:
    if git("status", "--porcelain").strip():
        raise SystemExit("Package from a clean Git checkout containing the tested code.")
    commit = git("rev-parse", "HEAD").decode().strip()
    out = ROOT / "build" / "exports"
    out.mkdir(exist_ok=True, parents=True)
    package = out / f"New-Age-preview-{commit[:8]}.zip"
    # Start with exactly the tracked revision, omitting caches, debug captures,
    # temporary exports, editor downloads and any user-created saves.
    buffer = io.BytesIO(git("archive", "--format=zip", f"--prefix={FOLDER}/", "HEAD"))
    versions = {}
    with ZipFile(buffer, "a", compression=ZIP_DEFLATED, compresslevel=6) as archive:
        for build in BUILDS:
            directory = ROOT / "build" / build
            version, entries = resources(directory)
            versions[build] = version
            for name in sorted([*entries, "sw.js"]):
                path = (directory / name).resolve()
                if not path.is_relative_to(directory.resolve()) or not path.is_file():
                    raise ValueError(f"Missing or invalid file in {build}: {name}")
                data = path.read_bytes()
                if name in entries and f"{crc32(data):x}" != entries[name]:
                    raise ValueError(f"Content changed after validation: {name}")
                if name.startswith("assets/assets/"):
                    source = name.removeprefix("assets/")
                    if f"{FOLDER}/{source}" not in archive.namelist():
                        raise ValueError(f"Untracked bundled asset: {source}")
                    if (ROOT / source).read_bytes() != data:
                        raise ValueError(f"Stale bundled asset: {source}")
                archive.writestr(f"{FOLDER}/build/{build}/{name}", data)
        if versions["web"] == versions["map-editor"]:
            raise ValueError("The campaign and map editor should be different builds")
        archive.writestr(f"{FOLDER}/BUILD.json", json.dumps({
            "edition": "New Age engine preview", "commit": commit, "offline": versions,
        }, indent=2) + "\n")
    with ZipFile(buffer) as archive:
        failed = archive.testzip()
        if failed:
            raise ValueError(f"Could not verify {failed}")
        for needed in ("Play.cmd", "MapEditor.cmd", "tool/play.mjs", "tool/offline_test/serve.mjs",
                       "LICENSE", "AUTHORS.md", "lib/main.dart", "docs/INTEGRATION.md"):
            archive.getinfo(f"{FOLDER}/{needed}")
    package.write_bytes(buffer.getvalue())
    digest = hashlib.sha256(package.read_bytes()).hexdigest()
    package.with_suffix(".zip.sha256").write_text(f"{digest}  {package.name}\n", encoding="ascii")
    print(f"{package} ({package.stat().st_size:,} bytes)")
    print(f"SHA-256 {digest}")


if __name__ == "__main__":
    main()
