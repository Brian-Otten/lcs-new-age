import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _GuardedTile extends SiteTile {
  _GuardedTile(super.x, super.y, super.z);
  int reads = 0;
  @override
  int get flag {
    if (++reads > 40) throw StateError('repeatedly sampled an exhausted floor');
    return super.flag;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Site site;
  setUp(() {
    final original = gameState;
    final previous = levelMap;
    addTearDown(() {
      gameState = original;
      levelMap = previous;
      reseedRNG();
    });
    gameState = GameState();
    final city = City('Town', 'T', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.publicPark,
      SiteType.drugHouse,
      SiteType.tenement,
    ]);
    site = sites.first;
    levelMap = List.generate(
      MAPX,
      (x) => List.generate(
        MAPY,
        (y) => List.generate(MAPZ, (z) => _GuardedTile(x, y, z)),
      ),
    );
    resetSiteMap(fillWithWalls: true);
    reseedRNG(seed: 47);
  });

  test('a sealed map cannot loop forever trying to meet a graffiti quota', () {
    addSiteGraffiti(site, 5);
    expect(site.changes, isEmpty);
  });

  test('a single eligible wall gets one new tag when more were requested', () {
    final only = levelMap[12][12][0]..wall = false;
    final tagged = levelMap[18][12][0]
      ..wall = false
      ..graffitiCCS = true;
    final restricted = levelMap[19][15][0]
      ..wall = false
      ..restricted = true;
    final exit = levelMap[22][15][0]
      ..wall = false
      ..exit = true;
    addSiteGraffiti(site, 5);
    expect(site.changes, hasLength(1));
    expect(only.graffitiOther, isTrue);
    expect(tagged.graffitiOther, isFalse);
    expect(restricted.graffitiOther, isFalse);
    expect(exit.graffitiOther, isFalse);
  });

  test(
    'a drug house allows a restricted wall and a tenement has six floors',
    () {
      final restricted = levelMap[20][15][0]
        ..wall = false
        ..restricted = true;
      levelMap[22][13][5].wall = false;
      levelMap[23][14][6].wall = false;
      addSiteGraffiti(sites[1], 1);
      expect(restricted.graffitiOther, isTrue);
      addSiteGraffiti(sites.last, 1);
      expect(sites.last.changes.single.z, 5);
      expect(levelMap[23][14][6].graffitiOther, isFalse);
    },
  );
}
