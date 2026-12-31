import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/saveload/save_load.dart';
import 'package:lcs_new_age/utils/colors.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    final old = console;
    final previous = gameState;
    addTearDown(() {
      console = old;
      gameState = previous;
    });
    console = Console();
    gameState = GameState();
  });

  test('every visible save field selects the displayed campaign', () {
    pool.add(
      Creature()
        ..name = 'A&R B'
        ..align = Alignment.liberal,
    );
    drawSaveRow(
      3,
      'B',
      SaveFile(
        gameId: '42',
        version: '1.0',
        saveData: {},
        gameState: gameState,
        lastPlayed: DateTime(2026, 1, 1),
      ),
    );
    for (final x in [0, 4, 20, 22, 50, 70]) {
      expect(console.buffer[3][x].mouseClickKey, 'B');
    }
    expect(console.buffer[3][21].glyph, '&');
    expect(console.buffer[3][70].foreground, orange);
    expect(console.buffer[3][42].mouseClickKey, isNull);
    expect(console.buffer[4][20].mouseClickKey, isNull);
  });

  test('a long founder name stays inside its own clickable column', () {
    pool.add(
      Creature()
        ..name = 'A' * 70
        ..align = Alignment.liberal,
    );
    drawSaveRow(
      3,
      'B',
      SaveFile(
        gameId: '42',
        version: '1.5.0',
        saveData: {},
        gameState: gameState,
        lastPlayed: null,
      ),
    );
    final row = console.buffer[3];
    expect(row[48].mouseClickKey, 'B');
    expect(row[49].mouseClickKey, isNull);
    expect(row[50].glyph, 'U');
    expect(row[57].mouseClickKey, isNull);
    expect(row[69].mouseClickKey, isNull);
    expect(row[70].glyph, '1');
    expect(row[75].mouseClickKey, isNull);
  });

  test('a broken record can still be selected for recovery', () {
    drawSaveRow(
      2,
      'A',
      SaveFile(gameId: '0', version: 'ERROR', saveData: {}, lastPlayed: null),
    );
    expect(console.buffer[2][20].mouseClickKey, 'A');
    expect(console.buffer[2][50].mouseClickKey, 'A');
    expect(console.buffer[2][70].mouseClickKey, 'A');
    expect(console.buffer[2][70].foreground, red);
  });
}
