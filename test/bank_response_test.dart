import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/map_specials.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/sitemode/sitemode.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _Input extends Console {
  bool entering = false;

  @override
  Future<String> getkey() async {
    if (entering) throw this;
    return ' ';
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  test(
    'the two-team vault limit resets on entry even if the alarm runs long before looting',
    () async {
      final oldState = gameState;
      final oldConsole = console;
      final oldChase = chaseSequence;
      final position = (locx, locy, locz);
      addTearDown(() {
        gameState = oldState;
        console = oldConsole;
        chaseSequence = oldChase;
        locx = position.$1;
        locy = position.$2;
        locz = position.$3;
        resetSiteMap();
        reseedRNG();
      });
      gameState = GameState();
      final input = _Input();
      console = input;
      reseedRNG(seed: 11);
      final city = City('Washington', 'DC', '');
      cities.add(city);
      city.addDistrict('Central', '').addSites([
        SiteType.bank,
        SiteType.homelessEncampment,
        SiteType.whiteHouse,
        SiteType.ceoHouse,
      ]);
      squads.add(Squad());
      activeSquad = squads.single;
      pool.add(
        Creature()
          ..name = 'Leader'
          ..align = Alignment.liberal
          ..squad = activeSquad
          ..base = sites[1]
          ..location = sites[1],
      );
      final bank = sites.first;
      final responseSeed = List.generate(32, (i) => i).firstWhere((seed) {
        reseedRNG(seed: seed);
        return oneIn(2);
      });

      for (int visit = 1; visit <= 2; visit++) {
        sitestory = NewsStory.unpublished(NewsStories.squadSiteAction)
          ..loc = bank;
        // Stop after site initialization, before handing control to the player.
        input.entering = true;
        await expectLater(siteMode(bank), throwsA(same(input)));
        input.entering = false;
        siteAlarm = true;
        postAlarmTimer = 81;
        for (int attempt = 1; attempt <= 3; attempt++) {
          encounter.clear();
          currentTile.special = TileSpecial.bankMoney;
          reseedRNG(seed: responseSeed);
          await specialBankMoney();
          expect(
            encounter,
            hasLength(attempt <= 2 ? 9 : 0),
            reason: 'visit $visit, pickup $attempt',
          );
          expect(
            encounter.every((guard) => guard.typeId == CreatureTypeIds.swat),
            isTrue,
          );
        }
      }
    },
  );
}
