import 'package:flutter_test/flutter_test.dart' hide escape;
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/justice/prison.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';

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
    });
    gameState = GameState();
    console = _TestConsole();
    final city = City('City', 'City', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.whiteHouse,
      SiteType.ceoHouse,
      SiteType.prison,
      SiteType.homelessEncampment,
    ]);
  });

  test(
    'monthly cleanup records no second death for an executed prisoner',
    () async {
      laws[Law.deathPenalty] = DeepAlignment.moderate;
      final prisoner = Creature()
        ..align = Alignment.liberal
        ..deathPenalty = true
        ..sentence = 1
        ..location = sites[2];
      final survivor = Creature()..location = sites[2];
      final elsewhere = Creature()
        ..alive = false
        ..location = sites.last;
      pool.addAll([prisoner, survivor, elsewhere]);

      await prison(prisoner);
      expect(prisoner.alive, isFalse);
      expect(stats.martyrs, 1);
      clearDeceasedPrisoners();

      expect(stats.martyrs, 1);
      expect(prisoner.location, isNull);
      expect(survivor.site?.type, SiteType.prison);
      expect(elsewhere.site?.type, SiteType.homelessEncampment);
    },
  );

  test('a later riot leaves the dead in prison for cleanup', () {
    final deceased = Creature()
      ..location = sites[2]
      ..alive = false;
    final leader = Creature()..location = sites[2];
    final other = Creature()..location = sites[2];
    pool.addAll([deceased, leader, other]);

    escape(leader, true);

    expect(other.site?.type, SiteType.homelessEncampment);
    expect(deceased.site?.type, SiteType.prison);
    expect(deceased.isCriminal, isFalse);
    clearDeceasedPrisoners();
    expect(deceased.location, isNull);
  });
}
