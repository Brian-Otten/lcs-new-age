import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/loot.dart';
import 'package:lcs_new_age/items/loot_type.dart';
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
    'a trapped base spreads the thirty traps over distinct empty tiles',
    () async {
      for (final tile in levelMap.range(30, 0, 0, 41, 8, 1)) {
        tile.wall = false;
      }
      levelMap[35][14][0].wall = false;
      home.compound.boobyTraps = true;
      home.loot.add(Loot(LootTypeIds.recycledCloth));
      await siteMode(home);
      final placed = levelMap.allOnFloor(0).where((tile) => tile.siegeTrap);
      expect(placed, hasLength(30));
      expect(
        placed.any((t) => t.loot || t.losObstructed || t.siegeUnit),
        isFalse,
      );
    },
  );

  test(
    'a full floor skips traps when all usable tiles hold supplies',
    () async {
      for (int x = 30; x <= 36; x++) {
        levelMap[x][1][0].wall = false;
      }
      levelMap[35][14][0].wall = false;
      home.compound.boobyTraps = true;
      home.loot.addAll(
        List.generate(10, (_) => Loot(LootTypeIds.recycledCloth)),
      );
      await siteMode(home);
      final ground = levelMap.allOnFloor(0);
      expect(ground.where((t) => t.loot), hasLength(8));
      expect(ground.any((t) => t.siegeTrap), isFalse);
    },
  );

  test('stash placement caps at ten, using indoor floor space first', () async {
    resetSiteMap();
    for (final tile in levelMap.allOnFloor(0)) {
      tile.outdoor = true;
    }
    for (int i = 1; i <= 5; i++) {
      levelMap[i][13][0].outdoor = false;
    }
    home.loot.addAll(List.generate(15, (_) => Loot(LootTypeIds.recycledCloth)));
    await siteMode(home);
    final loot = levelMap.allOnFloor(0).where((tile) => tile.loot);
    expect(loot, hasLength(10));
    expect(loot.where((t) => !t.outdoor), hasLength(5));
    expect(home.loot, hasLength(15));
  });
}
