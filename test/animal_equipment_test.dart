import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_actions/equipment.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/ammo.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/items/weapon_type.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/saveload/save_load.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.events);
  final List<Object> events;

  @override
  Future<String> getkey() async {
    final event = events.removeAt(0);
    if (event case (int y, int x)) {
      handleMouseClick(y, x);
      return checkkey();
    }
    return event as String;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState();
    final city = City('Seattle', 'SEA', '');
    cities.add(city);
    city.addDistrict('Downtown', '').addSites([
      SiteType.geneticsLab,
      SiteType.policeStation,
      SiteType.armyBase,
      SiteType.prison,
      SiteType.ceoHouse,
    ]);
    squads.add(Squad());
    activeSquad = squads.single;
    activeSite = sites.first;
  });

  for (final id in [CreatureTypeIds.guardDog, CreatureTypeIds.genetic]) {
    test(
      '$id accepts armor but leaves weapons and ammo in inventory',
      () async {
        final c = Creature.fromId(id)..squad = activeSquad;
        final loot = activeSquad!.loot;
        final natural = c.weapon;
        for (final name in ['WEAPON_AXE', 'WEAPON_MP5']) {
          final item = Weapon(name);
          loot.add(item);
          console = _Input(['a', 'Enter']);
          await equip(loot);
          expect(loot.single, same(item));
          expect(c.equippedWeapon, isNull);
          loot.clear();
          c.giveWeaponAndAmmo(name, 3);
          expect(c.weapon, same(natural));
          expect(c.spareAmmo, isNull);
        }
        final ammo = Ammo(
          weaponTypes['WEAPON_MP5']!.acceptableAmmo.first.idName,
          stackSize: 24,
        );
        loot.add(ammo);
        c.takeAmmo(ammo, loot, 24);
        expect(loot.single.stackSize, 24);
        expect(c.spareAmmo, isNull);
        loot.clear();
        loot.add(Clothing('CLOTHING_SWATARMOR'));
        console = _Input(['a', 'Enter']);
        await equip(loot);
        expect(c.clothing.bodyArmor, greaterThan(0));
      },
    );

    test('$id returns old gear exactly once and keeps armor', () {
      final c = Creature.fromId(id)..base = sites.first;
      pool.add(c);
      c.giveArmor(Clothing('CLOTHING_SWATARMOR'));
      final gun = Weapon.fromType(weaponTypes['WEAPON_MP5']!, fullammo: true);
      final spare = Ammo(gun.loadedAmmoType!.idName, stackSize: 24);
      c.equippedWeapon = gun;
      c.spareAmmo = spare;
      expect(c.weapon, same(c.body.naturalWeapon));
      returnAnimalEquipment();
      returnAnimalEquipment();
      expect(c.base!.loot, [gun, spare]);
      expect(gun.ammo, greaterThan(0));
      expect(c.equippedWeapon, isNull);
      expect(c.spareAmmo, isNull);
      expect(c.clothing.bodyArmor, greaterThan(0));
    });
  }
}
