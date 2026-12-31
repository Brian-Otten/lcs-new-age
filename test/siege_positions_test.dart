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

  test('a tank and a squad never share the same entrance tile', () async {
    home.siege.escalationState = SiegeEscalation.tanks;
    for (int x = 30; x <= 35; x++) {
      levelMap[x][1][0].wall = false;
    }
    levelMap[35][14][0].wall = false;
    await siteMode(home);
    final front = levelMap.allOnFloor(0);
    expect(front.where((t) => t.siegeHeavyUnit), hasLength(1));
    expect(front.any((t) => t.siegeHeavyUnit && t.siegeUnit), isFalse);
    expect(front.where((t) => t.siegeUnit), hasLength(5));
    expect(home.siege.tanks, 1);
  });

  test(
    'a blocked tank entrance cannot create an invisible tank inside a wall',
    () async {
      home.siege.escalationState = SiegeEscalation.tanks;
      for (int x = 30; x <= 40; x++) {
        levelMap[x][2][0].wall = false;
      }
      levelMap[35][14][0].wall = false;
      await siteMode(home);
      final front = levelMap.allOnFloor(0);
      expect(front.any((t) => t.siegeHeavyUnit && t.blocked), isFalse);
      expect(front.where((t) => t.siegeHeavyUnit), hasLength(home.siege.tanks));
      expect(front.where((t) => t.siegeUnit), hasLength(6));
    },
  );

  test('bollards still exclude tanks and leave six ordinary squads', () async {
    resetSiteMap();
    home.compound.bollards = true;
    home.siege.escalationState = SiegeEscalation.bombers;
    await siteMode(home);
    final front = levelMap.allOnFloor(0);
    expect(front.where((t) => t.siegeHeavyUnit), isEmpty);
    expect(front.where((t) => t.siegeUnit), hasLength(6));
    expect(home.siege.tanks, 0);
  });
}
