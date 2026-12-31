import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/items/ammo.dart';
import 'package:lcs_new_age/items/item.dart';
import 'package:lcs_new_age/items/weapon.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  test('a new gun can reload from compatible spare rounds', () {
    final old = Weapon('WEAPON_22_REVOLVER');
    final next = Weapon('WEAPON_22_HANDGUN');
    final spare = Ammo('AMMO_22', stackSize: 20);
    final member = Creature()
      ..equippedWeapon = old
      ..spareAmmo = spare;
    final loot = <Item>[next];

    member.giveWeapon(next, loot);

    expect(loot, [old]);
    expect(member.spareAmmo, same(spare));
    expect(member.reload(false), isTrue);
    expect(next.ammo, next.type.ammoCapacity);
    expect(next.ammo + spare.stackSize, 20);
  });

  test('a smaller magazine returns only excess rounds to the pile', () {
    final old = Weapon('WEAPON_22_HANDGUN');
    final next = Weapon('WEAPON_22_REVOLVER');
    final member = Creature()
      ..equippedWeapon = old
      ..spareAmmo = Ammo('AMMO_22', stackSize: 60);
    final loot = <Item>[next];

    member.giveWeapon(next, loot);

    expect(member.spareAmmo!.stackSize, 54);
    expect(loot.first, same(old));
    final returned = loot.whereType<Ammo>().single;
    expect(returned.typeName, 'AMMO_22');
    expect(returned.stackSize, 6);
  });

  test('incompatible ammunition returns to the pile intact', () {
    final old = Weapon('WEAPON_22_REVOLVER');
    final next = Weapon('WEAPON_9MM_HANDGUN');
    final spare = Ammo('AMMO_22', stackSize: 20);
    final member = Creature()
      ..equippedWeapon = old
      ..spareAmmo = spare;
    final loot = <Item>[next];

    member.giveWeapon(next, loot);

    expect(member.spareAmmo, isNull);
    expect(loot, [old, spare]);
    expect(spare.stackSize, 20);
  });
}
