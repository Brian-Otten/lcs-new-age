import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';

void main() {
  setUp(() {
    for (final tile in levelMap.all) {
      tile.flag = SITEBLOCK_BLOCK;
      tile.special = TileSpecial.none;
    }
  });

  SiteTile open(int x, int floor, [TileSpecial special = TileSpecial.none]) =>
      levelMap[x][6][floor]
        ..wall = false
        ..special = special;

  test('exploration follows connected stairs and stops at closed doors', () {
    open(5, 0, TileSpecial.stairsUp);
    final landing = open(5, 1, TileSpecial.stairsDown);
    final room = open(6, 1);
    final door = open(7, 1)..door = true;
    final hidden = open(8, 1);
    final disconnected = open(5, 2);

    floodVisitAllTiles(5, 6, 0);

    expect(landing.known, isTrue);
    expect(room.known, isTrue);
    expect(door.known, isTrue);
    expect(hidden.known, isFalse);
    expect(disconnected.known, isFalse);
  });

  test('exploration also descends from an upstairs entrance', () {
    open(5, 1, TileSpecial.stairsDown);
    open(5, 0, TileSpecial.stairsUp);
    final hallway = open(4, 0);

    floodVisitAllTiles(5, 6, 1);

    expect(hallway.known, isTrue);
  });

  test('stairs never index a floor beyond the map', () {
    final top = open(5, MAPZ - 1, TileSpecial.stairsUp);
    final bottom = open(5, 0, TileSpecial.stairsDown);
    floodVisitAllTiles(5, 6, MAPZ - 1);
    floodVisitAllTiles(5, 6, 0);
    expect(top.known, isTrue);
    expect(bottom.known, isTrue);
  });
}
