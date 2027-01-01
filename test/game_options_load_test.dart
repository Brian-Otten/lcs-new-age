import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/utils/game_options.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'panel size preserves old preferences and cycles independently',
    () async {
      for (final old in [null, false, true]) {
        SharedPreferences.setMockInitialValues({
          if (old != null) 'fitWindow': old,
          'fontSize': 19.0,
        });
        final options = GameOptions();
        await options.load();
        expect(
          options.panelSize,
          old == true ? PanelSize.fit : PanelSize.normal,
        );
        for (final size in PanelSize.values) {
          options.panelSize = size;
          await options.save();
          final restored = GameOptions();
          await restored.load();
          expect(restored.panelSize, size);
          expect(restored.fontSize, 19);
        }
      }
      expect(PanelSize.values.map((s) => s.next.percent), [
        150,
        200,
        250,
        null,
        100,
      ]);
    },
  );

  test('a wrong preference type does not block the rest of startup', () async {
    SharedPreferences.setMockInitialValues({
      'encounterWarnings': 'false',
      'mouseInput': false,
      'interfacePgUp': 10,
      'fontSize': 18,
      'lighterTone': true,
    });
    final options = GameOptions();
    await options.load();
    expect(options.encounterWarnings, isFalse);
    expect(options.mouseInput, isFalse);
    expect(options.interfacePgUp, '[');
    expect(options.fontSize, 18);
    expect(options.lighterTone, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.get('encounterWarnings'), 'false');
  });

  test('invalid prompt keys and sizes fall back to usable defaults', () async {
    for (final size in [-1.0, 0.0, 33.0, double.nan, 'large']) {
      SharedPreferences.setMockInitialValues({
        'fontSize': size,
        'interfacePgUp': 'invalid',
        'mouseInput': 1,
      });
      final options = GameOptions();
      await options.load();
      expect(options.fontSize, 16);
      expect(options.interfacePgUp, '[');
      expect(options.mouseInput, isTrue);
    }
  });

  test('all three paging options and valid font limits round trip', () async {
    SharedPreferences.setMockInitialValues({});
    for (final (key, size) in [('[', 14.0), (';', 32.0), (',', 19.0)]) {
      final original = GameOptions()
        ..encounterWarnings = true
        ..mouseInput = false
        ..lighterTone = true
        ..interfacePgUp = key
        ..fontSize = size;
      await original.save();
      final restored = GameOptions();
      await restored.load();
      expect(restored.encounterWarnings, isTrue);
      expect(restored.mouseInput, isFalse);
      expect(restored.lighterTone, isTrue);
      expect(restored.interfacePgUp, key);
      expect(restored.fontSize, size);
    }
  });
}
