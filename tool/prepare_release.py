"""Prepare independent Terra Vitae release notes and verify the packaged changelog."""

import argparse
import hashlib
import json
from pathlib import Path
import re
from zipfile import ZipFile

from package_game import FOLDER, git


def additions(current: str, previous: str) -> tuple[str, str]:
    title, history = previous.strip().split("\n", 1)
    first, body = current.strip().split("\n", 1)
    if first != title or not body.endswith("\n" + history.strip()):
        raise ValueError("Keep the full previous Terra Vitae changelog below the new entry.")
    entry = body[:-len(history.strip())].strip()
    match = re.match(r"## [^\n]*\b(Update \d+)\b", entry)
    if (
        not match
        or not re.search(r"^- \S", entry, re.M)
        or re.search(r"^## [^\n]*\b" + match[1] + r"\b", history, re.M)
    ):
        raise ValueError("Add player-facing bullets under a new Update number.")
    return match[1], entry


def prepare(archive: Path, previous: dict) -> None:
    old = previous["tagName"]
    if not re.fullmatch(r"terra-vitae-3\.0\.2-new-age-[0-9a-f]{8}", old):
        raise ValueError("Use the previous stable Terra Vitae tag.")
    commit = git("rev-parse", "HEAD").decode().strip()
    if archive.name != f"Terra-Vitae-3.0.2-New-Age-{commit[:8]}.zip":
        raise ValueError("Package name must match HEAD.")
    expected = archive.with_suffix(".zip.sha256").read_text().split()[0]
    with archive.open("rb") as stream:
        if hashlib.file_digest(stream, "sha256").hexdigest() != expected:
            raise ValueError("Playable archive checksum mismatch.")
    tag = archive.stem.lower()
    with ZipFile(archive) as package:
        if json.loads(package.read(f"{FOLDER}/BUILD.json"))["commit"] != commit:
            raise ValueError("Package commit differs from HEAD.")
        current = git("show", "HEAD:CHANGELOG.md").decode()
        if package.read(f"{FOLDER}/CHANGELOG.md").decode().replace("\r\n", "\n") != current:
            raise ValueError("The package contains a stale changelog.")
        update, entry = additions(current, git("show", old + ":CHANGELOG.md").decode())
        worker = package.read(f"{FOLDER}/build/terra-web/terra/simulation.js")
        if ("CHANGELOG   /   " + update.upper()).encode() not in worker:
            raise ValueError("Check V at the title screen and rebuild the campaign.")
    root = "https://github.com/Brian-Otten/lcs-new-age/releases/download"
    old_url = f"{root}/{old}/Terra-Vitae-3.0.2-New-Age-{old[-8:]}.zip"
    body = previous["body"]
    if body.count(old_url) != 1:
        raise ValueError("Could not identify one playable download in the previous description.")
    description = body.replace(old_url, f"{root}/{tag}/{archive.name}")
    archive.with_suffix(".description.md").write_text(description, encoding="utf-8", newline="\n")
    log = f"# Terra Vitae changelog\n\n{entry}\n"
    archive.with_name(archive.stem + "-CHANGELOG.md").write_text(log, encoding="utf-8", newline="\n")
    print(f"{update} verified for {tag}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path)
    parser.add_argument("previous", type=Path, help="GitHub release JSON with tagName and body")
    args = parser.parse_args()
    prepare(args.archive, json.loads(args.previous.read_text(encoding="utf-8-sig")))
