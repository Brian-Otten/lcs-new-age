import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/fight.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _Input extends Console {
  @override
  Future<String> getkey() async => ' ';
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
    gameState = GameState()..mode = GameMode.site;
    console = _Input();
    final city = City('Washington', 'DC', '');
    cities.add(city);
    city.addDistrict('Downtown', '').addSites([
      SiteType.whiteHouse,
      SiteType.ceoHouse,
    ]);
    squads.add(Squad());
    activeSquad = squads.single;
  });

  test(
    'removing an earlier target does not give a fighter a second turn',
    () async {
      final revolver = Weapon('WEAPON_44_REVOLVER');
      revolver.loadedAmmoType = revolver.acceptableAmmo.first;
      revolver.ammo = revolver.type.ammoCapacity;
      final ally = Creature()
        ..typeId = CreatureTypeIds.gangMember
        ..align = Alignment.liberal
        ..justConverted = true
        ..equippedWeapon = revolver
        ..rawSkill[Skill.firearms] = 20
        ..cantRunAway = true;
      final enemies = List.generate(
        2,
        (_) => Creature()
          ..typeId = CreatureTypeIds.gangMember
          ..align = Alignment.conservative
          ..juice = 800
          ..cantRunAway = true
          ..blood = 1,
      );
      // Classic order starts with the last fighter. Either target's removal
      // shifts the fighter into the next index of a live reverse traversal.
      encounter.addAll([...enemies, ally]);
      reseedRNG(seed: 55);

      await enemyattack(encounter);

      expect(revolver.ammo, revolver.type.ammoCapacity - 1);
      expect(enemies.where((e) => e.alive), hasLength(1));
      expect(encounter, hasLength(2));
      expect(encounter, contains(ally));
    },
  );
}
