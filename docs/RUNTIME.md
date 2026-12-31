# Runtime and verification

## Where the game runs

The default game uses the Terra Vitae simulation, compiled from all 82 translation units listed by the supplied makefile. This retains the release's political systems, founders, maps, site rules, events, occupations, equipment, combat, campaigns and endings in their original language. New Age supplies the Flutter console, web app infrastructure and editor. The original New Age campaign is available separately for comparison. No Dart reimplementation of the Terra Vitae rules is required to maintain either build.

1. `lib/terra/main.dart` mounts the shared console and starts `terra/platform/host.js` after the first frame. The host owns the worker, music and shutdown message.
2. `worker.js` checks the staged inputs against `content.json`, opens the selected campaign profile and loads the compiled game. The simulation owns all random draws and game dates.
3. `session.js` installs the original input data in memory and starts C++ `main` once. The browser build uses Asyncify to suspend the game on blocking reads, timed waits and save commits. The Node tests use the same session and C++ entry point with scripted keys and shorter wall-clock waits.
4. `terminal.cpp` presents the original 80 × 25 grid. Each frame has 2,000 three-byte cells with a CP437 byte and two palette indices, plus an optional cursor position. `lib/terra/terminal.dart` updates changed cells. Original C++ input translation still controls case, paging, menu rules and buffered key handling. Mouse shortcuts from New Age are disabled in this game.
5. The original music class selects among 36 supplied recordings. The host streams local Ogg files. On browsers without native Vorbis it can decode the recording in a second worker. Autoplay may require a key or click. MIDI originals are preserved in the source tree.

## Checkpoints

The C++ code opens `saveTV3.0.dat`, `score.dat` and `TVRecord.txt` in an in-memory home directory. The host checks for changes after campaign writes and deletions, before blocking for input and on terminal shutdown. The browser stores these files together in one IndexedDB transaction. If a write fails, the worker stops and reports the error. A second window cannot silently replace a newer revision.

The database is `lcs_terra_vitae_302` and the object store is `campaigns`. Each stock or pack ID has its own record. SHA-256 digests detect changed bytes. The browser checks the save header and the C++ reader verifies field boundaries and list lengths. An invalid version or truncated field stops loading without resetting that campaign. The current and prior records are updated atomically. An intentional campaign deletion also removes the recovery slot. Automatic recovery is available for damaged records only.

The backup utility runs outside the game. It validates the wrapper, pack ID, file list, header and hashes before asking for confirmation. A backup is a copy of the game files, including its high scores. Use the same pack and browser address when returning to a campaign. The web build writes Terra Vitae version 40705 with 32-bit WebAssembly types. Compatibility with every historical native compiler and mod combination is unverified. Exported backups from this fork are the supported interchange format.

## Original behavior and repairs

- Original civil war saves could write pointer bytes where a lobby number and political direction belonged. The port stores the two integer values. It can recover invalid historical pairs by matching the saved army to the loaded army and lobby definitions. Recovery needs the same name and association count. If matching fails, the game stops rather than guessing. The repair leaves the random stream alone.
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
| Campaigns | `terra_campaign.cjs` creates a founder, advances and restores a campaign in a second simulation, compares the headquarters header and checks the next day. `terra_routes.cjs` covers management screens, political pages, persistent text and the two siege choices. |
| Maps and input | `terra_activity.cjs` checks fundraising, a purchase and five site visits. `terra_map.cjs` opens edited maps with edge doors, no walls and blocked deployment areas. `terra_paging.cjs` exercises all three page-key settings and text entry. |
| Monthly updates | `terra_monthly.cjs` checks actor names, pending army reports and the single remaining army. `terra_compare.cjs` runs side-by-side campaigns against a separately built reference. |
| Save regression | `terra_armies.cjs` compares fresh and historical army associations and the random state. `terra_save_errors.cjs` checks damaged and unsupported saves, and a rejected asynchronous write. Test-only snapshots are described [here](../tool/offline_test/fixtures/README.md). |
| Actual browser | `test_terra.mjs` uses physical keyboard events through Flutter, travels to a bank, views its map, exits, saves, goes offline, reloads and advances. `terra_backups.mjs` covers export, import, profile separation, corrupt data, stale windows, recovery and endgame deletion. |
| Editor | `test_editor.mjs` exports and reloads a Bank ZIP and checks that a malformed archive does not overwrite the current map. |

Chromium is the reference browser here. The tested Windows WebKit build decoded the local recordings but lacked working media playback, including for a standalone PCM file. Its audio test reports a skip for actual playback when that limitation is detected. These checks cover selected playthroughs. They do not prove every random encounter, ending, third-party pack or native save is free of defects.
