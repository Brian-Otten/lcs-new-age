import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/siege.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _TestConsole extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Site home;
  late Creature injured;
  late Creature deceased;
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
      SiteType.warehouse,
      SiteType.homelessEncampment,
    ]);
    home = sites[3]..controller = SiteController.lcs;
    injured = Creature()
      ..align = Alignment.liberal
      ..location = home
      ..blood = 1;
    deceased = Creature()
      ..align = Alignment.liberal
      ..location = home
      ..die();
    final elsewhere = Creature()
      ..align = Alignment.liberal
      ..location = sites.last;
    pool.addAll([injured, deceased, elsewhere]);
    expect(stats.martyrs, 1);
  });

  test('a CCS bombing can only injure or kill living residents', () async {
    ccsState = CCSStrength.attacks;
    home.siege
      ..timeUntilCops = -3
      ..timeuntilccs = 0;
    reseedRNG(seed: 13); // Car bomb and two successful hit rolls.
    await siegeCheck();

    expect(injured.alive, isFalse);
    expect(deceased.blood, 0);
    expect(stats.martyrs, 2);
  });

  test(
    'surrender clears the safehouse without recording earlier deaths again',
    () async {
      home.siege.activeSiegeType = SiegeType.ccs;
      await giveUp(home);

      expect(injured.alive, isFalse);
      expect(injured.location, isNull);
      expect(deceased.location, isNull);
      expect(stats.martyrs, 2);
    },
  );
}
