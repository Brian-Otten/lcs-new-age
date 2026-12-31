import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/saveload/save_load.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;

  @override
  Future<String> getkey() async => keys.removeAt(0);

  String get screen =>
      buffer.map((row) => row.map((cell) => cell.glyph).join()).join('\n');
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

  SaveFile fixture() => SaveFile.fromJson(
    jsonDecode(File('test/saves/moe_1_5.json').readAsStringSync()),
  );

  for (final field in ['date', 'cities']) {
    test(
      'invalid $field keeps recovery actions without retrying Load',
      () async {
        final current = gameState;
        final save = fixture();
        save.saveData[field] = 'unreadable';
        expect(
          () => GameState.fromJson(save.saveData),
          field == 'date' ? throwsFormatException : throwsA(isA<TypeError>()),
        );
        final input = _Input(['l', 'Escape']);
        console = input;
        expect(await loadGame(save), isFalse);
        expect(gameState, same(current));
        expect(input.screen, isNot(contains('L - Load Game')));
        expect(input.screen, contains('E - Export Save File'));
        expect(input.screen, contains('D - Delete Save'));
        expect(input.keys, isEmpty);
      },
    );
  }

  test('the manage screen has a clickable route back to the list', () async {
    final input = _Input(['Escape']);
    console = input;
    expect(await loadGame(fixture()), isFalse);
    final row = input.buffer.singleWhere(
      (cells) =>
          cells.map((cell) => cell.glyph).join().contains('Enter - Back'),
    );
    expect(row[1].mouseClickKey?.codePoint, Key.enter);
    expect(row[10].mouseClickKey?.codePoint, Key.enter);
  });

  test(
    'Escape leaves the delete confirmation without touching storage',
    () async {
      final input = _Input(['Escape', 'n']);
      console = input;
      await deleteSave(fixture());
      expect(input.keys, ['n']);
    },
  );

  test(
    'the import footer and the back button have separate hit targets',
    () async {
      console = _Input(['Enter']);
      await pagedInterface(
        count: 1,
        footerPrompt: '&B+&w - Import a save',
        footerKey: '+',
        lineBuilder: (y, key, index) {},
        onChoice: (index) async => true,
      );
      expect(console.buffer[22][0].mouseClickKey, '+');
      expect(console.buffer[22][16].mouseClickKey, '+');
      expect(console.buffer[22][17].mouseClickKey, isNull);
      expect(console.buffer[23][2].mouseClickKey?.codePoint, Key.enter);
    },
  );

  test('a readable preview still opens the selected campaign', () async {
    final raw = fixture();
    final selected = SaveFile(
      gameId: raw.gameId,
      version: raw.version,
      lastPlayed: raw.lastPlayed,
      saveData: raw.saveData,
      gameState: GameState.fromJson(raw.saveData),
    );
    console = _Input(['l']);
    expect(await loadGame(selected), isTrue);
    expect(gameState, same(selected.gameState));
  });
}
