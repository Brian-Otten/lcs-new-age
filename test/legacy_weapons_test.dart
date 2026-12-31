import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/saveload/save_load.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  for (final name in ['felix_1_0.json', 'EQ_1_1.json']) {
    test('loaded weapons retain compatible ammunition in $name', () async {
      final raw = jsonDecode(await File('test/saves/$name').readAsString());
      gameState = GameState.fromJson(SaveFile.fromJson(raw).saveData);
      final weapons = pool.map((c) => c.equippedWeapon).nonNulls;
      final loaded = weapons.where((weapon) => weapon.ammo > 0);
      expect(loaded.length, name == 'felix_1_0.json' ? 4 : 2);
      for (final weapon in loaded) {
        expect(weapon.loadedAmmoType, isNotNull);
        expect(weapon.acceptableAmmo, contains(weapon.loadedAmmoType));
        expect(weapon.getAttack(true, false, true)?.usesAmmo, isTrue);
      }

      final shotgun = loaded.firstWhere(
        (w) => w.type.idName == 'WEAPON_PUMP_SHOTGUN',
      );
      expect(shotgun.loadedAmmoId, 'AMMO_BUCKSHOT');
      expect(shotgun.ammo, 8);
      final saved = Weapon.fromJson(shotgun.toJson());
      expect(saved.loadedAmmoType, same(shotgun.loadedAmmoType));
      expect(saved.ammo, shotgun.ammo);
    });
  }

  test('modern and empty loaded ammunition references stay unchanged', () {
    for (final id in ['AMMO_50AE', null]) {
      final weapon = Weapon('WEAPON_DESERT_EAGLE')..loadedAmmoId = id;
      expect(Weapon.fromJson(weapon.toJson()).loadedAmmoId, id);
    }
  });
}
