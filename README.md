# Liberal Crime Squad · Terra Vitae

**This is an independent, AI-made branch of Liberal Crime Squad: New Age.** We used OpenAI Codex to port SlatersQuest’s Terra Vitae 3.0.2 campaign to Dart and make it the default game on this branch.

This fork builds on New Age 1.5.6. The [Dart simulation](lib/terra/simulation.dart) runs Terra Vitae’s campaign, site encounters, politics and civil war. New Age’s Flutter console displays the 80 × 25 screen and passes input back to the game. The browser build works offline after its first successful installation.

[What changed in Update 3](CHANGELOG.md) · [Play Terra Vitae in your browser](https://brian-otten.github.io/lcs-new-age/terra-vitae/) · [Download the playable releases](https://github.com/Brian-Otten/lcs-new-age/releases)

## New Age fixes for Terra Vitae

The [campaign audit](docs/NEW_AGE_AUDIT.tsv) covers all 326 New Age pull requests through [#332](https://github.com/Brian-Otten/lcs-new-age/commit/99edc21b877845fd808749f76ab1007985aecd50). The first 312 were checked for Update 1. PRs #313–318 targeted Terra Vitae itself and shipped in Update 2. Update 3 covers #319–332, including two changes already present in the campaign. For the earlier selection of changes to the shared client and preview, see the [integration history](docs/INTEGRATION.md).

| Decision | PRs | Meaning |
| --- | ---: | --- |
| fixed | 147 | Adapted a fix or improvement to the active campaign, interface or release tools. Several PRs can share one implementation. |
| present | 101 | The existing campaign or shared client already covers the relevant behavior. |
| distinct | 66 | Terra Vitae uses different rules, data or controls. The audit explains what was retained. |
| unneeded | 12 | No corresponding feature or additional work in this edition. |

These are PR decisions. A single PR can involve several changes, and its original New Age code may use different rules. The port retains Terra Vitae's progression rates, campaign options, civil war, constitutional thresholds and 40705 save layout. Bug fixes can affect outcomes in situations such as an arrest, a repeated casualty or an overcrowded siege.

## Play

1. Extract the whole archive. With Node.js installed, double-click **Play.cmd** on Windows. The launcher opens [the game](http://127.0.0.1:18480/) in your default browser. Chrome and Edge are the recommended Windows browsers. Leave the local server window open.
2. Click the console if it needs keyboard focus. **N** opens New Game and **C** continues the current campaign. The game waits at the menu until you choose. **Esc** exits.
3. Follow the prompts. Press **W** to wait a day or **F** to choose a destination. **Page Up** and **Page Down** work alongside the configured page shortcuts. **X** at headquarters saves and quits. Wait for the closed message before closing the tab. Press **Enter** on that message to reopen the game.
4. To stop the local server, press **Ctrl+C** in its window.

You can click highlighted choices in supported menus, including setup, headquarters, equipment, travel, conversations and publishing. Keyboard input remains available throughout. Clicks outside marked choices only focus the console.

### Wait until next month

At headquarters, press **T** to run ordinary days up to the first of next month. Press **Esc** to stop between days. **W** still waits one day. The game keeps existing orders, applies normal costs and autosaves, and asks for decisions during the run. Resolve sieges and planned trips before starting.

The report covers the time since you pressed **T**. It groups routine notices, including sleeper reports, advance raid warnings and changes to laws. Each pollster’s latest survey is available on the report pages. Decisions, attacks and major losses still interrupt. Use **P** and **N** for more pages and **Enter** to return to headquarters. Completed and unavailable orders follow the usual rules.

### Main menu

| Key | Action |
| --- | --- |
| **C** | Continue the active campaign. |
| **L** | Load another campaign or manage backups. Select **Load**, then **C** at the title. |
| **N** | Set up a new campaign. Press **Enter** to proceed or **Esc** to cancel. |
| **I** | Import a Terra Vitae `.tvsave` file from the same pack. |
| **H** | View recorded high scores. |
| **V** | View recent changes. |
| **O** | Adjust the interface, music and tone, edit gameplay defaults, manage XML mods or open the map editor. |
| **M** | Manage Terra Vitae XML patches. Each active set has separate saves. |

Press **N** to choose campaign modes each time you start a game. **A–F** toggle Classic, Strong CCS, Nightmare, National LCS, Marathon and Stalinist modes. **Y** cycles your agenda, **W** civil war, **K** field learning and **M** movies. Press **Enter** to create your founder. **C** at the title resumes a saved game with its existing choices.

Use **O → I → F** to cycle between 100%, 150%, 200%, 250% and Fit to Window. The game remembers the panel size separately from the font size. Use **O → I → S** at the title for music and **O → G** to save gameplay defaults. From Campaign Modes, press **O** to open Gameplay Options for this campaign only. There, **5** opens Juice and combat rewards and **Q** lets you preselect childhood answers. Other questions appear during character creation, with stats, skills and other rewards below each answer. Click the answer or its rewards to choose it.

### Gameplay options

| Key | What you can change |
| --- | --- |
| **1** | Starting cash, medical debt, rations, LCS recognition and approval |
| **2** | All seven founder attributes before childhood bonuses |
| **3** | Skill XP, extra recruits, healing, shop prices, rent, medical bills, current attributes for XP and instant raid level-ups |
| **4** | Stealth, disguises, heat, prison time and capital sentencing |
| **5** | Juice gain, loss, attribute effects, recruitment, kill rewards and CCS victory |
| **5 → X** | Advanced Juice settings for courage, sieges, loyalty, hostages, sleepers, speeches, social checks, executions, founder Juice, separation and community service |
| **T** / **V** | Find a rule by name or ID / review changed rules |

Select a row, type a value and press **Enter**. In the value editor, **R** restores the standard value and **Esc** cancels the edit. In Gameplay Options, **R** resets the draft and keeps your campaign modes. Green values show changes. Press **Enter** to accept the draft.

Under **3**, choose **G** for attribute-based skill XP or **H** for instant raid level-ups. Both start off. Choose **A** for Off or **B** for On. Terra Vitae already scales XP by aptitude. **G** includes current Juice and blood loss in that calculation. **H** applies new levels to the active squad during a site visit and the escape, up to each training and attribute limit.

Under **5**, gains and losses scale once before recruiter shares. Rank thresholds stay fixed. Each activity uses its own reward limit. Update 2's global override is ignored when you load older preferences or saves.

Terra Vitae keeps its own defaults. Other kills use a target-based penalty, major enemies give no flat bonus and community service restores Juice up to zero. Set **5 → H** to **50**, **5 → I** to **25** and **5 → X → L** to **10** for New Age's values. Medical care starts free. At **100%**, care costs $100 per month in treatment. Pay all or part of the balance with **A**, or defer with **B**. Payments appear under purchases.

On other systems, run `node tool/play.mjs --open` from this folder. The launcher binds to the loopback address only. Use the same browser profile and port for each session. Opening the HTML file directly does not provide the storage and service worker environment the game needs.

## Saves

If a browser write fails, leave the tab open. Press **E** when offered to download the pending campaign, or **R** to retry. If another tab saved first, export before reloading. The game will keep refusing to overwrite the newer copy. In the backup manager, **Esc** cancels a restore. A damaged slot can be downloaded as raw `.dat` bytes for manual repair. Only a verified `.tvsave` can be restored directly.

The game uses the original version 40705 layout with optional data for custom rules and secret missions. Older saves use standard rules even if you've changed your defaults. Use this build to keep custom rules when saving again. The browser stores the campaign, scores and Terra Vitae record together in IndexedDB. When a new campaign first saves, the previous campaign moves to **L → Other campaigns**. A backup covers one campaign. An automatic recovery copy is available for a damaged active campaign.

Use **ManageSaves.cmd** or [Campaign backups](http://127.0.0.1:18480/saves.html) to download a `.tvsave` backup or the plain `TVRecord.txt` file. Quit the game first. Keep a backup before clearing site data, changing browser profiles or editing a pack. The restore tool checks the profile, file list, format and file digests, then asks before replacing data. It accepts backups exported by this fork. Standalone legacy desktop saves have not been certified across native compiler layouts.

## Edit and extend

Open **MapEditor.cmd** for the [standalone map editor](http://127.0.0.1:18477/). The editor works with all 14 supplied sites, the three White House floors and the original special IDs. Exporting a ZIP leaves the original maps untouched.

[Modding](docs/MODDING.md) explains how to add optional XML patches, shop tables, maps, music, lobbies, armies and startup settings without compiling game code. The stock edition loads the original files unchanged and adds a separate [animal table](terra/animals.xml).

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
