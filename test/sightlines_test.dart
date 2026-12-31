import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/sitemode/site_display.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';

void main() {
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    final oldPosition = (locx, locy, locz);
    addTearDown(() {
      locx = oldPosition.$1;
      locy = oldPosition.$2;
      locz = oldPosition.$3;
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState();
    activeSite = Site(SiteType.bank);
    console = Console();
    for (final tile in levelMap.all) {
      tile.flag = 0;
      tile.inLOS = false;
    }
  });

  void draw(int x, int y, int z) {
    locx = x;
    locy = y;
    locz = z;
    printSiteMapSmall(x, y, z);
  }

  test('walking changes visibility without forgetting explored tiles', () {
    draw(10, 10, 0);
    expect(levelMap.all.where((tile) => tile.inLOS), hasLength(25));
    final left = levelMap[8][10][0];
    final right = levelMap[13][10][0];
    expect(left.inLOS, isTrue);
    expect(right.known, isFalse);
    draw(11, 10, 0);
    expect(left.known, isTrue);
    expect(left.inLOS, isFalse);
    expect(right.inLOS, isTrue);
    expect(levelMap.all.where((tile) => tile.inLOS), hasLength(25));
  });

  test('repainting after a door closes hides the tile behind it', () {
    draw(12, 9, 0);
    final behindDoor = levelMap[14][9][0];
    expect(behindDoor.inLOS, isTrue);
    levelMap[13][9][0].door = true;
    draw(12, 9, 0);
    expect(behindDoor.inLOS, isFalse);
    expect(behindDoor.known, isTrue);
  });

  test('changing floors clears old visibility and clips the sight area', () {
    draw(10, 10, 0);
    draw(1, 1, MAPZ - 1);
    expect(levelMap.allOnFloor(0).any((tile) => tile.inLOS), isFalse);
    expect(levelMap[1][1][MAPZ - 1].inLOS, isTrue);
    expect(levelMap[3][3][MAPZ - 1].inLOS, isTrue);
    expect(levelMap[4][1][MAPZ - 1].inLOS, isFalse);
  });
}
