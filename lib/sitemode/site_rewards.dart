import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/ammo.dart';
import 'package:lcs_new_age/items/item.dart';
import 'package:lcs_new_age/items/money.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/items/weapon_type.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:xml/xml.dart';

enum RewardSite {
  ceoSafe,
  nursingHomeSafe,
  insuranceSafe,
  corporateSafe,
  armory,
}

late Map<RewardSite, SiteRewards> siteRewards;

enum _Once { deagle, m249 }

/// Independent rolls, distinct from the first successful drop in loose loot.
class _Find {
  _Find(XmlElement e, Set<String> items, Set<String> weapons) {
    if (e.localName != 'find' || e.childElements.isNotEmpty) {
      throw const FormatException('Expected an empty <find> inside a cache.');
    }
    checkAttributes(e, const {
      'item',
      'quantity',
      'cash',
      'lots',
      'ammo',
      'magazines',
      'loaded',
      'min',
      'max',
      'repeatOneIn',
      'message',
      'second',
      'oneIn',
      'once',
      'site',
      'except',
    });
    checkContainer(e);
    item = e.getAttribute('item');
    cash = e.getAttribute('cash') == null
        ? null
        : xmlInt(e, 'cash', 1, 10000000);
    if (item != null && (!items.contains(item) || cash != null)) {
      throw FormatException('Unknown or conflicting cache item "$item".');
    }
    if ((e.getAttribute('lots') != null && cash == null) ||
        (e.getAttribute('quantity') != null && item == null) ||
        (!weapons.contains(item) &&
            (e.getAttribute('ammo') != null ||
                e.getAttribute('magazines') != null ||
                e.getAttribute('loaded') != null))) {
      throw const FormatException(
        'Use lots with cash, quantity with items and ammo, magazines or loaded with weapons.',
      );
    }
    message = xmlLabel(e, 'message', 78);
    second = e.getAttribute('second') == null
        ? null
        : xmlLabel(e, 'second', 78);
    quantity = xmlInt(e, 'quantity', 1, 9999, or: 1);
    ammo = xmlInt(e, 'ammo', 0, 9999, or: 0);
    magazines = xmlInt(e, 'magazines', 0, 9999, or: 0);
    loaded = xmlBool(e, 'loaded', or: true);
    if (quantity != 1 && weapons.contains(item)) {
      throw const FormatException('Use min and max for multiple weapons.');
    }
    lots = xmlInt(e, 'lots', 1, 100, or: 1);
    min = xmlInt(e, 'min', 1, 30, or: 1);
    max = xmlInt(e, 'max', min, 30, or: min);
    if ((cash != null && cash! * lots * max > 10000000) ||
        (item == null && cash == null && max > 1)) {
      throw const FormatException(
        'Excessive cash or repeat count for this find.',
      );
    }
    repeat = e.getAttribute('repeatOneIn') == null
        ? null
        : xmlInt(e, 'repeatOneIn', 1, 100000);
    chance = e.getAttribute('oneIn') == null
        ? null
        : xmlInt(e, 'oneIn', 1, 100000);
    final raw = e.getAttribute('once');
    once = _Once.values.asNameMap()[raw];
    if (raw != null && once == null) {
      throw FormatException('Unknown once flag "$raw".');
    }
    SiteType? location(String key) {
      final id = e.getAttribute(key);
      if (id == null) return null;
      final type = SiteType.values.asNameMap()[id];
      if (type == null) throw FormatException('Unknown cache site "$id".');
      return type;
    }

    site = location('site');
    except = location('except');
    if (site != null && except != null) {
      throw const FormatException('Choose either site or except on a find.');
    }
  }

  late final String message;
  late final String? item, second;
  late final int? cash, repeat, chance;
  late final int quantity, ammo, magazines, lots, min, max;
  late final bool loaded;
  late final _Once? once;
  late final SiteType? site, except;

  bool roll(SiteType? here) {
    if ((site != null && site != here) || (except != null && except == here)) {
      return false;
    }
    if ((once == _Once.deagle && lcsGotDeagle) ||
        (once == _Once.m249 && lcsGotM249)) {
      return false;
    }
    return chance == null || oneIn(chance!);
  }

  void grant(void Function(Item) give) {
    int count = 0;
    do {
      if (cash case final amount?) {
        final n = lots == 1 ? 1 : 1 + lcsRandom(lots);
        give(Money(amount * n));
      } else if (item case final id?) {
        final weapon = weaponTypes[id];
        if (weapon != null) {
          final rounds = weapon.acceptableAmmo.firstOrNull;
          give(Weapon.fromType(weapon, fullammo: loaded));
          final extra = ammo + magazines * weapon.ammoCapacity;
          if (rounds != null && extra > 0) {
            give(Ammo(rounds.idName, stackSize: extra));
          }
        } else {
          give(Item(id, stackSize: quantity));
        }
      }
      count++;
      // The armory rolls the continuation chance even at the upper limit.
    } while (count < min ||
        ((repeat == null || oneIn(repeat!)) && count < max));
    if (once == _Once.deagle) lcsGotDeagle = true;
    if (once == _Once.m249) lcsGotM249 = true;
  }
}

class SiteRewards {
  SiteRewards._(this._finds, this._empty, this.juice, this.cap, this.crime);
  final List<_Find> _finds;
  final String _empty;
  final int juice, cap, crime;

  static Map<RewardSite, SiteRewards> read(
    Map<String, XmlElement> rows,
    Set<String> items,
    Set<String> weapons,
  ) {
    final result = <RewardSite, SiteRewards>{};
    for (final entry in rows.entries) {
      final site = RewardSite.values.asNameMap()[entry.key];
      if (site == null) throw FormatException('Unknown cache "${entry.key}".');
      final e = entry.value;
      checkContainer(e);
      checkAttributes(e, const {'idname', 'juice', 'cap', 'crime', 'empty'});
      final finds = [
        for (final row in e.childElements) _Find(row, items, weapons),
      ];
      if (finds.length > 64) {
        throw const FormatException('Too many finds in a cache.');
      }
      result[site] = SiteRewards._(
        finds,
        xmlLabel(e, 'empty', 78, or: "It's empty."),
        xmlInt(e, 'juice', 0, 1000, or: 50),
        xmlInt(e, 'cap', 0, 10000, or: 1000),
        xmlInt(e, 'crime', 0, 1000, or: 40),
      );
    }
    if (result.length != RewardSite.values.length) {
      throw const FormatException('A site reward table is missing.');
    }
    return result;
  }

  Future<bool> collect(
    SiteType? here,
    Future<void> Function(String, String?) show,
    void Function(Item) give,
  ) async {
    bool found = false;
    for (final find in _finds) {
      if (!find.roll(here)) continue;
      await show(find.message, find.second);
      find.grant(give);
      found = true;
    }
    if (!found) await show(_empty, null);
    return found;
  }
}
