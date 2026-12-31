# Content packs

Packs are optional XML overlays for the New Age engine preview. The normal build loads the original 12 XML files in their original order. It loads no overlays. A pack is selected at build time so a campaign always opens in a known installation. Changes to a file take effect after rebuilding.

## Make a pack

A minimal working example is [empty.xml](../assets/mods/empty.xml). It makes no changes. To build it from the repository root, run

```powershell
.\play.ps1 -Pack empty -Rebuild
```

For a new pack, create `assets/mods/my_pack.xml` using UTF-8. Use a lowercase letter for the first character, followed by up to 47 lowercase letters, digits, hyphens or underscores. Use the same ID for the filename, the build flag and includes. Do not include an extension in the ID.

Here is a test overlay that writes the existing name back to an existing item. It can exercise the patch mechanism without changing the displayed name.

```xml
<pack format="1">
  <include pack="empty"/>
  <patch>
    <loottype idname="LOOT_CHEAPJEWELRY">
      <name>Cheap Jewelry</name>
    </loottype>
  </patch>
</pack>
```

Validate and run it with the following commands after resolving dependencies.

```powershell
dart --packages=.dart_tool/package_config.json tool/check_content.dart my_pack
.\play.ps1 -Pack my_pack -Rebuild
```

The script also validates the selected pack before compiling it. The game uses the same loader at startup. When using Flutter directly, include `--dart-define=TV_PACK=my_pack` on the build command. Use a separate output directory per pack and regenerate its offline manifest.

## Load order and keys

1. Load the base tables in [ContentCatalog.tables](../lib/content/content_catalog.dart) order.
2. Resolve `<include pack="…"/>` dependencies in the written order, depth first. Shared dependencies run once. Place all includes before the first change. Cycles fail with a dependency path.
3. Apply each operation and each definition within it in document order. The key is the pair of element name and `idname`, or element name and `name` for shops. Keys are case-sensitive.
4. Check references against the finished catalog. Later definitions can satisfy earlier references. The game then invokes its entity parsers.

| Operation | Behavior |
| --- | --- |
| `add` | Append a complete definition with a new key. Duplicate keys fail. |
| `replace` | Replace a complete existing definition in its original position. Omitted fields take engine defaults. |
| `patch` | Replace existing direct child fields. Other fields survive. Include the whole list for a repeated field such as `attack`. Use `replace` to introduce a missing field or remove an optional one. |

A missing target or a misspelled patch field is an error. Reordering the base tables or deleting IDs can change random selection or break old campaigns. Keep stable keys across compatible versions.

| Definition | Reference file |
| --- | --- |
| `clothingtype` | [clothing.xml](../assets/xml/clothing.xml) |
| `armorupgrade` | [armor_upgrades.xml](../assets/xml/armor_upgrades.xml) |
| `loottype` | [loot.xml](../assets/xml/loot.xml) |
| `flagtype` | [flags.xml](../assets/xml/flags.xml) |
| `creaturetype` | [creatures.xml](../assets/xml/creatures.xml) |
| `weapontype` | [weapons.xml](../assets/xml/weapons.xml) |
| `ammotype` | [ammo.xml](../assets/xml/ammo.xml) |
| `vehicletype` | [vehicles.xml](../assets/xml/vehicles.xml) |
| `shop` | [armsdealer.xml](../assets/xml/armsdealer.xml), [deptstore.xml](../assets/xml/deptstore.xml), [oubliette.xml](../assets/xml/oubliette.xml), [pawnshop.xml](../assets/xml/pawnshop.xml) |

## Scope and compatibility

The validator checks structure, keys, dependencies and selected references including loadouts, ammunition, outfit upgrades and shop items. It does not simulate a campaign. Some names, IDs, shops, map behavior and rules are still referenced from Dart. Defining a new entry does not guarantee it will appear in the world. Check the corresponding parser and exercise each changed path in a disposable campaign.

The stock preview uses port 18474. A selected pack defaults to 18475. For multiple packs, keep a stable port per build, for example `-Port 18476`. Browsers separate data by origin, including the port. Within an origin, each pack also gets its own database and preferences. Offline caches belong to a deployment path, so avoid alternating builds at one address.

A JSON backup from a named pack carries its ID. Another profile rejects that backup before writing to storage. Untagged New Age JSON can still be imported if it passes the engine checks. Matching an ID alone cannot guarantee compatibility after edits. Back up before changing packs, and choose a new ID when changing data incompatibly. Legacy Terra Vitae binary saves are outside the preview's supported formats.
