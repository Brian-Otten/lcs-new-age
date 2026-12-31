import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/saveload/save_load.dart';

void main() {
  test('an absent version leaves the stored payload available for export', () {
    const record = {
      'gameId': '41',
      'saveData': {'world': 'legacy'},
    };
    final saved = SaveFile.fromStorage('41', record);
    expect(saved.hasValidVersion, isFalse);
    expect(saved.gameId, '41');
    expect(saved.saveData, record['saveData']);
    expect(record.containsKey('version'), isFalse);
    expect(() => SaveFile.fromJson(record), throwsA(isA<TypeError>()));
  });

  test('a mismatched header cannot select a different slot for deletion', () {
    for (final id in [null, '73']) {
      final saved = SaveFile.fromStorage('41', {
        'gameId': id,
        'version': '1.5.0',
        'saveData': {'uniqueGameId': 73},
      });
      expect(saved.gameId, '41');
      expect(saved.hasValidVersion, isFalse);
      expect(saved.saveData['uniqueGameId'], 73);
    }
  });

  test('an invalid timestamp is optional only for an existing record', () {
    const data = {
      'gameId': '41',
      'version': '1.0',
      'lastPlayed': 'invalid',
      'saveData': '{"world":1}',
    };
    final save = SaveFile.fromStorage('41', data);
    expect(save.version, '1.0');
    expect(save.lastPlayed, isNull);
    expect(save.saveData, {'world': 1});
    expect(() => SaveFile.fromJson(data), throwsFormatException);
    expect(data['saveData'], isA<String>());
  });

  test('valid headers preserve dates and work with immutable old records', () {
    const data = {
      'gameId': '41',
      'version': '1.0',
      'lastPlayed': '2020-06-02T03:04:05.000Z',
      'saveData': '{"world":1}',
    };
    final save = SaveFile.fromStorage('41', data);
    expect(save.toJson(), SaveFile.fromJson(data).toJson());
    expect(save.lastPlayed, DateTime.utc(2020, 6, 2, 3, 4, 5));
    expect(data['saveData'], isA<String>());
  });
}
