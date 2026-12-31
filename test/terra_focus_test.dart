import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/terra/console_view.dart';
import 'package:lcs_new_age/terra/terminal.dart';

void main() {
  testWidgets('hardware keys handled by the desktop console arrive only once', (
    tester,
  ) async {
    final events = <int>[];
    final view = TerraConsoleView(TerraConsole((key, _) => events.add(key)));
    await tester.pumpWidget(MaterialApp(home: view));
    view.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA, character: 'a');
    expect(events, [-61, 261, 9, 97]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets(
    'navigation keys reach the game while the mobile editor has focus',
    (tester) async {
      final events = <(int, bool)>[];
      final terminal = TerraConsole(
        (value, repeat) => events.add((value, repeat)),
      );
      final view = TerraConsoleView(terminal);
      await tester.pumpWidget(MaterialApp(home: view));
      view.requestFocus();
      await tester.pump();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.focusNode!.hasFocus, isTrue);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(field.focusNode!.hasFocus, isTrue);
      expect(events, [
        (261, false),
        (261, true),
        (-55, false),
        (-61, false),
        (27, false),
        (9, false),
      ]);
      events.clear();
      tester.testTextInput.enterText(' a');
      await tester.pump();
      expect(events, [(97, false)]);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );
}
