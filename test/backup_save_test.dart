import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/saveload/save_load.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  final now = DateTime.utc(2025, 3, 5, 7, 9, 2);

  SaveFile named(String name) {
    final old = gameState;
    addTearDown(() => gameState = old);
    gameState = GameState();
    pool.add(
      Creature()
        ..align = Alignment.liberal
        ..name = name,
    );
    return SaveFile(
      gameId: gameState.uniqueGameId.toString(),
      version: '1.5.6',
      lastPlayed: null,
      saveData: gameState.toJson(),
      gameState: gameState,
    );
  }

  test('portable filenames leave the founder name in the export alone', () {
    final save = named('Jo:Anne?/Lee Smith');
    final bytes = saveExportBytes(save);
    expect(
      backupFileName(save, now),
      'lcsna_jo_anne_lee_2025_03_05-07_09_02-000.json',
    );
    expect(save.gameState!.lcs.pool.single.name, 'Jo:Anne?/Lee Smith');
    expect(saveExportBytes(save), bytes);
  });

  test('an empty first name falls back to the recovery label', () {
    expect(
      backupFileName(named('   '), now),
      'lcsna_unknown_2025_03_05-07_09_02-000.json',
    );
  });

  test(
    'long international names fit a file component without splitting a character',
    () {
      final save = named('  Éloïse-${'🌳' * 100} Example');
      final filename = backupFileName(save, now);
      expect(filename, startsWith('lcsna_éloïse-🌳'));
      expect(filename, endsWith('_2025_03_05-07_09_02-000.json'));
      expect(utf8.encode(filename).length, lessThanOrEqualTo(255));
      expect(utf8.decode(utf8.encode(filename)), filename);
    },
  );

  test('a broken world can still be named for export', () {
    final save = SaveFile(
      gameId: '37',
      version: '1.5.0',
      lastPlayed: null,
      saveData: {'damaged': true},
    );
    expect(
      backupFileName(save, now),
      'lcsna_unknown_2025_03_05-07_09_02-000.json',
    );
  });

  test('a loaded game keeps the original founder-based filename', () async {
    final file = File('test/saves/moe_1_5.json');
    final raw = SaveFile.fromJson(jsonDecode(await file.readAsString()));
    final loaded = SaveFile(
      gameId: raw.gameId,
      version: raw.version,
      lastPlayed: raw.lastPlayed,
      saveData: raw.saveData,
      gameState: GameState.fromJson(raw.saveData),
    );
    expect(
      backupFileName(loaded, now),
      'lcsna_moe_2025_03_05-07_09_02-000.json',
    );
  });
}
