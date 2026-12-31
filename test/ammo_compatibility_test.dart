import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/items/ammo.dart';
import 'package:lcs_new_age/items/ammo_type.dart';
import 'package:lcs_new_age/items/item_type.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/items/weapon_type.dart';

import 'test_support.dart';

class _CountingAmmo extends AmmoType {
  _CountingAmmo() : super('TEST_AMMO');
  int reads = 0;

  @override
  String get cartridge {
    reads++;
    return super.cartridge;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  test('direct checks match the full catalog for every weapon and item', () {
    for (final weapon in weaponTypes.values) {
      final expected = weapon.acceptableAmmo.toList();
      expect(
        itemTypes.values.where(weapon.acceptsAmmo),
        expected,
        reason: weapon.idName,
      );
      expect(weapon.acceptsAmmo(null), isFalse);
    }
  });

  test('an incompatible round never reads unrelated ammunition', () {
    final other = _CountingAmmo();
    addTearDown(() {
      ammoTypes.remove(other.idName);
      itemTypes.remove(other.idName);
    });
    final member = Creature()
      ..equippedWeapon = Weapon('WEAPON_22_REVOLVER')
      ..spareAmmo = Ammo('AMMO_9MM');
    expect(member.canReload(), isFalse);
    expect(other.reads, 0);
    member.spareAmmo = Ammo('AMMO_22');
    expect(member.canReload(), isTrue);
    member.spareAmmo!.stackSize = 0;
    expect(member.canReload(), isFalse);
  });

  test('changes to the cartridge are visible on the next check', () {
    final round = _CountingAmmo();
    addTearDown(() {
      ammoTypes.remove(round.idName);
      itemTypes.remove(round.idName);
    });
    final gun = weaponTypes['WEAPON_22_REVOLVER']!;
    expect(gun.acceptsAmmo(round), isFalse);
    round.cartridge = 'CARTRIDGE_22';
    expect(gun.acceptsAmmo(round), isTrue);
    ammoTypes.remove(round.idName);
    expect(gun.acceptsAmmo(round), isFalse);
  });
}
