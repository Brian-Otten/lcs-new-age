import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/title_screen/title_screen.dart';
import 'package:lcs_new_age/utils/colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    final old = console;
    addTearDown(() => console = old);
    console = Console();
  });

  test(
    'the Continue label prints founder text literally and stays in its column',
    () {
      final row = console.buffer[12];
      mvaddstr(12, 48, 'Load');
      drawContinueOption('A&B^G very long campaign leader name');
      final text = row.map((cell) => cell.glyph).join();
      expect(text, contains('C - Continue as A&B^G'));
      expect(text.substring(48, 52), 'Load');
      expect(row[26].foreground, lightGreen);
      expect(row[26].mouseClickKey, 'C');
      expect(row[47].mouseClickKey, isNull);
    },
  );

  test('a missing campaign leaves Continue disabled', () {
    drawContinueOption(null);
    expect(console.buffer[12][10].mouseClickKey, isNull);
    expect(console.buffer[12][20].mouseClickKey, isNull);
  });

  test(
    'an incompatible last campaign setting leaves the title available',
    () async {
      for (final (value, expected) in <(Object, int?)>[
        (23, 23),
        ('37', 37),
        (true, null),
        ('none', null),
      ]) {
        SharedPreferences.setMockInitialValues({'lastGameId': value});
        final prefs = await SharedPreferences.getInstance();
        expect(readLastGameId(prefs), expected);
        expect(prefs.get('lastGameId'), value);
      }
    },
  );
}
