import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/monthly/sleeper_update.dart';
import 'package:lcs_new_age/newspaper/ccs_storyline.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/politics.dart';
import 'package:lcs_new_age/sitemode/fight.dart';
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

  City previousVisit() {
    final other = City('Other', 'Other', '');
    cities.add(other);
    other.addDistrict('Far', '').addSites([
      SiteType.warehouse,
      SiteType.policeStation,
    ]);
    activeSite = other.sites.first;
    return other;
  }

  for (final task in [
    ActivityType.sleeperEmbezzle,
    ActivityType.sleeperSteal,
  ]) {
    test('an arrest for $task uses the workplace city', () async {
      final previous = previousVisit();
      final agent = Creature()
        ..location = sites.first
        ..workLocation = sites.first
        ..sleeperAgent = true
        ..activity = Activity(task)
        ..infiltration = 0;
      pool.add(agent);

      reseedRNG(seed: 2);
      await sleeperEffect(agent, {});

      expect(agent.site?.type, SiteType.policeStation);
      expect(agent.site?.city, same(cities.first));
      expect(activeSite?.city, same(previous));
    });
  }

  test('a CCS raid books each sleeper in their own city', () async {
    final other = previousVisit();
    for (final city in cities) {
      pool.add(
        Creature.fromId(CreatureTypeIds.ccsVigilante)
          ..workLocation = city.sites.first
          ..location = city.sites.first
          ..sleeperAgent = true,
      );
    }

    await ccsFbiRaidStory();

    expect(pool.map((p) => p.site?.type), everyElement(SiteType.policeStation));
    expect(pool.map((p) => p.site?.city), [cities.first, other]);
  });

  test('an on-site capture still uses the active site', () async {
    final other = previousVisit();
    final visitor = Creature()
      ..location = sites.first
      ..workLocation = sites.first;

    await captureCreature(visitor);

    expect(visitor.site?.type, SiteType.policeStation);
    expect(visitor.site?.city, same(other));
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
