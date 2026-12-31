import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/saveload/save_load.dart';

void main() {
  test('an unreadable record is exportable exactly as stored', () {
    for (final raw in [
      '  {"saveData":"Río ☀", "gameId":"203"\n',
      '{"saveData":"{not JSON", "gameId":"203", "version":"1.0"}',
      '{"saveData":[], "gameId":"203", "version":"1.0"}',
      'null',
      '',
    ]) {
      final damaged = SaveFile.fromStoredText('101', raw);
      expect(damaged.gameId, '101');
      expect(damaged.canLoad, isFalse);
      expect(damaged.gameState, isNull);
      expect(utf8.decode(saveExportBytes(damaged)), raw);
      expect(
        () => decodeSaveForImport(saveExportBytes(damaged)),
        throwsA(anyOf(isA<TypeError>(), isA<FormatException>())),
      );
    }
  });

  test('valid and legacy data keep their usual export format', () {
    for (final payload in [
      {'uniqueGameId': 12},
      '{"uniqueGameId":12}',
    ]) {
      final raw = jsonEncode({
        'gameId': '12',
        'version': '1.0.2',
        'lastPlayed': null,
        'saveData': payload,
      });
      final save = SaveFile.fromStoredText('12', raw);
      expect(save.gameId, '12');
      expect(save.canLoad, isTrue);
      expect(save.recoveryText, isNull);
      expect(save.saveData['uniqueGameId'], 12);
      expect(jsonDecode(utf8.decode(saveExportBytes(save))), save.toJson());
    }
  });

  test('a valid body with a damaged header keeps existing slot protection', () {
    final save = SaveFile.fromStoredText(
      '101',
      '{"gameId":"203","version":"1.5.0","saveData":{"uniqueGameId":203}}',
    );
    expect(save.gameId, '101');
    expect(save.canLoad, isFalse);
    expect(save.saveData['uniqueGameId'], 203);
    expect(save.recoveryText, isNull);
  });
}
