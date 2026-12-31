import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/blind_time_log.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/justice/trial.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _Defense extends Console {
  final messages = <String>[];

  @override
  Future<String> getkey() async {
    if (messages.last.contains('Jury selection is first')) reseedRNG(seed: 17);
    return 'b';
  }

  @override
  void addstr(String s, {String? mouseClickKey}) {
    messages.add(s);
    super.addstr(s, mouseClickKey: mouseClickKey);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature defendant;
  late Site court;
  late Site home;
  late _Defense input;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      clearBlindLog();
      reseedRNG();
    });
    gameState = GameState();
    input = _Defense();
    console = input;
    for (final name in ['Home', 'Visiting']) {
      final city = City(name, name, '');
      cities.add(city);
      city.addDistrict('Central', '').addSites([
        SiteType.courthouse,
        SiteType.prison,
        SiteType.homelessEncampment,
      ]);
    }
    home = cities.first.sites.last..controller = SiteController.lcs;
    court = cities.last.sites.first;
    defendant = Creature()
      ..location = court
      ..base = home
      ..wantedForCrimes[Crime.terrorism] = 1;
  });

  test(
    'a hung jury returns a visiting defendant to the original courthouse',
    () async {
      // At 50% public support, both self-defense and the jury score 66.
      publicOpinion.updateAll((_, _) => 50);
      defendant.rawSkill[Skill.law] = 6;
      await trial(defendant);

      expect(input.messages, contains('The case will be re-tried next month.'));
      expect(defendant.site, same(court));
      expect(defendant.base, same(home));
    },
  );

  test('a defendant without a base returns to the local camp', () async {
    defendant.base = null;
    defendant.rawSkill[Skill.law] = 50;
    await trial(defendant);
    expect(defendant.base, same(court.city.sites.last));
    expect(defendant.site, same(defendant.base));
  });

  for (final witnesses in [1, 2]) {
    test('a sleeper judge reports blocked testimony (count $witnesses)', () async {
      pool.add(Creature()
        ..typeId = CreatureTypeIds.liberalJudge
        ..sleeperAgent = true
        ..location = court
        ..infiltration = 1);
      defendant.confessions = witnesses;
      defendant.rawSkill[Skill.law] = 50;
      await trial(defendant);
      final expected = witnesses == 1 ? 'an ex-LCS member' : '2 ex-LCS members';
      expect(input.messages.join(), contains('The judge has blocked $expected'));
      expect(input.messages.join(), isNot(contains('will testify against')));
      expect(defendant.confessions, 0);
    });
  }

  test('ordinary testimony is still announced without a sleeper judge', () async {
    defendant.confessions = 1;
    defendant.rawSkill[Skill.law] = 50;
    await trial(defendant);
    expect(input.messages.join(), contains('A former LCS member will testify'));
  });

  test(
    'only the local judge intervenes before an acquittal returns the defendant home',
    () async {
      for (final city in cities) {
        pool.add(
          Creature()
            ..name = city.name
            ..typeId = CreatureTypeIds.liberalJudge
            ..sleeperAgent = true
            ..location = city.sites.first
            ..infiltration = 1,
        );
      }
      defendant.rawSkill[Skill.law] = 50;

      await trial(defendant);

      expect(
        input.messages.join(),
        contains('Sleeper Visiting reads the charges'),
      );
      expect(defendant.site, same(home));
    },
  );
}
