import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/sitemode.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _Input extends Console {
  int prompts = 0;

  @override
  Future<String> getkey() async {
    // Wait for a new encounter, step back outside, accept the default name.
    if (++prompts == 1) return 's';
    if (prompts > 20) fail('Did not finish the visit');
    return locy == 0 ? 'Enter' : 'w';
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  for (final (carrierId, hostageId, offended) in [
    (CreatureTypeIds.officeWorker, CreatureTypeIds.radioPersonality, true),
    (CreatureTypeIds.officeWorker, CreatureTypeIds.newsAnchor, true),
    (CreatureTypeIds.newsAnchor, CreatureTypeIds.officeWorker, false),
    (CreatureTypeIds.officeWorker, CreatureTypeIds.officeWorker, false),
  ]) {
    test('witnesses see $carrierId carrying $hostageId', () async {
      final oldState = gameState;
      final oldConsole = console;
      addTearDown(() {
        chaseSequence?.chaseAnimation.stop();
        gameState = oldState;
        console = oldConsole;
      });
      gameState = GameState();
      console = _Input();
      reseedRNG(seed: 11);
      final city = City('Washington', 'DC', '');
      cities.add(city);
      city.addDistrict('Central', '').addSites([
        SiteType.bank,
        SiteType.whiteHouse,
        SiteType.ceoHouse,
        SiteType.homelessEncampment,
        SiteType.policeStation,
        SiteType.courthouse,
        SiteType.prison,
      ]);
      final bank = sites.first;
      final home = sites.firstWhere(
        (s) => s.type == SiteType.homelessEncampment,
      )..controller = SiteController.lcs;
      squads.add(Squad());
      activeSquad = squads.single;
      final hostage = Creature()
        ..typeId = hostageId
        ..align = Alignment.conservative;
      final carrier = Creature()
        ..typeId = carrierId
        ..squad = activeSquad
        ..base = home
        ..location = home
        ..align = Alignment.liberal
        ..equippedClothing = Clothing('CLOTHING_CLOTHES')
        ..prisoner = hostage;
      pool.add(carrier);
      sitestory = NewsStory.unpublished(NewsStories.squadSiteAction)
        ..loc = bank;

      await siteMode(bank);

      expect(hostage.kidnapped, isTrue);
      expect(offendedAngryRuralMobs, offended);
    });
  }
}
