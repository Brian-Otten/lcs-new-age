import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/saveload/save_load.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  Future<Uint8List> record(double fraction, {bool legacy = false}) async {
    final raw =
        jsonDecode(await File('test/saves/moe_1_5.json').readAsString())
            as Map<String, dynamic>;
    final data = raw['saveData'] as Map<String, dynamic>;
    data['uniqueGameId'] = int.parse(raw['gameId'] as String) + fraction;
    if (legacy) raw['saveData'] = jsonEncode(data);
    return utf8.encode(jsonEncode(raw));
  }

  test('a fractional ID cannot be rounded into an existing slot', () async {
    for (final legacy in [false, true]) {
      final bytes = await record(0.5, legacy: legacy);
      expect(() => decodeSaveForImport(bytes), throwsFormatException);
    }
  });

  test('an exact whole-number ID remains safe to import', () async {
    final save = decodeSaveForImport(await record(0.0));
    expect(save.saveData['uniqueGameId'], int.parse(save.gameId));
  });
}
