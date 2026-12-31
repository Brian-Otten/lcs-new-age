import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/saveload/save_load.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;
  final screens = <String>[];

  @override
  Future<String> getkey() async {
    screens.add(buffer.map((row) => row.map((c) => c.glyph).join()).join('\n'));
    return keys.removeAt(0);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState();
  });

  test(
    'a valid world in the wrong slot cannot redirect the next autosave',
    () async {
      final record =
          jsonDecode(await File('test/saves/moe_1_5.json').readAsString())
              as Map<String, dynamic>;
      final original = gameState;
      final mismatched = SaveFile.fromStorage('12', {
        ...record,
        'gameId': '12',
      });
      expect(mismatched.saveData['uniqueGameId'], isNot(12));
      expect(await loadGameFromSave(mismatched), isFalse);
      expect(gameState, same(original));
      final matching = SaveFile.fromStorage(record['gameId'] as String, record);
      expect(await loadGameFromSave(matching), isTrue);
      expect(gameState.uniqueGameId.toString(), matching.gameId);
    },
  );

  test('the menu allows recovery without loading the other campaign', () async {
    final input = _Input(['l', 'Escape']);
    console = input;
    final save = SaveFile.fromStorage('12', {
      'gameId': '12',
      'version': '1.5.0',
      'saveData': '{"uniqueGameId":23}',
    });
    expect(await loadGame(save), isFalse);
    final screen = input.screens.first;
    expect(screen, contains('Export Save File'));
    expect(screen, contains('Delete Save'));
    expect(screen, isNot(contains('L - Load Game')));
    expect(save.saveData['uniqueGameId'], 23);
    expect(save.version, '1.5.0');
  });
}
