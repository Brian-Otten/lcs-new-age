import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/sitemode/map_specials.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/sitemode/sitemap_from_dame.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    final previous = (locx, locy, locz);
    addTearDown(() {
      locx = previous.$1;
      locy = previous.$2;
      locz = previous.$3;
      resetSiteMap();
    });
    expect(await readDAMEMap('WhiteHouse'), isTrue);
  });

  test('the entrance stairs reveal the downstairs path to the lawn', () {
    // The squad enters on the second floor.
    floodVisitAllTiles(MAPX ~/ 2, 1, 1);
    expect(levelMap[23][1][0].known, isTrue);
  });

  test('every White House staircase can be used in both directions', () async {
    final stairs = levelMap.all.where(
      (tile) =>
          tile.special == TileSpecial.stairsUp ||
          tile.special == TileSpecial.stairsDown,
    );
    expect(stairs, isNotEmpty);
    for (final tile in stairs) {
      locx = tile.x;
      locy = tile.y;
      locz = tile.z;
      final direction = tile.special == TileSpecial.stairsUp ? 1 : -1;
      await useTileSpecial();
      expect(locz, tile.z + direction);
      expect(
        currentTile.blocked,
        isFalse,
        reason: 'Blocked landing at ($locx, $locy, $locz)',
      );
      await useTileSpecial();
      expect(currentTile, same(tile));
    }
  });
}
