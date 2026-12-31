# Building and testing Terra Vitae

The packaged game and editor already contain their browser builds. Running either launcher requires Node.js and a browser. Building an optional content pack from the installed game adds Python. See [the player guide](../README.md) for normal use and [the pack format](MODDING.md) for data changes.

## From source on Windows

Use a short checkout path if your machine has a file path limit. These are the versions used in this workspace.

| Tool | Purpose |
| --- | --- |
| Git | Checkout, review and package a tested revision |
| Flutter 3.47.7 with Dart 3.13.5 | Flutter web client, editor and Dart tests |
| Python 3.11 or newer | Build driver, data checks, staging and packaging. These use the standard library. |
| Emscripten 4.0.23 | Original C++ game and platform adapter |
| Node.js 24.15.0 | Launcher, headless simulations and browser test driver |
| Playwright and pngjs from `tool/offline_test/package-lock.json` | Optional rendered browser tests |

Activate the Emscripten SDK in the shell that runs the build. The driver accepts `em++` on PATH or the absolute path to the compiler driver in `TV_EMXX`. For a Python driver set `TV_EMXX` to `em++.py` and keep the SDK's `EM_CONFIG`. This workspace can also use its existing sibling Flutter and Emscripten installs. Compilers and user profiles are excluded from release archives.

From the project directory in PowerShell, run

```powershell
.\play.ps1 -BuildOnly -Test
.\play.ps1 -BuildOnly -Editor
```

The first command resolves the locked packages, regenerates Dart sources, builds the C++ game, analyzes Dart, runs Flutter tests, builds the Terra Vitae console, stages the data, checks provenance and runs simulation and content tests. The editor uses a separate Flutter entry point. Add `-Offline` when the Flutter packages are cached. Use `-Rebuild` to refresh an installed edition before launching. Rebuild away from a running game or close it first.

| Launcher argument | Build output | Default port |
| --- | --- | --- |
| None | `build/terra-web` | 18480 |
| `-Pack example` | `build/terra-web-example` | 18481 |
| `-Editor` | `build/map-editor` | 18477 |
| `-Preview` | `build/web` | 18474 |
| `-Preview -Pack empty` | `build/web-empty` | 18475 |

The comparison build is New Age's Dart campaign. Plain `flutter build web` selects that entry point and omits the Terra Vitae worker and content. For Terra Vitae use the supplied build script or the explicit targets below.

## Individual build steps

Run these in the repository root with the toolchain on PATH. Use an absolute Flutter output directory, particularly on Windows. The commands below use PowerShell syntax. `dart` must be Flutter's bundled Dart SDK. On Windows the direct executable under `bin/cache/dart-sdk/bin` also avoids desktop plugin setup for these web targets.

```powershell
dart pub get --enforce-lockfile
dart run build_runner build
python tool/build_terra.py -j 4
flutter build web --no-pub --no-wasm-dry-run --target=lib/terra/main.dart "--output=$PWD/build/terra-web"
python tool/stage_terra.py build/terra-web
python tool/check_terra_source.py build/terra-web
dart --packages=.dart_tool/package_config.json tool/inject_service_worker.dart build/terra-web
flutter build web --no-pub --no-wasm-dry-run --target=lib/map_editor/main.dart "--output=$PWD/build/map-editor"
python tool/stage_terra.py build/map-editor --editor
dart --packages=.dart_tool/package_config.json tool/inject_service_worker.dart build/map-editor
```

The compiler uses the original `terra/src/Makefile.am` translation units, plus the C++ platform files. Object stamps cover the compiler version, flags, source and headers. Link stamps prevent unnecessary relinking. Per-unit diagnostics live under `build/terra-obj`. `--compile-only` ends after object generation. `--debug` keeps readable names and stack checks in `build/terra-debug`. Use `TV_DEBUG=1` with Node tests for that variant. The staging command always selects the normal release pair in `build/terra`.

## Automated checks

```powershell
dart analyze lib test tool
flutter test --no-pub --concurrency=2 -r expanded
python tool/test_terra_content.py
python tool/check_terra_source.py build/terra-web
node tool/offline_test/terra_campaign.cjs 65 d a d
node tool/offline_test/terra_armies.cjs
node tool/offline_test/terra_save_errors.cjs
node tool/offline_test/terra_routes.cjs --siege
node tool/offline_test/terra_locations.cjs
node tool/offline_test/terra_activity.cjs
node tool/offline_test/terra_paging.cjs
node tool/offline_test/terra_map.cjs
node tool/offline_test/terra_monthly.cjs
dart --packages=.dart_tool/package_config.json tool/inject_service_worker.dart build/terra-web --check
```

The campaign driver's arguments are maximum waits, advanced menu keys, founder answer and civil war keys. An active siege naturally stops waiting. `TV_TRACE=1` prints each prompt. `TV_TEST_DATA` selects the staged data directory for the campaign driver. `node tool/terra_console.cjs " "` runs the first two screens. Set `TV_TEST_SAVE` only to a disposable directory when inspecting test files.

### Checking simulation changes

Before editing the game, keep the old `simulation.js` and matching `simulation.wasm` together in a separate directory such as `build/reference`. After rebuilding, run `node tool/offline_test/terra_compare.cjs build/reference 120`. This creates three campaigns in the old build, resumes each identical checkpoint in both builds, and compares every prompted frame, cursor, music event, campaign record, political state and random state. It then loads both outputs into the new build and compares the entire re-saved files. Add `--exact` to also require byte identity before reload. Historical builds can contain different unused bytes in fixed-width records.

For diagnostic builds run `python tool/build_terra.py --checked`. On Node 24, set `$env:TV_CHECKED='1'` and use `node --experimental-wasm-jspi tool/offline_test/terra_map.cjs` or the other simulation tests above. Check the log for runtime diagnostics as well as the exit code. Clear the variable before testing a release. The diagnostic module is separate from the browser game.

### Browser tests

Install the optional test dependencies once. These tests use private browser profiles and loopback ports. They leave screenshots under `build/verification`.

```powershell
Push-Location tool/offline_test
npm ci
npx playwright install chromium webkit
Pop-Location
node tool/offline_test/run.mjs --extended
node tool/offline_test/run.mjs --editor
```

The standard game test uses Chromium. `--extended` adds a nested URL, the fallback decoder and WebKit. `--terra example` tests a data-only build that retains the normal founder and travel routes. `--preview` and `--preview empty` exercise the optional comparison builds. Those must be built separately. See [runtime checks](RUNTIME.md) for coverage and platform limitations.

## Packaging

Build and check the game and editor in the same clean Git revision. Run `python tool/package_game.py`. It verifies source hashes, both offline manifests, every bundled resource checksum and ZIP integrity, then writes the archive and SHA-256 file under `build/exports`. The ZIP contains the tracked source and both runnable builds. Generated Dart sources, development caches, browser state and user save data stay out of the package. `BUILD.json` records the source commit and both cache versions.

To test a package, extract it to a new directory and run `node tool/play.mjs --stock 18490` there. A separate port keeps the test profile apart from normal play. The comparison build is available from source.
