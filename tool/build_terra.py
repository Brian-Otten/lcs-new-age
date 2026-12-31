"""Build the Terra Vitae simulation from its original translation-unit list."""

from __future__ import annotations

import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
UPSTREAM = Path("terra/src")
PLATFORM = Path("terra/platform")
OUT = Path("build/terra")
BUILD = Path("build/terra-obj")
SDK = ROOT.parent / ".local/terra-sdk/install"


def compiler() -> list[str]:
    if os.environ.get("TV_EMXX"):
        tool = os.environ["TV_EMXX"]
    elif (SDK / "emscripten/em++.py").is_file():
        tool = str(SDK / "emscripten/em++.py")
        os.environ["EM_CONFIG"] = str(SDK / "local.emscripten")
    else:
        tool = shutil.which("em++") or ""
    if not tool:
        raise SystemExit("Install Emscripten 4.0.23 or set TV_EMXX to em++.")
    return [sys.executable, tool] if tool.lower().endswith(".py") else [tool]


def translation_units() -> list[Path]:
    listing = (UPSTREAM / "Makefile.am").read_text(encoding="utf-8")
    files = [UPSTREAM / name for name in re.findall(r"[\w/]+\.cpp", listing)]
    if not files or len(files) != len(set(files)):
        raise ValueError("Invalid source list in terra/src/Makefile.am")
    return files + sorted(PLATFORM.glob("*.cpp"))


def run() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("-j", "--jobs", type=int, default=min(4, os.cpu_count() or 1))
    parser.add_argument(
        "--debug", action="store_true", help="Keep function names, assertions and stack checks"
    )
    parser.add_argument("--compile-only", action="store_true")
    parser.add_argument(
        "--checked",
        action="store_true",
        help="Build a separate instrumented simulation for campaign regression tests",
    )
    args = parser.parse_args()
    if args.jobs < 1:
        parser.error("--jobs must be positive")
    if args.checked:
        args.debug = True
    os.chdir(ROOT)
    os.environ["EMCC_CORES"] = str(args.jobs)
    os.environ["BINARYEN_CORES"] = str(args.jobs)
    compiler_cmd = compiler()
    version = subprocess.check_output(compiler_cmd + ["--version"]).splitlines()[0]
    print(version.decode(), flush=True)
    optimize = "-O1" if args.debug else "-O2"
    # JS exception trampolines would add non-suspendable frames to the
    # instrumented VM's stack. Use native WebAssembly exceptions there.
    exceptions = "-fwasm-exceptions" if args.checked else "-fexceptions"
    common = [
        "-std=gnu++14",
        "-Iterra/platform",
        "-Iterra/src",
        exceptions,
        "-Wno-deprecated-declarations",
        "-Wno-invalid-source-encoding",
        "-ferror-limit=12",
        "-Wno-narrowing",
        optimize,
    ]
    if args.debug:
        common += ["-g2", "-fno-omit-frame-pointer"]
    checks = (
        ["-fsanitize=undefined", "-fno-sanitize=unsigned-integer-overflow"] if args.checked else []
    )
    common += checks
    out = BUILD / ("checked" if args.checked else "debug" if args.debug else "release")
    output = (
        Path("build/terra-checked")
        if args.checked
        else Path("build/terra-debug")
        if args.debug
        else OUT
    )
    out.mkdir(parents=True, exist_ok=True)
    output.mkdir(parents=True, exist_ok=True)
    common_key = sha256(version + repr(common).encode())
    for directory in (UPSTREAM, PLATFORM):
        for header in sorted(directory.rglob("*.h")):
            common_key.update(header.as_posix().encode())
            common_key.update(header.read_bytes())

    def compile_source(source: Path) -> tuple[Path, bool]:
        target = out / (source.relative_to("terra").as_posix().replace("/", "_") + ".o")
        stamp = target.with_suffix(".sha256")
        stamp_key = common_key.copy()
        stamp_key.update(source.read_bytes())
        key = stamp_key.hexdigest()
        if target.is_file() and stamp.exists() and stamp.read_text() == key:
            return target, True
        result = subprocess.run(
            compiler_cmd + [*common, "-c", str(source), "-o", str(target)],
            capture_output=True,
            check=False,
        )
        target.with_suffix(".log").write_bytes(result.stdout + result.stderr)
        if result.returncode:
            print(f"FAILED {source}", flush=True)
            return target, False
        stamp.write_text(key, encoding="ascii")
        print(f"Compiled {source}", flush=True)
        return target, True

    with ThreadPoolExecutor(max_workers=args.jobs) as executor:
        results = list(executor.map(compile_source, translation_units()))
    failed = [p for p, ok in results if not ok]
    if failed:
        for path in failed[:6]:
            print(path.with_suffix(".log").read_text(encoding="utf-8", errors="replace")[:2000])
        raise SystemExit(f"{len(failed)} compile errors. See {out} for diagnostics.")
    print(f"{len(results)} translation units ready.", flush=True)
    if args.compile_only:
        return
    link = [
        optimize,
        exceptions,
        "-sALLOW_MEMORY_GROWTH=1",
        "-sINITIAL_MEMORY=67108864",
        "-sSTACK_SIZE=8388608",
        "-sEXIT_RUNTIME=1",
        "-sFORCE_FILESYSTEM=1",
        "-sMODULARIZE=1",
        "-sEXPORT_NAME=createTerra",
        "-sENVIRONMENT=worker,node",
        "-sEXPORTED_RUNTIME_METHODS=ccall,FS,ENV",
    ]
    if args.checked:
        # Instrumented C++ includes millions of extra instructions. Use the
        # test VM's promise integration instead of rewriting every check for
        # Asyncify. The distributed browser build uses portable Asyncify.
        link += ["-sJSPI=1"]
    else:
        link += ["-sASYNCIFY=1", "-sASYNCIFY_STACK_SIZE=2097152"]
    if args.debug:
        link.extend(["-g2", "-sASSERTIONS=1", "-sSTACK_OVERFLOW_CHECK=2"])
    link += checks
    destination = output / "simulation.js"
    link_key = sha256(version + repr(link).encode())
    for path, _ in results:
        link_key.update(path.name.encode())
        link_key.update(path.with_suffix(".sha256").read_bytes())
    stamp = output / "simulation.sha256"
    required = (destination, destination.with_suffix(".wasm"))
    if (
        stamp.is_file()
        and all(p.is_file() and p.stat().st_size for p in required)
        and stamp.read_text() == link_key.hexdigest()
    ):
        print(f"Already up to date: {destination}")
        return
    # Stage a complete pair. A failed/interrupted link should not truncate
    # the working simulation used by later tests or data-only builds.
    with tempfile.TemporaryDirectory(dir=out) as folder:
        pending = Path(folder) / destination.name
        subprocess.run(
            compiler_cmd + [str(p) for p, _ in results] + link + ["-o", str(pending)], check=True
        )
        for path in reversed(required):
            (pending.parent / path.name).replace(path)
    stamp.write_text(link_key.hexdigest(), encoding="ascii")
    print(
        f"Built {destination} with {destination.with_suffix('.wasm').stat().st_size:,} bytes of WebAssembly."
    )


if __name__ == "__main__":
    run()
