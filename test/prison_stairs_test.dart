import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/sitemode/map_specials.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/sitemode/sitemap_from_tabscript.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    final position = (locx, locy, locz);
    addTearDown(() {
      locx = position.$1;
      locy = position.$2;
      locz = position.$3;
      resetSiteMap();
      reseedRNG();
    });
    resetSiteMap(fillWithWalls: true);
  });

  SiteTile open(int x, int floor) => levelMap[x][6][floor]..wall = false;

  void buildStairs() {
    (ConfigSiteScript('STAIRS_RANDOM')
          ..xstart = 4
          ..xend = 6
          ..ystart = 6
          ..yend = 6
          ..zend = 2)
        .build();
  }

  test(
    'the only landing on the middle floor stays usable for the return trip',
    () {
      open(4, 0);
      final landing = open(4, 1);
      final top = open(4, 2);
      buildStairs();

      expect(landing.special, TileSpecial.stairsDown);
      expect(top.special, TileSpecial.none);
    },
  );

  test('a missing first connection does not skip the next floor pair', () {
    open(4, 0);
    final middle = open(5, 1);
    final top = open(5, 2);
    buildStairs();

    expect(middle.special, TileSpecial.stairsUp);
    expect(top.special, TileSpecial.stairsDown);
  });

  test('stairs prefer matching restricted rooms over public rooms', () {
    final lobby = open(4, 0);
    open(4, 1);
    open(5, 0)..restricted = true;
    open(5, 1);
    final secure = open(6, 0)..restricted = true;
    open(6, 1)..restricted = true;
    buildStairs();

    expect(secure.special, TileSpecial.stairsUp);
    expect(lobby.special, TileSpecial.none);
  });

  test(
    'generated prison stairs allow a round trip between each pair of floors',
    () async {
      final original = sitemaps;
      addTearDown(() => sitemaps = original);
      sitemaps = [];
      expect(await readConfigFile('assets/maps/sitemaps.txt'), isTrue);
      for (int seed = 0; seed < 16; seed++) {
        resetSiteMap(fillWithWalls: true);
        reseedRNG(seed: seed);
        buildSite('GOVERNMENT_PRISON');
        for (int floor = 0; floor < 2; floor++) {
          final up = levelMap
              .allOnFloor(floor)
              .singleWhere((tile) => tile.special == TileSpecial.stairsUp);
          final down = levelMap
              .allOnFloor(floor + 1)
              .singleWhere((tile) => tile.special == TileSpecial.stairsDown);
          final reason = 'seed $seed, floor $floor';
          expect(up.blocked, isFalse, reason: reason);
          expect(down.blocked, isFalse, reason: reason);
          locx = up.x;
          locy = up.y;
          locz = up.z;
          await useTileSpecial();
          expect(currentTile, same(down), reason: reason);
          await useTileSpecial();
          expect(currentTile, same(up), reason: reason);
        }
      }
    },
  );
}
