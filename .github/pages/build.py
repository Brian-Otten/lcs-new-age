"""Assemble the launcher and both released web builds with Python 3.11+ and gh."""

import hashlib
import html
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
from urllib.error import URLError
from urllib.parse import quote
from urllib.request import urlopen
import zipfile
import zlib


REPO = "Brian-Otten/lcs-new-age"
PAGES = "https://brian-otten.github.io/lcs-new-age/"
TEMPLATE = Path(__file__).parent
OUTPUT = Path("public")
BUILDS = {"new-age": "build/web/", "terra-vitae": "build/terra-web/"}


def latest(releases):
    selected = {}
    for release in sorted(releases, key=lambda r: (r["published_at"] or "", r["id"]), reverse=True):
        if release["draft"] or release["prerelease"]:
            continue
        tag = release["tag_name"]
        for game in BUILDS:
            if game in selected or not tag.lower().startswith(game + "-"):
                continue
            assets = [a for a in release["assets"] if a["name"].lower().endswith(".zip")
                      and a["name"].lower().startswith(game + "-")]
            if len(assets) != 1 or assets[0]["state"] != "uploaded" or not assets[0].get("digest"):
                raise ValueError(f"{tag}: expected one uploaded {game}-*.zip with a GitHub digest")
            asset = assets[0]
            selected[game] = dict(tag=tag, asset=asset["name"], id=asset["id"], digest=asset["digest"])
    if selected.keys() != BUILDS.keys():
        raise ValueError("A published release is required for each game")
    return selected


def unchanged(selected):
    try:
        # Use a fresh URL so a cached manifest cannot mask a new release.
        with urlopen(PAGES + "releases.json?run=" + os.environ["GITHUB_RUN_ID"], timeout=15) as page:
            return json.load(page) == selected
    except (URLError, ValueError, TimeoutError):
        return False


def download(asset, target):
    with target.open("wb") as stream:
        subprocess.run(["gh", "api", "-H", "Accept: application/octet-stream",
                        f"repos/{REPO}/releases/assets/{asset['id']}"], stdout=stream, check=True)
    with target.open("rb") as stream:
        digest = hashlib.file_digest(stream, "sha256").hexdigest()
    if "sha256:" + digest != asset["digest"]:
        raise ValueError(f"SHA-256 mismatch for {asset['asset']}")


def child(root, name):
    if not name or "\\" in name or name.startswith("/") or ".." in name.split("/"):
        raise ValueError(f"Invalid website path: {name!r}")
    return root / name


def extract(archive, game, root):
    web = BUILDS[game]
    credits = ["LICENSE", "AUTHORS.md"]
    if game == "terra-vitae":
        credits += ["terra/AUTHORS", "terra/COPYING"]
    with zipfile.ZipFile(archive) as package:
        entries = [n for n in package.namelist() if n.endswith("/" + web + "index.html")]
        if len(entries) != 1:
            raise ValueError(f"{game}: expected a single {web}index.html")
        project = entries[0].removesuffix(web + "index.html")
        for entry in package.infolist():
            if entry.is_dir():
                continue
            if entry.filename.startswith(project + web):
                name = entry.filename.removeprefix(project + web)
                if name == ".last_build_id" or name.endswith(".symbols"):
                    continue
            elif entry.filename in [project + credit for credit in credits]:
                name = entry.filename.removeprefix(project)
            else:
                continue
            target = child(root, name)
            target.parent.mkdir(parents=True, exist_ok=True)
            with package.open(entry) as source, target.open("xb") as dest:
                shutil.copyfileobj(source, dest)

    required = credits + ["index.html", "main.dart.js", "sw.js", "flutter_bootstrap.js"]
    if game == "terra-vitae":
        required += ["saves.html", "terra/simulation.js", "terra/worker.js",
                     "terra/content.json", "terra/art/licenses.txt"]
    for name in required:
        if not (root / name).stat().st_size:
            raise ValueError(f"{game}: empty {name}")


def crc(data):
    return format(zlib.crc32(data), "x")


def prepare_web(game, root):
    index = root / "index.html"
    worker = root / "sw.js"
    js = worker.read_bytes().decode()
    manifest = re.search(r"^const RESOURCES = (.*);", js, re.M)
    version = re.search(r"^const VERSION = '[0-9a-f]+';", js, re.M)
    if not manifest or not version:
        raise ValueError(f"{game}: unknown service worker format")
    resources = json.loads(manifest[1])
    if not {"index.html", "main.dart.js"} <= resources.keys():
        raise ValueError(f"{game}: incomplete offline manifest")
    for name, checksum in resources.items():
        if crc(child(root, name).read_bytes()) != checksum:
            raise ValueError(f"{game}: bad offline checksum for {name}")

    # Both games share an origin. Keep each worker inside its own path and cache.
    page = index.read_bytes().replace(b'<base href="/">', b'<base href="./">')
    if b'<base href="./">' not in page:
        raise ValueError(f"{game}: expected a relative base URL")
    index.write_bytes(page)
    resources["index.html"] = crc(page)
    if game == "new-age":
        js = js.replace("const CACHE_PREFIX = 'lcs-new-age-';",
                        "const CACHE_PREFIX = 'lcs-new-age-' + encodeURIComponent(self.registration.scope) + ':';")
        js = re.sub(r"const LEGACY_CACHES =\s*\[.*?\];", "const LEGACY_CACHES = [];", js, flags=re.S)
        for name in ("LICENSE", "AUTHORS.md"):
            resources[name] = crc((root / name).read_bytes())
    if not re.search(r"const CACHE_PREFIX =[^;]*encodeURIComponent\(self.registration.scope\)", js):
        raise ValueError(f"{game}: cache scope missing")
    updated = json.dumps(resources, sort_keys=True, ensure_ascii=False, separators=(",", ":"))
    js = js.replace(manifest[0], f"const RESOURCES = {updated};")
    js = js.replace(version[0], f"const VERSION = '{crc(updated.encode())}';")
    worker.write_bytes(js.encode())


def launcher(selected):
    page = (TEMPLATE / "index.html").read_text(encoding="utf-8")
    for game, asset in selected.items():
        tag = asset["tag"]
        label = tag[len(game) + 1:].replace("-new-age-", " · ")
        page = page.replace(f"@@{game}-tag@@", quote(tag, safe=""))
        page = page.replace(f"@@{game}-label@@", html.escape(label))
    (OUTPUT / "index.html").write_text(page, encoding="utf-8")
    for art in ("capitol.svg", "frontier.svg"):
        shutil.copyfile(TEMPLATE / art, OUTPUT / art)
    (OUTPUT / "releases.json").write_text(json.dumps(selected, indent=2) + "\n", encoding="utf-8")


def main():
    from new_age import check_bundle, check_release

    pages = json.loads(subprocess.check_output(
        ["gh", "api", "--paginate", "--slurp", f"repos/{REPO}/releases?per_page=100"]))
    releases = [r for page in pages for r in page]
    selected = latest(releases)
    source = check_release(releases, selected["new-age"])
    print(json.dumps(selected, indent=2))
    if os.environ.get("GITHUB_EVENT_NAME") != "workflow_dispatch" and unchanged(selected):
        print("Both published releases are already live.")
        return
    OUTPUT.mkdir()
    with tempfile.TemporaryDirectory() as temp:
        for game, asset in selected.items():
            archive = Path(temp) / (game + ".zip")
            download(asset, archive)
            extract(archive, game, OUTPUT / game)
            if game == "new-age":
                check_bundle(OUTPUT / game, source)
            prepare_web(game, OUTPUT / game)
    launcher(selected)
    with open(os.environ["GITHUB_OUTPUT"], "a") as output:
        print("publish=true", file=output)


if __name__ == "__main__":
    main()
