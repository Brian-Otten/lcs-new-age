import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/sitemode/advance.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

void main() {
  SiteTile encloseFire(int z) {
    final source = levelMap[8][8][z]..firePeak = true;
    for (final neighbor in source.neighbors()) {
      neighbor.metal = true;
    }
    return source;
  }

  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState()..mode = GameMode.site;
    for (final tile in levelMap.all) {
      tile.flag = 0;
      tile.special = TileSpecial.none;
    }
    // Keep the fire at its peak and trigger a spread attempt.
    var seed = 0;
    while (true) {
      final random = Random(seed);
      if (random.nextInt(10) != 0 && random.nextInt(4) == 0) break;
      seed++;
    }
    reseedRNG(seed: seed);
  });

  test('fire can spread upstairs after all four neighbors block it', () async {
    encloseFire(0);
    await creatureadvance();
    expect(levelMap[8][8][1].fireStart, isTrue);
  });

  test('a valid neighbor takes priority over spreading upstairs', () async {
    final source = encloseFire(0);
    source.left!.metal = false;
    await creatureadvance();
    expect(source.left!.fireStart, isTrue);
    expect(levelMap[8][8][1].fireStart, isFalse);
  });

  test('metal on the floor above blocks upward spread', () async {
    encloseFire(0);
    levelMap[8][8][1].metal = true;
    await creatureadvance();
    expect(levelMap[8][8][1].fireStart, isFalse);
  });

  test(
    'an enclosed fire on the highest floor stops at the map boundary',
    () async {
      for (var z = 0; z < MAPZ - 1; z++) {
        levelMap[1][1][z].special = TileSpecial.stairsUp;
      }
      encloseFire(MAPZ - 1);
      await creatureadvance();
      expect(levelMap.all.where((tile) => tile.fireStart), isEmpty);
    },
  );
}
