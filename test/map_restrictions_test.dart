import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';

void main() {
  setUp(() {
    for (final tile in levelMap.all) {
      tile.flag = SITEBLOCK_BLOCK | SITEBLOCK_RESTRICTED;
    }
  });

  SiteTile floor(int x, int y, {int z = 0, bool restricted = true}) =>
      levelMap[x][y][z]
        ..wall = false
        ..restricted = restricted;

  test(
    'unrestricted access propagates against map order without crossing walls',
    () {
      for (var x = 2; x < MAPX - 2; x++) {
        floor(x, 6);
      }
      floor(MAPX - 2, 6, restricted: false);
      final boundary = floor(1, 6);
      final isolated = floor(8, 8);
      final upstairs = floor(8, 6, z: 1);

      cleanSiteblockRestrictions();

      expect(levelMap[2][6][0].restricted, isFalse);
      expect(boundary.restricted, isTrue);
      expect(isolated.restricted, isTrue);
      expect(upstairs.restricted, isTrue);
    },
  );

  test('a guarded doorway unlocks once a second approach opens', () {
    final door = floor(10, 5)..door = true;
    floor(9, 5, restricted: false);
    floor(11, 5);
    floor(12, 5);
    cleanSiteblockRestrictions();
    expect(door.locked, isTrue);
    expect(door.restricted, isTrue);

    floor(13, 5, restricted: false);
    cleanSiteblockRestrictions();
    expect(door.restricted, isFalse);
    expect(door.locked, isFalse);
  });

  test('adjacent open sides are not opposite sides of a door', () {
    final door = floor(10, 8)..door = true;
    floor(10, 9, restricted: false);
    floor(9, 8, restricted: false);
    cleanSiteblockRestrictions();
    expect(door.locked, isTrue);
    expect(door.restricted, isTrue);
    floor(10, 7, restricted: false);
    cleanSiteblockRestrictions();
    expect(door.locked, isFalse);
    expect(door.restricted, isFalse);
  });
}
