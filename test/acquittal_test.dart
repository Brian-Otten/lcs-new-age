import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/blind_time_log.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/justice/trial.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';

import 'test_support.dart';

class _SelfDefenseConsole extends Console {
  @override
  Future<String> getkey() async => 'b';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature defendant;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      clearBlindLog();
    });
    gameState = GameState();
    console = _SelfDefenseConsole();
    final city = City('City', 'City', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.courthouse,
      SiteType.prison,
      SiteType.homelessEncampment,
    ]);
    // Self-defense must beat even the maximum prosecution and jury rolls.
    defendant = Creature()
      ..location = sites.first
      ..base = sites.last
      ..rawSkill[Skill.law] = 50
      ..wantedForCrimes[Crime.theft] = 1;
  });

  test('acquittal cannot add another life sentence', () async {
    defendant.sentence = -1;
    await trial(defendant);
    expect(defendant.sentence, -1);
    expect(defendant.site?.type, SiteType.prison);
  });

  test('acquittal still credits a month against a fixed sentence', () async {
    defendant.sentence = 8;
    await trial(defendant);
    expect(defendant.sentence, 7);
    expect(defendant.site?.type, SiteType.prison);
  });

  test('credit for the final month releases the defendant', () async {
    defendant.sentence = 1;
    await trial(defendant);
    expect(defendant.sentence, 0);
    expect(defendant.site, defendant.base);
  });
}
