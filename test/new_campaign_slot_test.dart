import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/saveload/save_load.dart';
import 'package:lcs_new_age/saveload/storage/game_storage.dart';

import 'test_support.dart';

class _Store extends Fake implements GameStorage {
  final entries = <String, String>{};
  String? lastGame;
  int inserts = 0;
  bool failInsert = false;

  @override
  Future<bool> saveGameIfAbsent(SaveFile saveFile) async {
    inserts++;
    if (failInsert) throw StateError('Storage unavailable');
    if (entries.containsKey(saveFile.gameId)) return false;
    await saveGame(saveFile);
    return true;
  }

  @override
  Future<void> saveGame(SaveFile saveFile) async {
    entries[saveFile.gameId] = jsonEncode(saveFile);
  }

  @override
  Future<void> updateLastGameId(String gameId) async {
    lastGame = gameId;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late _Store storage;
  setUp(() {
    final old = gameState;
    addTearDown(() => gameState = old);
    gameState = GameState()..uniqueGameId = 12;
    storage = _Store();
  });

  test(
    'a new game cannot overwrite existing slots, even unreadable ones',
    () async {
      storage.entries.addAll({'12': 'older campaign', '13': '{'});
      await saveCampaign(gameState, storage);
      expect(storage.entries['12'], 'older campaign');
      expect(storage.entries['13'], '{');
      expect(storage.entries.length, 3);
      final id = gameState.uniqueGameId.toString();
      expect(storage.lastGame, id);
      final inserted = SaveFile.fromJson(jsonDecode(storage.entries[id]!));
      expect(inserted.gameId, id);
      expect(inserted.hasMatchingId, isTrue);
      final attempts = storage.inserts;

      gameState.date = DateTime(2026, 12, 31);
      await saveCampaign(gameState, storage);
      expect(storage.inserts, attempts);
      expect(storage.entries.length, 3);
      final updated = SaveFile.fromJson(jsonDecode(storage.entries[id]!));
      expect(updated.saveData['date'], gameState.date.toIso8601String());
    },
  );

  test(
    'a free slot keeps the original ID, even after a failed first write',
    () async {
      storage.failInsert = true;
      await expectLater(saveCampaign(gameState, storage), throwsStateError);
      expect(storage.lastGame, isNull);
      storage.failInsert = false;
      await saveCampaign(gameState, storage);
      expect(storage.inserts, 2);
      expect(storage.lastGame, '12');
      expect(storage.entries.keys, ['12']);
    },
  );

  test('a loaded campaign continues to update the same slot', () async {
    final data = File('test/saves/moe_1_5.json').readAsStringSync();
    final saved = SaveFile.fromJson(jsonDecode(data));
    storage.entries[saved.gameId] = data;
    gameState = GameState.fromJson(saved.saveData);
    await saveCampaign(gameState, storage);
    expect(storage.inserts, 0);
    expect(storage.entries.keys, [saved.gameId]);
    expect(storage.lastGame, saved.gameId);
    expect(storage.entries[saved.gameId], isNot(data));
  });

  test('a new game with no successful save has no slot to delete', () async {
    // No storage has been initialized. Ending here must not touch the database.
    await deleteSaveGame();
  });
}
