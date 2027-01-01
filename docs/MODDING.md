# Terra Vitae content packs

## Browser XML patches

Press **M** at the title to import one or more table patches or try the included speedloader label change. **Apply and return** saves the selected patches in this browser. Later patches take precedence for the same field. Disable all and apply to return to the original campaigns. Use the same patch set to resume its saves. The browser checks the table, record IDs and field names. Use the pack validator below for cross-table reference checks.

The browser uses the Terra Vitae table format described under **Patch a table**. New Age campaign XML uses a different schema. Export your patches before changing computers or clearing site data. To recover from a broken patch, open [XML Mods](http://127.0.0.1:18480/mods.html) and disable it.

A pack is a directory under `terra/mods/`. The original `terra/art/` files are the baseline. The packaged game can build a new pack with Python 3.11+ and Node.js. The simulation and Flutter UI are reused.

## Make your first pack

Run these commands in the repository root or the extracted release folder.

```powershell
python tool/terra_content.py my_pack --new
python tool/terra_content.py my_pack
python tool/stage_terra.py --reuse --pack my_pack
node tool/play.mjs --terra my_pack --open
```

Windows users can also run `.\play.ps1 -Pack my_pack`. It builds the pack from the installed game and starts the server. Repeat after changing files. Stop an earlier pack server with Ctrl+C. To use the included no-change pack, select `example`.

The default pack server listens on [port 18481](http://127.0.0.1:18481/). The profile key is the directory name. Changing a pack's name or port starts a separate save profile. Download a backup before updating any pack used for an existing campaign. The game recognizes lower-case IDs up to 48 characters long, beginning with a letter and containing letters, digits, underscores and hyphens.

## Layering

```json
{
  "schema": 1,
  "name": "My pack",
  "description": "Optional changes for a separate installation",
  "extends": "stock"
}
```

Save the manifest as `pack.json`. The optional `extends` value names one parent directory. Parents load first, followed by local replacement files, then local XML patches. Inheritance loops, duplicate replacements and unknown files are errors. A pack can include a `README.md`.

| Path inside the pack | Effect |
| --- | --- |
| `init.txt` | Replace the original startup settings. Copy the file from `terra/init.txt` first. |
| `art/NAME.xml` | Replace a complete table or shop. Use an existing filename. |
| `patches/NAME.xml` | Replace specified fields of existing records by `idname`. |
| `maps/NAME.zip` | Replace a complete site with the editor’s exported floors. This also removes inherited upper floors omitted from the ZIP. |
| `art/mapCSV_*.csv` | Replace a layer or add a new map for an existing site type. |
| `art/Lobbies.txt`, `art/Revolutionary_Armies.txt`, `art/sitemaps.txt` | Replace the corresponding rules file using Terra Vitae's original syntax. |
| `art/ogg/NAME.ogg` | Override a recording with an Ogg Vorbis file you supply. Use the original track name. |

## Patch a table

The patch root and record tags use the same names as the table. This sample for `patches/clips.xml` restates the stock name, so it leaves the displayed name unchanged.

```xml
<clips>
  <cliptype idname="CLIP_38">
    <name>.38 Speedloader</name>
  </cliptype>
</clips>
```

Patchable tables are `animals`, `armors`, `clips`, `creatures`, `loot`, `masks`, `vehicles` and `weapons`. Each mentioned child tag replaces the complete group of that tag. To edit a creature’s possible weapons, include all its desired `weapon` entries. Unmentioned fields and record order are preserved. Shop layouts use complete replacement files.

The validator checks names, duplicate IDs, references, map shapes and army links. It preserves inherited unresolved references and rejects newly introduced ones. It does not evaluate the balance or behavior of arbitrary changes. The creature roster is indexed by fixed numeric IDs in the simulation, so keep its count and order. The existing IDs in other tables must remain available. Adding entirely new game systems, types of special event or site categories requires source changes.

### Guard dogs and genetic monsters

[Animal attacks and skills](../terra/animals.xml) are staged at `art/animals.xml`. To adjust an attack, copy its whole `<animal>` entry under `<animals>` into `patches/animals.xml`. Retain both attacks for `WEAPON_FIRE_BREATH` so the rabbit can counter in melee. Natural attacks use `HANDTOHAND` and require no ammunition. Damage uses the normal `fixed_damage` and `random_damage` fields. `stun_chance`, `armor_penetration` and `blood_drain_percent` are percentages from 0 to 100.

The `<skills>` blocks on `WEAPON_BITE` and `WEAPON_MUTATED_FANGS` supply defaults for dogs and all genetic variants. An explicit `<skills>` group in a `creatures.xml` patch takes precedence. These ranges affect new creatures only.

## Maps

Launch **MapEditor.cmd**. Select a site, edit it and export its ZIP into your pack’s `maps/` directory. Keep both layers for each floor, starting at ground level. The archive uses flat filenames such as `mapCSV_Bank_Tiles.csv` and `mapCSV_Bank_Specials.csv`. The second floor uses `Bank2`. A site may have up to ten floors, each with 23 rows of 70 cells.

Tiles use IDs 0–11. The editor preserves the two plain-floor encodings. Door options match the four supported tiles. Plain doors use 5, locked doors use 6, alarmed locked doors use 9 and metal locked doors use 11. Specials use 0–55, including Terra Vitae’s founder rooms, wilderness, altar, mafia, supervillain, church safe and movie studio markers. Completely empty special files are supported.

For a list of the names recognized by the simulation, run `python tool/terra_content.py --maps`. Use individual CSVs to change a single layer while inheriting the rest. A Plaza override installs both layers under the game’s `City Plaza` lookup, even when only one layer was supplied. The installer terminates the last cell of each edited row for the original CSV reader. Keep the 70 values in your source CSV separated by commas with no trailing comma. The original files and the default game stay unchanged.

## Original documentation

The [lobby reference](../terra/Lobby%20Documentation.rtf), [army definitions](../terra/art/Revolutionary_Armies.txt), comments in the XML tables and [CSV reader](../lib/terra/simulation/runtime/maps.dart) describe the source formats. The [New Age comparison build](NEW_AGE_PACKS.md) uses its own XML catalog and save format.
