import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/chase_sequence.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _Input extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature runner;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      reseedRNG();
    });
    gameState = GameState()..mode = GameMode.footChase;
    console = _Input();
    reseedRNG(seed: 77);
    final city = City('Washington', 'DC', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([SiteType.policeStation]);
    squads.add(Squad());
    activeSquad = squads.single;
    runner = Creature()
      ..squad = activeSquad
      ..align = Alignment.liberal
      ..hasWheelchair = true;
  });

  Creature officer({bool converted = false, int agility = 20}) {
    final person = Creature()
      ..typeId = CreatureTypeIds.cop
      ..align = converted ? Alignment.liberal : Alignment.conservative
      ..justConverted = converted
      ..birthDate = DateTime(1995)
      ..rawAttributes[Attribute.agility] = agility;
    encounter.add(person);
    return person;
  }

  test('a converted officer cannot set the speed of the pursuit', () async {
    final ally = officer(converted: true);
    officer(agility: 1);
    await evasiverun();
    expect(squad, [runner]);
    expect(encounter, contains(ally));
  });

  test('only the officer still chasing stops to make an arrest', () async {
    final ally = officer(converted: true);
    officer();
    await evasiverun();
    expect(runner.squad, isNull);
    expect(squad, isEmpty);
    expect(encounter, [ally]);
  });
}
