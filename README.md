# Liberal Crime Squad · Terra Vitae

**This is an independent, AI-made branch of Liberal Crime Squad: New Age.** We used OpenAI Codex to port SlatersQuest’s Terra Vitae 3.0.2 campaign to Dart and make it the default game on this branch.

This fork builds on New Age 1.5.6. The [Dart simulation](lib/terra/simulation.dart) runs Terra Vitae’s campaign, site encounters, politics and civil war. New Age’s Flutter console displays the 80 × 25 screen and passes input back to the game. The browser build works offline after its first successful installation.

[What changed in Update 1](CHANGELOG.md)

## New Age fixes for Terra Vitae

The [campaign audit](docs/NEW_AGE_AUDIT.tsv) covers all 312 pull requests through [New Age b65cfed](https://github.com/Brian-Otten/lcs-new-age/commit/b65cfed195334a63e0a261834eca050c15ed8143). It compares the default Terra Vitae campaign at e60be9d2 with each New Age change. For the earlier selection of changes to the shared client and preview, see the [integration history](docs/INTEGRATION.md).

| Decision | PRs | Meaning |
| --- | ---: | --- |
| fixed | 135 | Adapted a relevant fix or usability improvement to the active campaign. Several PRs can share one implementation. |
| present | 99 | The existing campaign or shared client already covers the relevant behavior. |
| distinct | 66 | Terra Vitae uses different rules, data or controls. The audit explains what was retained. |
| unneeded | 12 | No corresponding feature or additional work in this edition. |

These are PR decisions. A single PR can involve several changes, and its original New Age code may use different rules. The port retains Terra Vitae's progression rates, campaign options, civil war, constitutional thresholds and 40705 save layout. Bug fixes can affect outcomes in situations such as an arrest, a repeated casualty or an overcrowded siege.

## Play

1. Extract the whole archive. With Node.js installed, double-click **Play.cmd** on Windows. The launcher opens [the game](http://127.0.0.1:18480/) in your default browser. Chrome and Edge are the recommended Windows browsers. Leave the local server window open.
2. Click the console if it needs keyboard focus. At the title, **M** toggles music, **Esc** exits and **Space** starts or resumes. The supplied release labels itself v3.0 on the title screen.
3. Follow the prompts. Press **W** to wait a day or **F** to choose a destination. **Page Up** and **Page Down** work alongside the configured page shortcuts. **X** at headquarters saves and quits. Wait for the closed message before closing the tab. Press **Enter** on that message to reopen the game.
4. To stop the local server, press **Ctrl+C** in its window.

You can click highlighted choices in supported menus, including setup, headquarters, equipment, travel, conversations and publishing. Keyboard input remains available throughout. Clicks outside marked choices only focus the console.

On other systems, run `node tool/play.mjs --open` from this folder. The launcher binds to the loopback address only. Use the same browser profile and port for each session. Opening the HTML file directly does not provide the storage and service worker environment the game needs.

## Saves

If a browser write fails, leave the tab open. Press **E** when offered to download the pending campaign, or **R** to retry. If another tab saved first, export before reloading. The game will keep refusing to overwrite the newer copy. In the backup manager, **Esc** cancels a restore. A damaged slot can be downloaded as raw `.dat` bytes for manual repair. Only a verified `.tvsave` can be restored directly.

The game uses the original version 40705 binary layout. The browser stores its campaign, scores and Terra Vitae record together in IndexedDB. Terra Vitae controls when saves occur and when an ended campaign is removed. An automatic recovery copy is available for a damaged active campaign.

Use **ManageSaves.cmd** or [Campaign backups](http://127.0.0.1:18480/saves.html) to download a `.tvsave` backup or the plain `TVRecord.txt` file. Quit the game first. Keep a backup before clearing site data, changing browser profiles or editing a pack. The restore tool checks the profile, file list, format and file digests, then asks before replacing data. It accepts backups exported by this fork. Standalone legacy desktop saves have not been certified across native compiler layouts.

## Edit and extend

Open **MapEditor.cmd** for the [standalone map editor](http://127.0.0.1:18477/). The editor works with all 14 supplied sites, the three White House floors and the original special IDs. Exporting a ZIP leaves the original maps untouched.

[Modding](docs/MODDING.md) explains how to add optional XML patches, shop tables, maps, music, lobbies, armies and startup settings without compiling game code. The stock edition loads the supplied files unchanged.

## Development

- [Project handoff](docs/HANDOFF.md) summarizes this release, how to continue work and which compatibility limits remain.
- [Build and test](docs/BUILD.md) covers the toolchain, test targets and packaging.
- [Simulation guide](docs/SIMULATION.md) maps the Dart rules to their original source, describes save compatibility and explains how to replay an identical campaign in both implementations.
- [Integration record](docs/INTEGRATION.md) lists the 105 technical PRs selected from the New Age fork and explains which systems run in the default game.
- [Runtime and verification](docs/RUNTIME.md) documents the worker protocol, save boundaries, checks and known limits.
- [New Age comparison guide](docs/NEW_AGE.md) and [comparison packs](docs/NEW_AGE_PACKS.md) cover the optional New Age comparison build.

## Credits and source

The original game is by Tarn Adams and the Liberal Crime Squad community. Terra Vitae is by SlatersQuest. The supplied [3.0.2 distribution](https://dffd.bay12games.com/file.php?id=8634) is recorded in [the import manifest](terra/SOURCE.json). New Age is by Ashley S. Fox and its contributors. This fork is independent of those upstream projects.

Retain the original notices and credits. Read [Terra Vitae’s authors](terra/AUTHORS), [its copying terms](terra/COPYING), [art and music credits](terra/art/licenses.txt), [New Age authors](AUTHORS.md), [its license](LICENSE), [Roboto](fonts/Roboto-LICENSE.txt) and [optional codec notices](terra/platform/vendor/README.md). The distribution page also records the author’s conditions for sharing the mod.
