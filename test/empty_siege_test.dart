import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/daily/siege.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/loot.dart';
import 'package:lcs_new_age/items/loot_type.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _SiegeConsole extends Console {
  int messages = 0;
  @override
  Future<String> getkey() async {
    messages++;
    return ' ';
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  test(
    'each empty safehouse is cleared without rolling more siege events',
    () async {
      final old = console;
      addTearDown(() => console = old);
      final display = _SiegeConsole();
      console = display;
      gameState = GameState();
      final city = City('Test', 'T', '');
      cities.add(city);
      city.addDistrict('A', 'A').addSites([
        SiteType.homelessEncampment,
        SiteType.warehouse,
      ]);
      sites.first.siege.activeSiegeType = SiegeType.police;
      sites.last.siege.activeSiegeType = SiegeType.ccs;
      for (final home in sites) {
        home.loot.add(Loot(LootTypeIds.recycledCloth));
      }

      reseedRNG(seed: 41);
      await siegeTurn();
      expect(nextRngSeed, Random(41).nextInt(0x7fffffff));
      expect(display.messages, 2);
      for (final home in sites) {
        expect(home.siege.underSiege, isFalse);
        expect(home.loot, isEmpty);
      }
      expect(sites.last.controller, SiteController.ccs);
    },
  );
}
