import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/saveload/save_load.dart';
import 'package:lcs_new_age/saveload/storage/game_storage.dart';

import 'test_support.dart';

class _Storage extends Fake implements GameStorage {
  _Storage(this.saves);
  List<SaveFile> saves;
  int snapshots = 0;

  @override
  Future<List<SaveFile>> loadGames() async {
    snapshots++;
    return List.of(saves);
  }

  @override
  Future<SaveFile?> loadGame(String gameId) {
    fail('The list must not reopen individual records');
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  test(
    'one snapshot keeps corrupt saves in order beside healthy previews',
    () async {
      final current = gameState;
      final good = SaveFile.fromJson(
        jsonDecode(File('test/saves/moe_1_5.json').readAsStringSync()),
      );
      final truncated = SaveFile.fromStoredText('001', '{"saveData":');
      final bad = SaveFile.fromStoredText(
        '002',
        '{"gameId":"002","version":"1.0.0","saveData":{}}',
      );
      final storage = _Storage([truncated, bad, good]);
      final list = await loadGameList(storage: storage);
      expect(list.map((save) => save.gameId), ['001', '002', good.gameId]);
      expect(list.first.recoveryText, truncated.recoveryText);
      expect(list[1].gameState, isNull);
      expect(list.last.gameState!.uniqueGameId.toString(), good.gameId);
      expect(list.last.saveData, good.saveData);
      expect(good.gameState, isNull);
      expect(storage.snapshots, 1);
      expect(gameState, same(current));
    },
  );

  test(
    'reopening the menu sees deletions without reusing the last list',
    () async {
      final storage = _Storage([SaveFile.fromStoredText('a', '')]);
      final first = await loadGameList(storage: storage);
      storage.saves.clear();
      expect(await loadGameList(storage: storage), isEmpty);
      expect(first.single.gameId, 'a');
      expect(storage.snapshots, 2);
    },
  );
}
