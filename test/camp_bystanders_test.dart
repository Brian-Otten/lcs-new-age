import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/siege.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart' show ENCMAX;
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _FirstPrompt extends Console {
  @override
  Future<String> getkey() async => throw this;
}

void main() {
  setUpAll(ensureGameDataLoaded);

  Future<void> startDefense(SiteType type, int seed) async {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      reseedRNG();
    });
    gameState = GameState();
    final input = _FirstPrompt();
    console = input;
    final city = City('City', 'City', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.whiteHouse,
      SiteType.ceoHouse,
      SiteType.policeStation,
      type,
    ]);
    final Site home = sites.last..siege.activeSiegeType = SiegeType.police;
    activeSafehouse = home;
    squads.add(Squad());
    activeSquad = squads.single;
    pool.add(
      Creature()
        ..align = Alignment.liberal
        ..squad = activeSquad
        ..base = home
        ..location = home,
    );
    reseedRNG(seed: seed);
    await expectLater(sallyForthPart3(home), throwsA(same(input)));
  }

  test(
    'both groups of camp bystanders join without exceeding capacity',
    () async {
      // The first group here has one bystander; the second has three slots.
      await startDefense(SiteType.homelessEncampment, 0);
      expect(encounter.length, inInclusiveRange(8, ENCMAX));
      expect(encounter.take(6).every((p) => p.type.lawEnforcement), isTrue);
      expect(encounter.skip(6).every((p) => p.isLiberal), isTrue);
    },
  );

  test('a warehouse still faces only the full police team', () async {
    await startDefense(SiteType.warehouse, 1);
    expect(encounter.length, ENCMAX);
    expect(encounter.every((p) => p.type.lawEnforcement), isTrue);
  });
}
