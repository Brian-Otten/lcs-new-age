import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/saveload/save_load.dart';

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
  setUp(() {
    final old = console;
    addTearDown(() => console = old);
  });

  test('file picker failures return to the menu after one prompt', () async {
    final input = _Input(['Enter']);
    console = input;
    final result = await importSave(
      pick: () async {
        throw PlatformException(
          code: 'unavailable',
          message: 'File chooser unavailable',
        );
      },
    );
    expect(result, isNull);
    expect(input.screens.single, contains('Error importing save'));
    expect(input.screens.single, contains('File chooser unavailable'));
    expect(input.keys, isEmpty);
  });

  test('cancelled and empty file selections return quietly', () async {
    final input = _Input([]);
    console = input;
    expect(await importSave(pick: () async => null), isNull);
    expect(
      await importSave(pick: () async => const FilePickerResult([])),
      isNull,
    );
    expect(input.screens, isEmpty);
  });

  test('failed export can be retried from the same damaged save', () async {
    final input = _Input(['e', 'Enter', 'e', 'Escape']);
    console = input;
    final save = SaveFile.fromStoredText('14', '{"partial":');
    final attempts = <SaveFile>[];
    final result = await loadGame(
      save,
      exportSave: (record) async {
        attempts.add(record);
        if (attempts.length == 1) throw Exception('No space left on disk');
      },
    );
    expect(result, isFalse);
    expect(input.screens[1], contains('Error exporting save'));
    expect(input.screens[1], contains('No space left on disk'));
    expect(input.screens[2], contains('E - Export Save File'));
    expect(attempts, [same(save), same(save)]);
    expect(save.recoveryText, '{"partial":');
    expect(input.keys, isEmpty);
  });
}
