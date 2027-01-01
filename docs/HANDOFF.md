# Terra Vitae 3.0.2 on New Age

The default game runs the Terra Vitae campaign in Dart. The same campaign runs on the Dart VM and as compiled JavaScript in a browser worker. New Age supplies the Flutter console, keyboard definitions, offline client and map editor. The original New Age campaign is available separately through `-Preview`.

## Play or resume

1. Extract the entire ZIP into its own folder. With Node.js installed, open **Play.cmd**. The game uses [127.0.0.1 on port 18480](http://127.0.0.1:18480/). A browser that still shows a previously cached edition may need all game tabs closed and the launcher reopened after the local update installs.
2. Press **N** for campaign setup or **C** to resume. **O → G** edits new game defaults. **L** opens the save manager. At headquarters, **W** advances a day and **F** selects a destination. Press **X** at headquarters to save and quit. Wait for the closed message.
3. Use **ManageSaves.cmd** to export a backup before moving an existing campaign. The previous browser release and this release use the same stock profile, port and 40705 format. Stay in the same browser profile to continue directly. To change computers, download a `.tvsave` file and restore it from [Campaign backups](http://127.0.0.1:18480/saves.html).
4. Open **MapEditor.cmd** for the [map editor](http://127.0.0.1:18477/). The editor exports files separately. The [pack guide](MODDING.md) explains how to play edited maps and keep stock saves separate.

The ZIP contains both browser builds and their source. It excludes personal saves, development caches and the compiled C++ reference. `BUILD.json` in the extracted folder identifies the Git revision and both offline versions. The adjacent `.zip.sha256` file records the archive checksum.

## Continue development

The local branch is `terra-vitae`. The previous C++ browser release was `db08b880`. Keep that archive as a fallback. Only one server can own the stock port at a time.

| Revision | Changes |
| --- | --- |
| `665f7bc` | Corrected C++ reference, repeatable seeds and fixed record widths |
| `8937ee0` | Dart campaign, shared key definitions, browser worker entry point and VM checks |
| `d038693` | Default browser integration, game packaging, stock and pack builds and comparison tools |

| What to change | Where to start |
| --- | --- |
| Campaign behavior | [Dart library](../lib/terra/simulation.dart), [campaign state](../lib/terra/simulation/campaign.dart) and [rule directory](SIMULATION.md) |
| Saves, timing and player input | [Save layout](../lib/terra/simulation/runtime/save.dart), [session](../lib/terra/simulation/runtime/session.dart) and [browser storage](../terra/platform/storage.js) |
| Display and delivery | [Flutter client](../lib/terra/main.dart), [worker](../lib/terra/worker.dart) and [build instructions](BUILD.md) |
| Stock content and provenance | [Import manifest](../terra/SOURCE.json), [content overlay rules](MODDING.md) and [integration history](INTEGRATION.md) |

Edit the Dart source directly. The campaign needs no translation step. Run `./play.ps1 -BuildOnly -Test` from the project root to rebuild and check the game. Use `./play.ps1 -BuildOnly -Editor` for the editor. Add `-Offline` with a populated dependency cache. A plain Flutter build targets the separate New Age preview.

The optional C++ build is useful when comparing rule changes. It includes the documented repairs for invalid memory reads, save padding and clipped text. See [runtime behavior](RUNTIME.md) for what changed and [comparison instructions](SIMULATION.md) for reproducing a decision from the same seed. No external publication is part of this handoff. Retain the [credits and notices](../README.md#credits-and-source).

## Historical checks for the original port

| Area | Result |
| --- | --- |
| Source | Dart analysis found no issues. All 351 Flutter tests passed, including 11 direct Terra Vitae simulation checks. All 10 content tests passed. |
| Game data | Verified the 127 supplied assets, 56 staged simulation inputs and 36 recordings. |
| Seeded comparisons | All 49 runs matched the corrected C++ reference across 12,194 prompts, 109,960 terminal frames and 5,691 save writes. The runs covered 16 campaigns, 15 cross-loads and 18 routes including recruitment, combat, a bank visit and a siege. |
| Campaigns | Three independently generated campaigns ran for 65 waits each against the corrected C++ reference. Each final save matched byte for byte. |
| Browser | Chromium passed from the root and a subdirectory, using both the native audio path and the fallback decoder. WebKit passed the gameplay and offline checks. The Windows runner decoded the recordings to PCM but could not verify playback. |
| Saves | Verified offline backup export and restore, profile isolation, stale-window rejection, recovery and endgame deletion. The loader rejected 12 damaged or incompatible inputs before writing. |
| Editor and packs | The editor opened offline, round-tripped the Bank ZIP and retained the map after an invalid import. The example content pack ran from the installed game and passed its browser checks. |

The longest campaign advanced 1,470 days. A separate campaign reached a constitutional vote and ended after 1,430 days, including the statistics screen, high-score write and removal of the active save. These checks cover selected playthroughs. They cannot establish identical behavior for every choice, encounter, campaign outcome or third-party pack.

## Compatibility boundaries

The previous browser edition sometimes wrote unused memory into save padding. Three campaigns from that release, covering a single city, civil war and multiple members, matched Dart for 65 waits each. The raw files differed. Loading and saving both sides through Dart produced identical files, including the monthly record. This check covers the earlier browser format. Historical desktop compiler layouts and arbitrary mod combinations are unverified.

The supplied game has incomplete end messages for some civil-war outcomes and unresolved stock weapon references. The port retains that content and the original balance. The validator reports these inherited references separately from errors introduced in a new pack.
