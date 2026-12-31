import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/sitemode.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.onArrival, this.keys);
  final void Function() onArrival;
  final List<String> keys;
  int index = 0;

  @override
  Future<String> getkey() async {
    // Set the raid outcome after siteMode resets the map and crime counter.
    if (index == 0) onArrival();
    return keys[index++];
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Site home;
  late Site hideout;
  late Creature raider;
  late Creature sleeper;

  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    final oldChase = chaseSequence;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      chaseSequence = oldChase;
    });
    gameState = GameState();
    chaseSequence = null;
    reseedRNG(seed: 11);
    final city = City('Washington', 'DC', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.barAndGrill,
      SiteType.homelessEncampment,
      SiteType.policeStation,
      SiteType.whiteHouse,
      SiteType.ceoHouse,
    ]);
    hideout = sites.first..controller = SiteController.ccs;
    home = sites[1]..controller = SiteController.lcs;
    squads.add(Squad());
    activeSquad = squads.single;
    Creature member(Site base) => Creature()
      ..align = Alignment.liberal
      ..location = base
      ..base = base;

    raider = member(home)..squad = activeSquad;
    sleeper = member(hideout)
      ..typeId = CreatureTypeIds.ccsVigilante
      ..sleeperAgent = true;
    // The squad can be lost without ending the entire game.
    pool.addAll([member(home), raider, sleeper]);
    sitestory = NewsStory.unpublished(NewsStories.squadSiteAction)
      ..loc = hideout;
  });

  void expectEvacuation() {
    expect(mode, GameMode.base);
    expect(sleeper.sleeperAgent, isFalse);
    expect(sleeper.base, same(home));
    expect(sleeper.location, same(home));
  }

  test('a wiped-out squad can still expose a CCS sleeper', () async {
    console = _Input(() {
      siteCrime = 100;
      raider.die();
    }, ['0', 'c', ' ']);

    await siteMode(hideout);

    expect(squad, isEmpty);
    expect(newsStories.single.type, NewsStories.squadKilledInSiteAction);
    expectEvacuation();
  });

  test(
    'surrender during the exit chase leaves a home for the sleeper',
    () async {
      console = _Input(() {
        siteCrime = 100;
        siteAlarm = true;
        postAlarmTimer = 100;
        raider.wantedForCrimes[Crime.theft] = 1;
      }, ['w', ' ', 'g', ' ', ' ']);

      await siteMode(hideout);

      expect(squad, isEmpty);
      expect(raider.site?.type, SiteType.policeStation);
      expectEvacuation();
    },
  );

  test('a surviving squad takes the exposed sleeper home', () async {
    console = _Input(() => siteCrime = 100, ['w', ' ']);
    await siteMode(hideout);
    expect(squad, [raider]);
    expectEvacuation();
  });

  test('a quiet visit leaves the sleeper in place', () async {
    console = _Input(() {}, ['w']);
    await siteMode(hideout);
    expect(sleeper.sleeperAgent, isTrue);
    expect(sleeper.location, same(hideout));
  });
}
