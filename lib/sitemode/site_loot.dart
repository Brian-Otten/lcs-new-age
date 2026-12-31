import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/items/item.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:xml/xml.dart';

late SiteLoot siteLoot;

class _Drop {
  _Drop(XmlElement e, Set<String> items, int draw) {
    if (e.localName != 'drop' ||
        e.childElements.isNotEmpty ||
        e.innerText.trim().isNotEmpty) {
      throw const FormatException('Expected an empty <drop> in a loot table.');
    }
    checkAttributes(e, const {
      'item',
      'choose',
      'oneIn',
      'slot',
      'quantity',
      'trimByGunLaw',
      'independent',
      'damagedOneIn',
      'loadedOneIn',
    });
    final item = e.getAttribute('item');
    final options = e.getAttribute('choose');
    if ((item == null) == (options == null)) {
      throw const FormatException('A drop needs either item or choose.');
    }
    random = options != null;
    choices = options?.trim().split(RegExp(r'\s+')) ?? [item!];
    for (final id in choices) {
      if (!items.contains(id)) {
        throw FormatException('Unknown loot item "$id".');
      }
    }
    trim = xmlBool(e, 'trimByGunLaw', or: false);
    if (trim && choices.length < 5) {
      throw const FormatException(
        'Gun control needs a list of at least five items.',
      );
    }
    slot = e.getAttribute('slot') == null ? null : xmlInt(e, 'slot', 1, draw);
    chance = e.getAttribute('oneIn') == null
        ? null
        : xmlInt(e, 'oneIn', 1, 1000000);
    separate = xmlBool(e, 'independent', or: false);
    quantity = xmlInt(e, 'quantity', 1, 9999, or: 1);
    damaged = xmlInt(e, 'damagedOneIn', 0, 1000000, or: 3);
    loaded = xmlInt(e, 'loadedOneIn', 0, 1000000, or: 2);
  }

  late final List<String> choices;
  late final bool random, trim, separate;
  late final int? slot, chance;
  late final int quantity, damaged, loaded;

  String pick() {
    if (!random) return choices.single;
    final n = choices.length - (trim ? laws[Law.gunControl]!.index : 0);
    return choices[lcsRandom(n)];
  }

  Item create(String id) {
    final item = Item(id, stackSize: quantity);
    if (item is Clothing && damaged > 0 && oneIn(damaged)) item.damaged = true;
    if (item is Weapon &&
        item.type.usesAmmo &&
        ((loaded > 0 && oneIn(loaded)) || item.type.foundLoaded)) {
      item.ammo = item.type.ammoCapacity;
      item.loadedAmmoType = item.type.acceptableAmmo.firstOrNull;
    }
    return item;
  }
}

class _LootTable {
  _LootTable(this.base, this.draw, this.drops);
  final _LootTable? base;
  final int draw;
  final List<_Drop> drops;

  Item? roll() {
    final slot = draw == 1 ? 1 : lcsRandom(draw) + 1;
    // A special find (e.g. a suit in the CEO's house) can take precedence
    // while still consuming the normal draw, preserving seeded campaigns.
    (_Drop, String)? priority;
    for (final drop in drops) {
      if (drop.slot != null && slot != drop.slot) continue;
      if (drop.chance != null && !oneIn(drop.chance!)) continue;
      final id = drop.pick();
      priority ??= (drop, id);
      if (!drop.separate) break;
    }
    if (priority == null) return base?.roll();
    return priority.$1.create(priority.$2);
  }
}

/// Follow ordered rolls so that each drop's probability is conditional on
/// previous rolls failing. A table can fall through to another site's table.
class SiteLoot {
  SiteLoot._(this._tables);
  factory SiteLoot.read(Map<String, XmlElement> tables, Set<String> items) {
    final resolved = <SiteType, _LootTable>{};
    final stack = <String>{};
    final types = SiteType.values.asNameMap();
    _LootTable resolve(String id) {
      final type = types[id];
      final row = tables[id];
      if (type == null || row == null) {
        throw FormatException('Unknown loot table "$id".');
      }
      final known = resolved[type];
      if (known != null) return known;
      if (!stack.add(id)) {
        throw FormatException('Circular loot table reference to $id.');
      }
      checkAttributes(row, const {'idname', 'base', 'draw'});
      checkContainer(row);
      final parent = row.getAttribute('base');
      final base = parent == null ? null : resolve(parent);
      final draw = xmlInt(row, 'draw', 1, 1000, or: 1);
      final drops = [
        for (final entry in row.childElements) _Drop(entry, items, draw),
      ];
      stack.remove(id);
      return resolved[type] = _LootTable(base, draw, drops);
    }

    for (final id in tables.keys) {
      resolve(id);
    }
    return SiteLoot._(resolved);
  }
  final Map<SiteType, _LootTable> _tables;
  Item? roll(SiteType site) => _tables[site]?.roll();
}
