# Runtime and verification

## Where the game runs

The default game runs the [Terra Vitae rules in Dart](SIMULATION.md). New Age supplies the shared Flutter console, key definitions, web app infrastructure and editor. The original New Age campaign remains available separately with `-Preview`. The C++ comparison build is a development tool and stays outside the browser installation.

1. `lib/terra/main.dart` mounts the shared console and starts `terra/platform/host.js` after the first frame. The host owns the worker, music and shutdown message.
2. `worker.js` checks the staged inputs against `content.json`, opens the selected campaign profile and loads the compiled game. The simulation owns all random draws and game dates.
3. `lib/terra/worker.dart` creates a `TerraSimulation` for this session. Dart futures suspend it for keyboard input, timed waits and save commits. Node tests use the same compiled Dart code with scripted keys and shorter waits. Native tests exercise the simulation directly with a Dart host.
4. `simulation/runtime/session.dart` maintains the 80 × 25 grid. Each frame has 2,000 three-byte cells with a CP437 byte and two palette indices, plus an optional cursor position and shortcut grid. `lib/terra/terminal.dart` updates changed cells. The game controls case, paging, menu rules and buffered key handling. The worker accepts clicks only on the current prompt.
5. The Dart soundtrack controller selects among 36 supplied recordings. The host streams local Ogg files. On browsers without native Vorbis it can decode the recording in a second worker. Autoplay may require a key or click. MIDI originals are preserved in the source tree.

## Checkpoints

**N** opens Campaign Modes. Its six toggles and four cycling choices live only in that prompt until confirmation. They are excluded from the gameplay rule list and browser preferences. When starting a campaign, these choices initialize the existing 40705 world fields. Continue loads those fields directly.

The setup menus edit a draft copied from browser preferences. Only **O → G** changes gameplay defaults. Starting conditions and founder choices become ordinary world and character data. A nonzero medical balance adds a `medicalbills` field to the character XML. Nonstandard ongoing rules use a `RUL1` trailer after the armies and optional `NEC1` counters. Its 32-bit little-endian length precedes a JSON object of rule IDs and integer values. The reader validates IDs, limits, length and end of file. A missing trailer selects the standard Terra Vitae rules, independent of browser preferences. Older builds may discard extra data on resave.

The title waits for a selection before opening the monthly record. New Game edits a draft. When an active save exists, the simulation starts a separate world after confirmation. The browser keeps the old save active until the first playable checkpoint, then archives the old campaign and activates the new one in one transaction. Switching campaigns uses the same revision check. The active slot retains its original profile ID. Inactive campaigns, options and browser mods use separate IndexedDB keys outside the save format.

Each Dart session keeps `saveTV3.0.dat`, `score.dat` and `TVRecord.txt` in memory. The session checks for changes after campaign writes and deletions, before blocking for input and on terminal shutdown. The browser stores these files together in one IndexedDB transaction. If a write fails, the worker stops and reports the error. A second window cannot silently replace a newer revision.

The database is `lcs_terra_vitae_302` and the object store is `campaigns`. Each stock or pack ID has its own record. SHA-256 digests detect changed bytes. The browser and the Dart reader validate the version and calendar date, including leap days. Dart also checks field boundaries and list lengths. An invalid version or truncated field stops loading without resetting that campaign. The current and prior records are updated atomically. An intentional campaign deletion also removes the recovery slot. Automatic recovery is available for damaged records only.

The browser retains the current message while the game assembles it. It releases completed messages to keep memory use down during long sessions. The headless host keeps the full diagnostic transcript. This setting has no effect on the monthly record or save files.

The backup utility runs outside the game. It validates the wrapper, pack ID, file list, header and hashes before asking for confirmation. A backup is a copy of the game files, including its high scores. Use the same pack and browser address when returning to a campaign. The web build writes Terra Vitae version 40705 using the same little-endian widths as the earlier 32-bit browser edition. Compatibility with every historical native compiler and mod combination is unverified. Exported backups from this fork are the supported interchange format.

## Original behavior and repairs

- Original civil war saves could write pointer bytes where a lobby number and political direction belonged. The port stores the two integer values. It can recover invalid historical pairs by matching the saved army to the loaded army and lobby definitions. Recovery needs the same name and association count. If matching fails, the game stops rather than guessing. The repair leaves the random stream alone.
- In short newspaper reports, some of the positions checked for the civil-war violence score can lie beyond the event list. The original C++ calculation could include unrelated memory. Both builds now count missing entries as zero. The calculation for available positions is unchanged.
- Unused location fields, squad name padding and in-memory prisoner pointers have defined values in new saves. A campaign imported without its monthly record can start a new record.
- The activity description for an unassigned member stays below the command list when choosing a new activity. It used to overwrite commands in the adjacent column.
- Headquarters uses a location’s existing short name if the full name would overlap the date. Long activity text stops before the balance. Holding a skip key through a movie’s final frame can no longer restart that frame indefinitely.
- Squad cleanup compacts the six actual slots in order. A dead member whose ID was cleared can no longer trap cleanup in a loop. A missing contact cannot be charged with a crime or looked up as a negative roster index. When a pending meeting has lost its contact, the monthly record uses the existing dash for an absent name.
- The movie commands reject missing numbers and invalid indices. The script command uses a film’s identifier and the removal command uses its position. The court alignment command consults the nine justices. Invalid loot commands leave inventory intact.
- Name entry uses bounded buffers and the provided default when the player enters an empty line. Equipment text keeps the formatted quantity alive for the full call. The original labels and commands are retained.
- Stock assets are checked against `terra/SOURCE.json`. The supplied creature table contains unresolved weapon references. The validator lists these and rejects newly introduced failures. Correcting a loadout would change play, so the stock data is preserved.
- A daily count of residents and Terra Vitae leaders replaces repeated roster scans. The calculation still visits sites and lobbies in their original order, including eligible zero-influence random draws. Save loading indexes members once and keeps the original first match for news and last match for squads.
- A movie actor’s name is still a 40-byte field. The writer clears unused bytes after the name. News reports start with defined fields, and older pending battle reports have their unused fields cleared on load. The battle result, territory changes and army names carry over.
- The original site reader consumes comma-terminated cells. Stock data keeps the supplied behavior. Staged custom maps include their last column and any Plaza replacement supplies the complete `City Plaza` lookup. Doorway cleanup and map display stay within the floor. A map with too few walls for graffiti or too few positions for siege units no longer waits indefinitely for an impossible placement.
- With only one revolutionary army left, the monthly routine proceeds directly to the original end-of-war announcement. The supplied 3.0.2 game uses an exit message for several civil-war outcomes and has no finished victory or defeat sequence for them.
- The browser stores data for its own profile, origin and port. Clearing site data or running a private session can remove saves and offline resources. External backups are advised.

## Test boundaries

| Area | Evidence to rerun |
| --- | --- |
| Source and content | `check_terra_source.py` checks all 397 imported files, reports edited C++ files and compares 127 original assets, staged data, recordings and the compiled module. `test_terra_content.py` exercises layering, invalid edits and ZIP handling. |
| Flutter | The suite includes every character code, key mapping, the final screen cell, stock map round trips, extended special IDs and inherited New Age checks. The total includes comparison-build tests. |
| Simulation | `terra_simulation_test.dart` runs the Dart VM without JavaScript and checks the random stream, two concurrent campaigns, reloading and a failed checkpoint. `terra_parity.cjs --extended` compares complete traces and save writes with the optional C++ build. |
| Campaigns | `terra_campaign.cjs` creates a founder, advances and restores a campaign in a second simulation, compares the headquarters header and checks the next day. `terra_routes.cjs` covers management screens, political pages, persistent text and the two siege choices. |
| Maps and input | `terra_activity.cjs` checks fundraising, a purchase and five site visits. `terra_map.cjs` opens edited maps with edge doors, no walls and blocked deployment areas. `terra_paging.cjs` exercises all three page-key settings and text entry. |
| Monthly updates | `terra_monthly.cjs` checks actor names, pending army reports and the single remaining army. `terra_compare.cjs` runs side-by-side campaigns against a separately built reference. |
| Save regression | `terra_armies.cjs` compares fresh and historical army associations and the random state. `terra_save_errors.cjs` checks damaged and unsupported saves, and a rejected asynchronous write. Test-only snapshots are described [here](../tool/offline_test/fixtures/README.md). |
| Actual browser | `test_terra.mjs` uses physical keyboard events through Flutter, travels to a bank, views its map, exits, saves, goes offline, reloads and advances. `terra_backups.mjs` covers export, import, profile separation, corrupt data, stale windows, recovery and endgame deletion. |
| Editor | `test_editor.mjs` exports and reloads a Bank ZIP and checks that a malformed archive does not overwrite the current map. |

Chromium is the reference browser here. The tested Windows WebKit build decoded the local recordings but lacked working media playback, including for a standalone PCM file. Its audio test reports a skip for actual playback when that limitation is detected. These checks cover selected playthroughs. They do not prove every random encounter, ending, third-party pack or native save is free of defects.
