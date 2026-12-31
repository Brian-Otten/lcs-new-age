import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/items/ammo.dart';
import 'package:lcs_new_age/items/ammo_type.dart';
import 'package:lcs_new_age/items/item_type.dart';
import 'package:lcs_new_age/items/weapon.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  const model = 'WEAPON_22_REVOLVER';

  test('selecting a loaded attack leaves the shared definition unchanged', () {
    final loaded = Weapon(model)..reload(Ammo('AMMO_22'));
    final unloaded = Weapon(model);
    final shared = unloaded.type.rangedAttack!;
    final original = shared.damage;
    final selected = loaded.getAttack(true, false, true)!;
    expect(loaded.damageFor(selected), ammoTypes['AMMO_22']!.damage);
    expect(shared.damage, original);
    expect(unloaded.damageFor(shared), original);
    expect(unloaded.getAttack(true, false, true), isNull);
  });

  test(
    'two users of one model keep their own damage through the last shot',
    () {
      final special = AmmoType('TEST_ROUND')
        ..cartridge = 'CARTRIDGE_22'
        ..damage = 12;
      addTearDown(() {
        ammoTypes.remove(special.idName);
        itemTypes.remove(special.idName);
      });
      final first = Weapon(model)..reload(Ammo('AMMO_22'));
      final second = Weapon(model)..reload(Ammo(special.idName));
      final shot = first.getAttack(true, false, true)!;
      final otherShot = second.getAttack(true, false, true)!;
      first.ammo--;
      expect(first.ammo, 0);
      expect(first.damageFor(shot), ammoTypes['AMMO_22']!.damage);
      expect(second.damageFor(otherShot), 12);
      final melee = first.getAttack(false, true, true)!;
      expect(first.damageFor(melee), melee.damage);
    },
  );
}
