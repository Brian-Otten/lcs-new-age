import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/blind_time_log.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/justice/prison.dart' as custody;
import 'package:lcs_new_age/justice/trial.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _TrialConsole extends Console {
  String choice = 'c'; // Guilty plea.
  @override
  Future<String> getkey() async => choice;
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature defendant;
  late _TrialConsole screen;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      clearBlindLog();
      reseedRNG();
    });
    reseedRNG(seed: 9);
    gameState = GameState();
    console = screen = _TrialConsole();
    final city = City('City', 'City', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.courthouse,
      SiteType.prison,
      SiteType.homelessEncampment,
    ]);
    laws[Law.deathPenalty] = DeepAlignment.eliteLiberal;
    defendant = Creature()
      ..location = sites[1]
      ..base = sites.last
      ..deathPenalty = true
      ..sentence = 2;
    pool.add(defendant);
  });

  Future<void> escapeAndFaceTrial() async {
    final leader = Creature()..location = sites[1];
    pool.add(leader);
    custody.escape(leader, true);
    expect(defendant.location, sites.last);
    defendant.location = sites.first;
    await trial(defendant);
    expect(defendant.site?.type, SiteType.prison);
  }

  test(
    'a conviction after abolition cannot turn death row into a short term',
    () async {
      await escapeAndFaceTrial();
      expect(defendant.deathPenalty, isFalse);
      expect(defendant.sentence, -1);
    },
  );

  test('an acquittal after abolition cannot reschedule an execution', () async {
    screen.choice = 'b';
    defendant.rawSkill[Skill.law] = 50;
    await escapeAndFaceTrial();
    expect(defendant.deathPenalty, isFalse);
    expect(defendant.sentence, -1);
  });

  test('an existing death penalty remains in force where legal', () async {
    laws[Law.deathPenalty] = DeepAlignment.moderate;
    await escapeAndFaceTrial();
    expect(defendant.deathPenalty, isTrue);
    expect(defendant.sentence, 3);
  });

  test('abolition still commutes a sentence in prison to life', () async {
    await custody.prison(defendant);
    expect(defendant.deathPenalty, isFalse);
    expect(defendant.sentence, -1);
  });
}
