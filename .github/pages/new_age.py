"""New Age release preflight. Run from the repository root with Python 3.11+."""
import argparse
import json
import os
from pathlib import Path
import re
import tempfile
from urllib.parse import quote
from urllib.request import Request, urlopen

from build import REPO, TEMPLATE, extract, prepare_web


def normalize(text):
    return text.replace("\r\n", "\n").strip()


def description(tag, asset):
    template = (TEMPLATE / "new-age-description.md").read_text(encoding="utf-8")
    return normalize(template.replace("@@TAG@@", quote(tag, safe=""))
                     .replace("@@ZIP@@", quote(asset, safe="")))


def api(path, raw=False):
    headers = {"Accept": "application/vnd.github.raw+json" if raw else "application/vnd.github+json"}
    if os.getenv("GH_TOKEN"):
        headers["Authorization"] = "Bearer " + os.environ["GH_TOKEN"]
    with urlopen(Request(f"https://api.github.com/repos/{REPO}/{path}", headers=headers),
                 timeout=30) as response:
        return response.read().decode("utf-8") if raw else json.load(response)


def changelog(tag):
    return api("contents/assets/changelog.md?ref=" + quote(tag, safe=""), raw=True)


def stable(releases):
    return sorted((r for r in releases if not r["draft"] and not r["prerelease"]
                   and r["tag_name"].lower().startswith("new-age-")),
                  key=lambda r: (r["published_at"], r["id"]), reverse=True)


def additions(current, previous):
    current, previous = normalize(current), normalize(previous)
    if not previous or not current.endswith("\n" + previous):
        raise ValueError("Prepend a new section to assets/changelog.md and keep earlier entries.")
    added = current[:-len(previous)].strip()
    if not re.match(r"^## +\S", added) or not re.search(r"^[-*] +\S", added, re.M):
        raise ValueError("Include a ## heading and a player-facing bullet in the new changelog.")
    if added in previous:
        raise ValueError("The new changelog section repeats an earlier entry.")
    return added


def check_release(releases, asset):
    current, previous = stable(releases)[:2]
    tag = current["tag_name"]
    if tag != asset["tag"] or normalize(current.get("body") or "") != description(tag, asset["asset"]):
        raise ValueError(f"{tag}: restore the standard New Age release description and ZIP link.")
    source = changelog(tag)
    additions(source, changelog(previous["tag_name"]))
    return source


def check_bundle(root, source):
    path = root / "assets/assets/changelog.md"
    if normalize(path.read_text(encoding="utf-8")) != normalize(source):
        raise ValueError("The playable ZIP has a stale in-game changelog. Rebuild before publishing.")
    if '"assets/assets/changelog.md"' not in (root / "sw.js").read_text(encoding="utf-8"):
        raise ValueError("Missing offline changelog entry.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("zip", type=Path)
    args = parser.parse_args()
    archive = args.zip
    match = re.fullmatch(r"New-Age-([0-9a-f]{7,40})\.zip", archive.name)
    if not match:
        parser.error("Expected New-Age-<commit>.zip")
    tag = "new-age-" + match[1]
    releases = stable(api("releases?per_page=100"))
    previous = next(r["tag_name"] for r in releases if r["tag_name"] != tag)
    source = Path("assets/changelog.md").read_text(encoding="utf-8")
    if normalize(changelog(tag)) != normalize(source):
        raise ValueError("The GitHub tag and local changelog differ.")
    added = additions(source, changelog(previous))
    with tempfile.TemporaryDirectory() as temp:
        root = Path(temp)
        extract(archive, "new-age", root)
        check_bundle(root, source)
        prepare_web("new-age", root)
    archive.with_suffix(".description.md").write_text(description(tag, archive.name) + "\n", encoding="utf-8")
    archive.with_name(archive.stem + "-CHANGELOG.md").write_text(added + "\n", encoding="utf-8")
    print(f"{tag} passed against {previous}. Review the generated description and changelog.")


if __name__ == "__main__":
    main()
