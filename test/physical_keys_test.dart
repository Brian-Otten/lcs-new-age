import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/utils/interface_options.dart';

void main() {
  String key(LogicalKeyboardKey logical, PhysicalKeyboardKey physical) =>
      keyEventToString(
        KeyDownEvent(
          logicalKey: logical,
          physicalKey: physical,
          timeStamp: Duration.zero,
        ),
      );

  test('numpad Enter confirms even when the OS supplies no character', () {
    final pad = key(
      LogicalKeyboardKey.numpadEnter,
      PhysicalKeyboardKey.numpadEnter,
    );
    expect(pad, key(LogicalKeyboardKey.enter, PhysicalKeyboardKey.enter));
    expect(pad.codePoint, Key.enter);
  });

  test('physical page keys navigate without typing into name fields', () {
    final up = key(LogicalKeyboardKey.pageUp, PhysicalKeyboardKey.pageUp);
    final down = key(LogicalKeyboardKey.pageDown, PhysicalKeyboardKey.pageDown);
    expect(isPageUp(up.codePoint), isTrue);
    expect(isPageDown(down.codePoint), isTrue);
    expect(isPageDown(up.codePoint), isFalse);
    expect(isPageUp(down.codePoint), isFalse);
    expect(up.length, greaterThan(1));
    expect(down.length, greaterThan(1));
  });

  test('long paging labels carry the same actions as the keyboard', () {
    expect(isPageUp('PGUP'.codePoint), isTrue);
    expect(isPageDown('PGDN'.codePoint), isTrue);
    expect('p'.codePoint, Key.p);
  });
}
