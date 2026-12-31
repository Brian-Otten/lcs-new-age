import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/saveload/save_load.dart';
import 'package:lcs_new_age/saveload/save_recovery.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;
  final screens = <String>[];
  @override
  Future<String> getkey() async {
    screens.add(
      buffer.map((row) => row.map((cell) => cell.glyph).join()).join('\n'),
    );
    return keys.removeAt(0);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    final old = console;
    final original = gameState;
    addTearDown(() {
      console = old;
      gameState = original;
    });
    gameState = GameState()..uniqueGameId = 217;
    pool.add(
      Creature()
        ..name = 'Test Leader'
        ..align = Alignment.liberal,
    );
  });

  test('a normal exit saves once without a recovery prompt', () async {
    int writes = 0;
    final input = _Input([]);
    console = input;
    final autosave = CampaignAutosave(
      save: () async {
        writes++;
      },
    );
    expect(await autosave.before(SaveAction.exit), isTrue);
    expect(writes, 1);
    expect(input.screens, isEmpty);
  });

  test('a failed exit cannot discard unsaved progress', () async {
    final input = _Input(['w', 'Escape']);
    console = input;
    final before = jsonEncode(gameState);
    final autosave = CampaignAutosave(
      save: () async => throw StateError('Storage is full'),
    );
    expect(await autosave.before(SaveAction.exit), isFalse);
    expect(input.screens, hasLength(2));
    expect(input.screens.first, contains('Storage is full'));
    expect(input.screens.first, isNot(contains('W - ')));
    expect(jsonEncode(gameState), before);
  });

  test(
    'a failed write can be exported and retried without owning a slot',
    () async {
      final input = _Input(['e', 'e', 'r']);
      console = input;
      int writes = 0;
      int exports = 0;
      late SaveFile backup;
      final autosave = CampaignAutosave(
        save: () async {
          if (++writes == 1) throw Exception('Storage is full');
        },
        exportSave: (save) async {
          if (++exports == 1) throw Exception('Backup failed');
          backup = save;
        },
      );
      final before = jsonEncode(gameState);
      expect(await autosave.before(SaveAction.exit), isTrue);
      expect(writes, 2);
      expect(exports, 2);
      expect(input.screens[1], contains('Backup failed'));
      expect(input.screens[2], isNot(contains('Backup failed')));
      expect(backupFileName(backup, DateTime(2026)), startsWith('lcsna_test_'));
      final saved = SaveFile.fromJson(
        jsonDecode(utf8.decode(saveExportBytes(backup))),
      );
      expect(saved.saveData, jsonDecode(before));
      expect(saved.gameId, '217');
      expect(saved.canLoad, isTrue);
      expect(gameState.hasSaveSlot, isFalse);
    },
  );

  test(
    'cancel leaves the day alone and explicit skip applies only once',
    () async {
      console = _Input(['Escape', 'w', 'Enter']);
      int writes = 0;
      final autosave = CampaignAutosave(
        save: () async {
          writes++;
          throw Exception('Disk is full');
        },
      );
      expect(await autosave.before(SaveAction.wait), isFalse);
      expect(await autosave.before(SaveAction.wait), isTrue);
      expect(await autosave.before(SaveAction.wait), isFalse);
      expect(writes, 3);
      expect(date, gameStartDate);
    },
  );

  test(
    'one explicit choice covers a forced wait until control returns',
    () async {
      final input = _Input(['Escape', 'w', 'r']);
      console = input;
      int writes = 0;
      final autosave = CampaignAutosave(
        save: () async {
          if (++writes < 3) throw Exception('Disk is full');
        },
      );
      for (int i = 0; i < 45; i++) {
        expect(await autosave.before(SaveAction.forcedWait), isTrue);
      }
      expect(writes, 1);
      expect(input.screens.first, contains('until you return to base'));
      expect(input.screens.first, isNot(contains('Enter - Return')));
      autosave.resume();
      expect(await autosave.before(SaveAction.forcedWait), isTrue);
      expect(writes, 3);
      expect(input.keys, isEmpty);
    },
  );
}
