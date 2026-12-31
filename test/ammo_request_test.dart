import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/items/ammo.dart';
import 'package:lcs_new_age/items/item.dart';
import 'package:lcs_new_age/items/weapon.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  late Creature member;
  late Ammo source;
  final loot = <Item>[];

  setUp(() {
    loot.clear();
    member = Creature()..equippedWeapon = Weapon('WEAPON_22_REVOLVER');
    source = Ammo('AMMO_22', stackSize: 3);
    loot.add(source);
  });

  test('a cancelled transfer creates no empty stack or dropped spares', () {
    member.takeAmmo(source, loot, 0);
    expect(member.spareAmmo, isNull);
    final existing = Ammo('AMMO_9MM');
    member.spareAmmo = existing;
    member.takeAmmo(source, loot, -1);
    expect(member.spareAmmo, same(existing));
    expect(loot, [source]);
    expect(source.stackSize, 3);
  });

  test('topping up spares cannot take more than the source contains', () {
    member.spareAmmo = Ammo('AMMO_22', stackSize: 2);
    member.takeAmmo(source, loot, 10);
    expect(member.spareAmmo!.stackSize, 5);
    expect(source.stackSize, 0);
    member.takeAmmo(source, loot, 1);
    expect(member.spareAmmo!.stackSize, 5);
  });

  test('the spare capacity still caps a positive transfer', () {
    final limit = member.weapon.type.ammoCapacity * 9;
    member.spareAmmo = Ammo('AMMO_22', stackSize: limit - 1);
    member.takeAmmo(source, loot, 3);
    expect(member.spareAmmo!.stackSize, limit);
    expect(source.stackSize, 2);
  });
}
