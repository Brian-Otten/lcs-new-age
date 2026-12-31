import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/sitemode/sitemode.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  late Site home;
  setUp(() {
    final original = gameState;
    final start = (locx, locy, locz);
    addTearDown(() {
      gameState = original;
      locx = start.$1;
      locy = start.$2;
      locz = start.$3;
      resetSiteMap();
      reseedRNG();
    });
    // With no active squad, siteMode uses the prepared map and returns
    // immediately after placing the defenders and attackers.
    gameState = GameState();
    final city = City('Town', 'T', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([SiteType.warehouse]);
    home = sites.single;
    home.siege.activeSiegeType = SiegeType.police;
    reseedRNG(seed: 47);
    resetSiteMap(fillWithWalls: true);
  });

  test(
    'a siege never starts on an exit when a floor tile is available',
    () async {
      for (final tile in levelMap.range(23, 13, 0, 48, 16, 1)) {
        tile.wall = false;
        tile.exit = true;
      }
      for (int x = 30; x <= 40; x++) {
        levelMap[x][1][0].wall = false;
      }
      await siteMode(home);
      expect(currentTile.exit, isFalse);
      expect(currentTile.blocked, isFalse);
      expect(currentTile.burning, isFalse);
      expect(locz, 0);
    },
  );

  test(
    'a normal siege starts in the central rows and on the ground floor',
    () async {
      resetSiteMap();
      locz = 4;
      await siteMode(home);
      expect(locx, inInclusiveRange(23, 47));
      expect(locy, inInclusiveRange(13, 15));
      expect(locz, 0);
    },
  );
}
