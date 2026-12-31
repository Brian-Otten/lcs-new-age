import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_actions/equipment.dart';
import 'package:lcs_new_age/items/ammo.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/items/item.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/items/weapon_type.dart';

import 'test_support.dart';

class _CountingWeapon extends Weapon {
  _CountingWeapon(super.typeName);
  static int comparisons = 0;
  @override
  int compareTo(Item other) {
    comparisons++;
    return super.compareTo(other);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  test('unsorted consolidation keeps the first stack and slot order', () {
    final first = Ammo('AMMO_22', stackSize: 4);
    final extra = Ammo('AMMO_22', stackSize: 9);
    final empty = Weapon('WEAPON_22_REVOLVER');
    final loaded = Weapon('WEAPON_22_REVOLVER')..ammo = 2;
    final items = <Item>[first, empty, loaded, extra, empty.clone()];
    consolidateLoot(items, sort: false);
    expect(items, [first, empty, loaded]);
    expect(first.stackSize, 13);
    expect(extra.stackSize, 0);
    expect(empty.stackSize, 2);
    expect(loaded.stackSize, 1);
    consolidateLoot(items);
    expect(items, [empty, loaded, first]);
  });

  test('clothing condition separates stacks and empty slots are discarded', () {
    final clean = Clothing('CLOTHING_CLOTHES');
    final bloody = clean.clone()..bloody = true;
    final items = <Item>[
      Ammo('AMMO_22', stackSize: 0),
      clean,
      bloody,
      clean.clone(),
    ];
    consolidateLoot(items, sort: false);
    expect(items, [clean, bloody]);
    expect(clean.stackSize, 2);
    expect(bloody.stackSize, 1);
  });

  test('distinct inventory types do not require pairwise comparisons', () {
    final items = <Item>[
      for (final id in weaponTypes.keys) _CountingWeapon(id),
    ];
    _CountingWeapon.comparisons = 0;
    consolidateLoot(items, sort: false);
    expect(items, hasLength(weaponTypes.length));
    expect(_CountingWeapon.comparisons, lessThan(items.length));
  });
}
