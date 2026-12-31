# Terra Vitae development fork

**The playable build is a New Age engine preview.** This local fork starts from Liberal Crime Squad New Age 1.5.6 at `a1a2112`. It includes selected technical fixes, optional XML packs, isolated campaign storage and a tested browser workflow. Its campaign still uses New Age’s rules, screens and content.

The Terra Vitae gameplay port is pending. No Terra Vitae campaign code, art or soundtrack is bundled. The preview does not load Terra Vitae binary saves. Keep original saves and make backups before trying any development build.

## Play on Windows

If a built copy is present, double-click **Play.cmd** and open [127.0.0.1:18474](http://127.0.0.1:18474/) in your browser. The launcher requires Node.js. Leave the console open while playing. Use Ctrl+C to stop the server. It listens only on this computer.

Click in the console to focus it, press N to start, and follow the on-screen prompts. At headquarters, X saves and returns to the title. C continues a saved game. For a first offline launch, let the page finish loading while the server is running.

Launch **MapEditor.cmd** for the separate [map editor](http://127.0.0.1:18477/). The editor opens a stock map without starting a campaign. Build it from source with `.\play.ps1 -Editor -BuildOnly`.

Profiles use a separate IndexedDB database and preference prefix. Use the same browser and port when returning to a game. Export backups from the save menu before clearing site data or changing profiles.

## Build from source

The verified toolchain is Flutter 3.47.7 with Dart 3.13.5 and Node.js 24.15.0. The PowerShell script uses the shared workspace SDK when present, otherwise `flutter.bat` must be on PATH. It restores the process environment on exit.

```powershell
.\play.ps1 -Rebuild
.\play.ps1 -BuildOnly -Test
.\play.ps1 -Pack empty -Rebuild
```

The first command builds and starts the stock preview. The second runs the analyzer and Flutter tests before building. The third builds a separate profile with a no-op pack. Add `-Offline` to resolve packages from an already populated cache. Use `-Port 18476` to select another stable browser origin.

For the local server, use the generated `build/web` directory. Opening `index.html` directly does not provide a web origin for storage and offline support.

## Verify the browser build

From the repository root, install the pinned test dependencies once. If Playwright browsers are not already available, install Chromium and WebKit in the same environment.

```powershell
npm.cmd ci --prefix tool/offline_test --ignore-scripts
.\tool\offline_test\node_modules\.bin\playwright.cmd install chromium webkit
```

Run the checks for each built profile.

```powershell
node tool/offline_test/run.mjs
node tool/offline_test/run.mjs empty
node tool/offline_test/run.mjs --editor
```

The runner uses temporary browser profiles. The stock checks cover offline loading, campaign creation, save and resume, day advancement, storage migration, backup and import, and keyboard focus in WebKit. The pack checks also simulate broken content before storage opens. Inspect screen captures in `build/verification`.

To reproduce the local package after verifying the campaign and editor, commit the tested source and run `python tool/package_preview.py` with Python 3.10 or later. This checks both precache manifests, bundles their files with the corresponding Git source, tests the ZIP and writes a checksum in `build/exports`. The archive excludes temporary browser profiles and build logs.

## Development notes

- [Content packs](docs/MODDING.md) explains the XML format, identifiers, compatibility and build flags.
- [Integration record](docs/INTEGRATION.md) identifies source PRs, upstream revisions and outstanding work.
- [Original New Age README](docs/NEW_AGE.md) preserves the upstream project description and instructions.
- [Authors](AUTHORS.md) and [license](LICENSE) apply to the included project. Other distributions have their own credits and terms.
