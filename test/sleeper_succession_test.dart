import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/monthly/sleeper_update.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/politics.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _TestConsole extends Console {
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
      reseedRNG();
    });
    gameState = GameState();
    console = _TestConsole();
    final city = City('City', 'City', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.whiteHouse,
      SiteType.ceoHouse,
      SiteType.policeStation,
      SiteType.homelessEncampment,
    ]);
  });

  for (final assignment in [
    ActivityType.sleeperEmbezzle,
    ActivityType.sleeperSteal,
    ActivityType.sleeperSpy,
  ]) {
    test(
      'impeachment during $assignment promotes the existing VP once',
      () async {
        final vicePresident = execName[Exec.vicePresident];
        exec[Exec.vicePresident] = DeepAlignment.liberal;
        final president = uniqueCreatures.president
          ..sleeperAgent = true
          ..activity = Activity(assignment)
          ..infiltration = 0;
        pool.add(president);

        reseedRNG(seed: 2);
        await sleeperEffect(president, {});
        expect(president.sleeperAgent, isFalse);
        expect(execName[Exec.president], same(vicePresident));
        expect(exec[Exec.president], DeepAlignment.liberal);
        expect(execName[Exec.vicePresident], isNot(same(vicePresident)));
      },
    );
  }

  test(
    'an ordinary sleeper is arrested without changing the presidency',
    () async {
      final president = uniqueCreatures.president;
      final agent = Creature()
        ..location = sites.first
        ..sleeperAgent = true
        ..activity = Activity(ActivityType.sleeperEmbezzle)
        ..infiltration = 0;
      pool.add(agent);
      reseedRNG(seed: 2);
      await sleeperEffect(agent, {});
      expect(agent.site?.type, SiteType.policeStation);
      expect(agent.wantedForCrimes[Crime.embezzlement], 1);
      expect(uniqueCreatures.president, same(president));
    },
  );
}
