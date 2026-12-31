import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/advance.dart';
import 'package:lcs_new_age/sitemode/haul_kidnap.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/utils/game_options.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _Input extends Console {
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
    gameState = GameState()..mode = GameMode.site;
    console = _Input();
    final city = City('Washington', 'DC', '');
    cities.add(city);
    city.addDistrict('Downtown', '').addSites([
      SiteType.whiteHouse,
      SiteType.ceoHouse,
    ]);
    squads.add(Squad());
    activeSquad = squads.single;
  });

  Creature member() => Creature()
    ..align = Alignment.liberal
    ..squad = activeSquad;

  test(
    'fatal fire ends wound processing before bleeding kills the same member',
    () async {
      final oldTone = gameOptions.lighterTone;
      final oldFlags = currentTile.flag;
      addTearDown(() {
        gameOptions.lighterTone = oldTone;
        currentTile.flag = oldFlags;
      });
      gameOptions.lighterTone = true;
      final patient = member()..blood = 1;
      patient.body.parts.first.bleeding = 3;
      currentTile.firePeak = true;
      // Keep the wound open, then trigger a lethal fire roll.
      var seed = 0;
      while (true) {
        final random = Random(seed);
        if (random.nextInt(300) > 50 &&
            random.nextInt(3) != 0 &&
            random.nextInt(10) > 0) {
          break;
        }
        seed++;
      }
      reseedRNG(seed: seed);

      await advancecreature(patient);

      expect(patient.alive, isFalse);
      expect(stats.martyrs, 1);
    },
  );

  test('leaving a body behind does not record another casualty', () async {
    final lost = member()..die();
    expect(stats.martyrs, 1);
    await squadHaulImmobileAllies(true);
    expect(squad, isEmpty);
    expect(lost.location, isNull);
    expect(stats.martyrs, 1);
  });

  test('dropping a hauled body does not record another casualty', () async {
    final lost = member()..die();
    final carrier = member()..prisoner = lost;
    squad.remove(lost);
    await freehostage(carrier, FreeHostageMessage.none);
    expect(carrier.prisoner, isNull);
    expect(lost.squad, isNull);
    expect(stats.martyrs, 1);
  });
}
