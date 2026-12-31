import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/saveload/save_load.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final original = gameState;
    addTearDown(() {
      gameState = original;
      reseedRNG();
    });
    gameState = GameState()
      ..nextCreatureId = 712
      ..nextCityId = 673
      ..nextSquadId = 532
      ..nextVehicleId = 612;
  });

  test(
    'a rejected import cannot spend a turn of the running random stream',
    () async {
      final live = gameState;
      final before = jsonEncode(live);
      final raw = await File('test/saves/moe_1_5.json').readAsString();
      final data = jsonDecode(raw) as Map<String, dynamic>;
      data['gameId'] = 'mismatched';
      final encoded = Uint8List.fromList(utf8.encode(jsonEncode(data)));
      reseedRNG(seed: 514);
      final expected = nextRngSeed;
      reseedRNG(seed: 514);
      expect(() => decodeSaveForImport(encoded), throwsFormatException);
      expect(gameState, same(live));
      expect(jsonEncode(live), before);
      expect(nextRngSeed, expected);
    },
  );

  test(
    'a rejected direct load preserves the active world and the next roll',
    () async {
      final live = gameState;
      final before = jsonEncode(live);
      final raw = await File('test/saves/moe_1_5.json').readAsString();
      final save = SaveFile.fromJson(jsonDecode(raw));
      save.saveData.remove('ledger');
      reseedRNG(seed: 514);
      final expected = nextRngSeed;
      reseedRNG(seed: 514);
      expect(await loadGameFromSave(save), isFalse);
      expect(gameState, same(live));
      expect(jsonEncode(live), before);
      expect(nextRngSeed, expected);
    },
  );

  test(
    'each bundled game decodes without borrowing live IDs or random rolls',
    () async {
      final live = gameState;
      final before = jsonEncode(live);
      for (final name in [
        'felix_1_0',
        'EQ_1_1',
        'ebony_1_2_9',
        'eevee_1_4_5',
        'moe_1_5',
      ]) {
        final raw = await File('test/saves/$name.json').readAsString();
        final data = SaveFile.fromJson(jsonDecode(raw)).saveData;
        reseedRNG(seed: 514);
        final expected = nextRngSeed;
        reseedRNG(seed: 514);
        final preview = GameState.fromJson(data);
        expect(preview.uniqueGameId, data['uniqueGameId']);
        expect(gameState, same(live));
        expect(jsonEncode(live), before, reason: name);
        expect(nextRngSeed, expected, reason: name);
      }
    },
  );
}
