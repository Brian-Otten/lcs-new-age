import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/saveload/save_load.dart';
import 'package:lcs_new_age/saveload/storage/game_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Storage extends Fake implements GameStorage {
  final ids = <String>[];
  @override
  Future<bool> saveGameIfAbsent(SaveFile saveFile) async {
    ids.add(saveFile.gameId);
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const flag = 'has_migrated_to_indexeddb';

  test(
    'a malformed index does not prevent startup or retire any records',
    () async {
      SharedPreferences.setMockInitialValues({
        'savedGameIds': '1',
        'gameVersion1': '1.4.0',
        'savedGame1': '{"turn":1}',
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = _Storage();
      await migrateLegacySaves(prefs, storage);
      expect(storage.ids, isEmpty);
      expect(prefs.get('savedGameIds'), '1');
      expect(prefs.get('savedGame1'), '{"turn":1}');
      expect(prefs.get(flag), isNull);

      await prefs.setStringList('savedGameIds', ['1']);
      await migrateLegacySaves(prefs, storage);
      expect(storage.ids, ['1']);
      expect(prefs.get(flag), isTrue);
    },
  );

  test('an unreadable migration flag cannot replay a retired save', () async {
    SharedPreferences.setMockInitialValues({
      flag: 'invalid',
      'savedGameIds': ['4'],
      'gameVersion4': '1.4.0',
      'savedGame4': '{"turn":4}',
    });
    final prefs = await SharedPreferences.getInstance();
    final storage = _Storage();
    await migrateLegacySaves(prefs, storage);
    expect(storage.ids, isEmpty);
    expect(prefs.get('savedGameIds'), ['4']);
    expect(prefs.get('savedGame4'), '{"turn":4}');
    expect(prefs.get(flag), 'invalid');
  });
}
