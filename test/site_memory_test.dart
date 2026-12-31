import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final original = gameState;
    addTearDown(() {
      gameState = original;
      resetSiteMap();
      reseedRNG();
    });
    gameState = GameState();
    final city = City('Town', 'T', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([SiteType.warehouse]);
    squads.add(Squad());
    activeSquad = squads.single;
    activeSite = sites.single;
    reseedRNG(seed: 47);
  });

  test(
    'an old map change beyond a boundary cannot stop a site visit',
    () async {
      final site = sites.single;
      site.changes = [
        SiteTileChange(-1, 4, 0, SITEBLOCK_GRAFFITI_CCS),
        SiteTileChange(3, 3, 0, SITEBLOCK_GRAFFITI),
        SiteTileChange(MAPX, 4, 0, SITEBLOCK_DEBRIS),
        SiteTileChange(4, MAPY, 0, SITEBLOCK_GRAFFITI_CCS),
        SiteTileChange(4, 4, MAPZ, SITEBLOCK_DEBRIS),
        SiteTileChange(2, 2, 0, SITEBLOCK_DEBRIS),
      ];
      await initsite(site);
      expect(levelMap[3][3][0].graffitiLCS, isTrue);
      expect(levelMap[2][2][0].blocked, isFalse);
      expect(levelMap[2][2][0].flag & SITEBLOCK_DEBRIS, isNot(0));
      expect(levelMap[0][4][0].graffitiCCS, isFalse);
      expect(site.changes, hasLength(6));
    },
  );

  test('changes on the last tile of the highest floor still apply', () async {
    final site = sites.single;
    site.changes.add(
      SiteTileChange(MAPX - 1, MAPY - 1, MAPZ - 1, SITEBLOCK_GRAFFITI_CCS),
    );
    await initsite(site);
    expect(levelMap.last.last.last.graffitiCCS, isTrue);
  });
}
