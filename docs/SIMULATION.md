# The Terra Vitae campaign in Dart

[TerraSimulation](../lib/terra/simulation/campaign.dart) owns one world. Each instance has its own people, equipment tables, squads, locations, political state, maps, music, terminal, save files and random streams. Its [library entry point](../lib/terra/simulation.dart) runs on the Dart VM and compiles to JavaScript for the New Age browser game. The browser does not need Emscripten, a C++ module or a server running game logic.

The port follows the supplied Terra Vitae 3.0.2 source. The initial migration used the original translation units and their Clang syntax trees to carry over constants, branches, tables and call order. The Dart files are the editable implementation. There is no source generation step for these rules. The stock data still comes from [terra/art](../terra/art) and [init.txt](../terra/init.txt). The separate New Age comparison game has its own rules, balance, data and saves.

## Finding a rule

All paths below are relative to [lib/terra/simulation](../lib/terra/simulation).

| Area | Dart files |
| --- | --- |
| Starting, quitting, founder choices and initial armies | `runtime/start.dart` and `start/` |
| Shared numeric IDs, lookups, menus and equipment screens | `ids.dart` and `common/` |
| People, names, character types and generation | `characters/` |
| Weapons, ammunition, clothes, loot and vehicles | `items/` and `vehicles/` |
| Headquarters, activities, agenda, review and sleepers | `base/` |
| Calendar, recruitment, stores, sieges and daily activities | `daily/` |
| Locations, map generation, movement, dialogue, shops and special tiles | `world/`, `sites/` and `runtime/maps.dart` |
| Fights, hostages, escape and chases | `combat/` |
| Laws, elections, courts, movies, revolutionary armies and endings | `politics/` and `monthly/` |
| Public opinion, headlines, stories and newspaper layouts | `news/` |
| XML tables, save records and raw fields | `runtime/xml.dart`, `runtime/save.dart` and `runtime/archive.dart` |
| Keyboard, display, pictures, animations and soundtrack | `runtime/session.dart`, `runtime/graphics.dart` and `runtime/audio.dart` |

Campaign functions are extensions on the session. Models that use campaign state hold a reference to their own game. A `SimulationHost` supplies keys, frames, storage, time and audio. [The worker](../lib/terra/worker.dart) connects those effects to the browser. The [Dart tests](../test/terra_simulation_test.dart) show how to run a campaign without the web host. A session can run once. Construct a new session with the last acknowledged files to resume it.

## Compatibility details

* Each call to `CampaignRandom.draw` advances the four-word stream, even for zero and negative bounds. The Dart implementation keeps the low 32 bits of the original seeding arithmetic. Branching the stream for a site or attorney preserves the surrounding draws. The seed option is for reproducible tests. Normal sessions seed themselves.
* The version 40705 schema reads and writes fields in one place. Keep the existing widths, ordering, CP437 bytes, fixed text fields, XML fragments and historical short blocks when changing it. The restored random state is installed before constructing saved objects. A failed storage transaction stops the game.
* The UI receives 2,000 cells and the cursor. Every cell contains the original character byte and two color indices. New Age renders the grid, delivers keyboard events and owns the Flutter window. The campaign interprets keys, colors and timing.
* See [runtime and verification](RUNTIME.md) for fixes to invalid memory accesses, unused save bytes, old army records and other edge cases. Keep compatibility repairs separate from changes to the rules.

## Comparing a change

Follow [the build steps](BUILD.md) to compile the Dart worker. Run `flutter test --no-pub test/terra_simulation_test.dart` for fixed 3.0.2 checksums and `node tool/offline_test/terra_campaign.cjs 65 d a d` for a national civil-war game and reload.

For a live comparison, compile the optional C++ reference from [terra/src](../terra/src) with `python tool/build_terra.py`. Run `node tool/offline_test/terra_parity.cjs --extended`. It compares terminal frames including colors and cursor, key sequences, soundtrack events and every committed file. Each campaign is also reloaded with the other implementation. `TV_COMPARE` can name another compatible seeded reference directory.

When a comparison fails, find the first different input, frame or write. Check the first 20 bytes of the save for the version and random state. Different stream positions often point to a missing roll, an XML loadout or changed iteration order. Equal stream positions can still conceal different political counters, equipment or text. Keep the full-file checks.

The original source, authors, license and data credits remain in [terra](../terra). The supplied 3.0.2 branch includes unfinished civil-war end messages. This port retains those outcomes.
