import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/activities/fundraising.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/title_screen/world.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _Surrender extends Console {
  final _keys = [' ', ' ', 'g', ' '];
  @override
  Future<String> getkey() async => _keys.removeAt(0);
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature baker;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    final oldChase = chaseSequence;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      chaseSequence = oldChase;
      reseedRNG();
    });
    gameState = GameState();
    makeWorld();
    console = _Surrender();
    laws[Law.drugs] = DeepAlignment.archConservative;
    final home = sites.firstWhere((s) => s.type == SiteType.homelessEncampment);
    baker = Creature()
      ..align = Alignment.liberal
      ..name = 'Baker'
      ..base = home
      ..location = home
      ..activity = Activity(ActivityType.sellDrugs);
    pool.add(baker);
  });

  test(
    'a seller arrested in a police search earns no sale or sales training',
    () async {
      // Trigger a search, fail the street smarts check and give up in the chase.
      reseedRNG(seed: 26);
      await doActivitySellBrownies([baker]);
      expect(baker.site?.type, SiteType.policeStation);
      expect(baker.wantedForCrimes[Crime.drugDistribution], 1);
      expect(baker.income, 0);
      expect(ledger.dailyIncome[Income.brownies], 0);
      expect(ledger.funds, 0);
      expect(baker.skillXP(Skill.business), 0);
    },
  );

  test('a seller who avoids the police search earns a single sale', () async {
    reseedRNG(seed: 0);
    await doActivitySellBrownies([baker]);
    expect(baker.site, same(baker.base));
    expect(baker.income, greaterThan(0));
    expect(ledger.dailyIncome[Income.brownies], baker.income);
    expect(ledger.funds, baker.income);
    expect(baker.skillXP(Skill.business), 5);
  });
}
