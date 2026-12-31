import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/changelog.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/console_widget.dart';
import 'package:lcs_new_age/engine/engine.dart' as engine;
import 'package:lcs_new_age/main.dart';

void main() {
  testWidgets('launch once when the first console frame is ready', (
    tester,
  ) async {
    final oldConsole = engine.console;
    addTearDown(() => engine.console = oldConsole);
    final console = engine.console = Console();
    final start = tester.binding.clock.now();
    var launches = 0;
    String? input;
    runGameApp(() async {
      expect(ConsoleWidget.globalKey.currentState?.mounted, isTrue);
      expect(ChangelogWidget.globalKey.currentState?.mounted, isTrue);
      launches++;
      console.addchar('A');
      input = await console.getkey();
    });

    await tester.pump(Duration.zero);
    expect(tester.binding.clock.now(), start);
    expect(launches, 1);
    expect(console.buffer[0][0].glyph, 'A');

    tester.widget<ConsoleWidget>(find.byType(ConsoleWidget)).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.keyC, character: 'c');
    await tester.pump();
    expect(input, 'c');

    await tester.pump(const Duration(seconds: 2));
    expect(launches, 1);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
}
