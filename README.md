# Liberal Crime Squad: New Age

**This is an AI-made branch of Liberal Crime Squad: New Age.** We use OpenAI Codex to write fixes and regression tests for this independent fork. Ashley S. Fox and the New Age contributors created the game this branch builds on.

If you have the playable ZIP, extract it and start **Play New Age.cmd**. The launcher serves the game at [127.0.0.1:18471](http://127.0.0.1:18471/). Use the same browser profile and address to see your existing saves.

## What's changed on main

Our focus is on keeping long campaigns playable.

- **Saves** — If a campaign fails to load, you can still export it from the save manager. Importing a backup asks for confirmation before replacing existing progress.
- **Combat and chases** — A fighter who takes out an earlier target in the turn order no longer gets a second turn. If a driver goes down, a capable passenger can take over before the next maneuver.
- **Controls** — You can click more of the choices in shops, squad menus and the save manager. The console also recognizes Page Up, Page Down and the number pad's Enter key.

### Wait until next month

At headquarters, press **T** to run ordinary days up to the first of next month. Press **Esc** to stop between days. **W** still waits one day. The game keeps existing orders, applies normal costs and autosaves, and asks for decisions during the run. Resolve sieges and planned trips before starting.

The report covers the time since you pressed **T**. It groups routine notices, including sleeper reports, advance raid warnings and changes to laws. Decisions, attacks and major losses still interrupt. Use **P** and **N** for more pages and **Enter** to return to headquarters. Completed and unavailable orders follow the usual rules.

## Custom campaigns

Choose **N** to set the starting world, founder, economy and difficulty. Press **3** for [Growth and economy](mods/README.md#skill-growth). **G** scales skill XP with the governing attribute. **H** lets squad members level up repeatedly during a raid and use new levels on the next roll. Both options start off.

Press **5** for [Juice and combat rewards](mods/README.md#juice-and-ranks). **T** searches the major rules. **D** lists the default scenario and any scenarios added by XML mods. Use **O → G** to save future defaults. You can also import [a sample campaign](mods/head_start.json).

For [advanced settings](mods/README.md#advanced-settings), edit `gameplay.ini` beside **Play New Age.cmd** or in the deployed web root. Remove the leading `;` from a setting, change the number and reopen **N**. Active entries override presets and XML for new campaigns. Existing campaigns keep their own rules. See the [template](web/gameplay.ini) and [full rule reference](mods/RULES.md).

Press **M** at the title screen to load XML without rebuilding. Use **M → S → 1 → Enter** to try [Neighborhood Exchange](mods/neighborhood.xml), **M → I** to import your own files or **M → X** to download the stock tables and [modding guide](mods/README.md). Export your mod library with **M → K → E** before switching browsers or moving to a different address. Saves and campaign presets are separate.

## Run from source

With Flutter and Chrome installed, run these commands from the repository root on the `main` branch.

```sh
flutter pub get
dart run build_runner build
flutter run -d chrome
```

## Reporting a bug

Please include the branch and commit you played, your browser or operating system, and the steps that triggered the problem. For a campaign bug, the in-game date and what your squad was doing can help us reproduce it.

See `AUTHORS.md` for credits and `LICENSE` for the license terms.
