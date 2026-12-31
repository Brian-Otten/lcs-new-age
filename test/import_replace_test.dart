import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/saveload/save_load.dart';
import 'package:lcs_new_age/saveload/storage/game_storage.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;

  @override
  Future<String> getkey() async => keys.removeAt(0);
}

class _Storage extends Fake implements GameStorage {
  final records = <String, SaveFile>{};
  int replacements = 0;

  @override
  Future<bool> saveGameIfAbsent(SaveFile saveFile) async {
    if (records.containsKey(saveFile.gameId)) return false;
    records[saveFile.gameId] = saveFile;
    return true;
  }

  @override
  Future<void> saveGame(SaveFile saveFile) async {
    replacements++;
    records[saveFile.gameId] = saveFile;
  }
}

void main() {
  SaveFile campaign(int day) => SaveFile(
    gameId: '23',
    version: '1.5.0',
    lastPlayed: DateTime(2024, 1, day),
    saveData: {'uniqueGameId': 23, 'day': day},
  );

  late _Storage storage;
  setUp(() {
    final old = console;
    addTearDown(() => console = old);
    storage = _Storage();
    console = _Input([]);
  });

  test('an empty slot takes a valid import without a prompt', () async {
    final incoming = campaign(1);
    expect(await storeImportedSave(incoming, storage), isTrue);
    expect(storage.records['23'], same(incoming));
    expect(storage.replacements, 0);
  });

  test('declining or leaving keeps the entire existing campaign', () async {
    final current = campaign(20);
    storage.records['23'] = current;
    for (final key in ['n', 'Escape', 'Enter']) {
      console = _Input([key]);
      expect(await storeImportedSave(campaign(1), storage), isFalse);
      expect(storage.records['23'], same(current));
      expect(storage.replacements, 0);
    }
    expect(console.buffer[6][5].mouseClickKey?.toLowerCase(), 'y');
    expect(console.buffer[7][5].mouseClickKey?.toLowerCase(), 'n');
  });

  test('only an explicit yes replaces the matching slot', () async {
    final other = SaveFile.fromStoredText('88', 'broken');
    storage.records['88'] = other;
    storage.records['23'] = campaign(20);
    final incoming = campaign(1);
    console = _Input(['b', 'y']);
    expect(await storeImportedSave(incoming, storage), isTrue);
    expect(storage.records['23'], same(incoming));
    expect(storage.records['88'], same(other));
    expect(storage.replacements, 1);
  });

  test('a broken existing record is also protected', () async {
    final broken = SaveFile.fromStoredText('23', '{"gameId":"23"');
    storage.records['23'] = broken;
    console = _Input(['n']);
    expect(await storeImportedSave(campaign(1), storage), isFalse);
    expect(storage.records['23'], same(broken));
    expect(storage.replacements, 0);
  });
}
