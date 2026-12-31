import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/haul_kidnap.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;

  @override
  Future<String> getkey() async => keys.removeAt(0);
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
    final city = City('Washington', 'DC', '');
    cities.add(city);
    city.addDistrict('Downtown', '').addSites([SiteType.warehouse]);
    activeSite = sites.single;
    siteAlarmTimer = -1;
    squads.add(Squad());
    activeSquad = squads.single;
    Creature()
      ..squad = activeSquad
      ..prisoner = Creature();
    Creature()
      ..squad = activeSquad
      ..equippedWeapon = Weapon('WEAPON_44_REVOLVER');
    encounter.addAll([
      Creature()..align = Alignment.conservative,
      Creature()..align = Alignment.liberal,
      Creature()
        ..typeId = CreatureTypeIds.gangMember
        ..align = Alignment.conservative
        ..nonCombatant = true,
    ]);
  });

  test('an unlisted letter does not target the first bystander', () async {
    final before = encounter.toList();
    console = _Input(['2', 'c', 'Enter']);

    await kidnapattempt();

    expect(squad.last.prisoner, isNull);
    expect(encounter, before);
    expect(siteAlarmTimer, -1);
  });

  test('a valid choice after an invalid one uses the filtered list', () async {
    final target = encounter.last;
    console = _Input(['1', '2', 'c', 'b', ' ']);

    await kidnapattempt();

    expect(squad.last.prisoner, same(target));
    expect(encounter, isNot(contains(target)));
    expect(encounter.last.align, Alignment.liberal);
  });
}
