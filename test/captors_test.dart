import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/chase_sequence.dart';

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
    gameState = GameState()..mode = GameMode.footChase;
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

  Creature chaseWith(String type) {
    final pursuer = Creature()
      ..typeId = type
      ..align = Alignment.conservative
      ..birthDate = DateTime(1995)
      ..rawAttributes[Attribute.agility] = 20;
    encounter.add(pursuer);
    return pursuer;
  }

  Creature runner() => Creature()
    ..squad = activeSquad
    ..hasWheelchair = true;

  test(
    'an officer stops to arrest a runner, leaving the other member free',
    () async {
      final first = runner();
      final last = runner();
      chaseWith(CreatureTypeIds.cop);

      await evasiverun();

      expect(encounter, isEmpty);
      expect(last.squad, isNull);
      expect(last.alive, isTrue);
      expect(squad, [first]);
    },
  );

  for (final type in [CreatureTypeIds.tank, CreatureTypeIds.deathSquad]) {
    test('$type keeps pursuing after catching a runner', () async {
      final first = runner();
      final last = runner();
      final pursuer = chaseWith(type);

      await evasiverun();

      expect(encounter, [pursuer]);
      expect(first.alive, isFalse);
      expect(last.alive, isFalse);
      expect(squad, isEmpty);
    });
  }
}
