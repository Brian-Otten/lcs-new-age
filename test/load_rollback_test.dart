import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/saveload/save_load.dart';

import 'test_support.dart';

class _Input extends Console {
  final keys = ['l', 'Enter'];
  @override
  Future<String> getkey() async => keys.removeAt(0);
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late SaveFile save;
  late GameState current;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = current = GameState();
    save = SaveFile.fromJson(
      jsonDecode(File('test/saves/moe_1_5.json').readAsStringSync()),
    );
  });

  test(
    'failed repairs after a successful preview restore the current campaign',
    () async {
      save.saveData['cities'] = [];
      final preview = GameState.fromJson(save.saveData);
      final selected = SaveFile(
        gameId: save.gameId,
        version: save.version,
        lastPlayed: save.lastPlayed,
        saveData: save.saveData,
        gameState: preview,
      );
      final raw = jsonEncode(selected);
      final input = _Input();
      console = input;
      expect(await loadGame(selected), isFalse);
      expect(gameState, same(current));
      expect(jsonEncode(selected), raw);
      expect(input.keys, isEmpty);
      final screen = input.buffer
          .map((line) => line.map((c) => c.glyph).join())
          .join('\n');
      expect(screen, contains('export'));
    },
  );

  test(
    'a direct failed read leaves the current world and counters untouched',
    () async {
      save.saveData['date'] = 'unreadable';
      final before = (current.nextCreatureId, current.nextSiteId);
      expect(await loadGameFromSave(save), isFalse);
      expect(gameState, same(current));
      expect((current.nextCreatureId, current.nextSiteId), before);
    },
  );
}
