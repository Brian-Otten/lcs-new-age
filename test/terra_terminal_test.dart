import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/terra/terminal.dart';

KeyDownEvent key(LogicalKeyboardKey code, [String? text]) => KeyDownEvent(
  physicalKey: PhysicalKeyboardKey.keyA,
  logicalKey: code,
  timeStamp: Duration.zero,
  character: text,
);

void main() {
  test('hardware keys stay in the Terra Vitae integer protocol', () {
    final values = <LogicalKeyboardKey, int>{
      LogicalKeyboardKey.arrowDown: 258,
      LogicalKeyboardKey.arrowUp: 259,
      LogicalKeyboardKey.arrowLeft: 260,
      LogicalKeyboardKey.arrowRight: 261,
      LogicalKeyboardKey.backspace: 8,
      LogicalKeyboardKey.escape: 27,
      LogicalKeyboardKey.enter: 10,
      LogicalKeyboardKey.numpadEnter: 10,
      LogicalKeyboardKey.tab: 9,
      LogicalKeyboardKey.pageUp: -61,
      LogicalKeyboardKey.pageDown: -55,
      LogicalKeyboardKey.space: 32,
    };
    for (final entry in values.entries) {
      expect(terraKey(key(entry.key)), entry.value);
    }
    expect(terraKey(key(LogicalKeyboardKey.keyA, 'A')), 65);
    expect(terraKey(key(LogicalKeyboardKey.keyA, 'a')), 97);
    expect(terraKey(key(LogicalKeyboardKey.keyE, 'é')), 0x82);
    expect(terraKey(key(LogicalKeyboardKey.f1)), isNull);
    expect(terraKey(key(LogicalKeyboardKey.keyA, 'ab')), isNull);
  });

  test('first and repeat presses are distinct and releases stay local', () {
    final events = <(int, bool)>[];
    final console = TerraConsole(
      (value, repeat) => events.add((value, repeat)),
    );
    console.keyEvent(key(LogicalKeyboardKey.keyA, 'A'));
    console.keyEvent(
      const KeyRepeatEvent(
        physicalKey: PhysicalKeyboardKey.keyA,
        logicalKey: LogicalKeyboardKey.keyA,
        character: 'A',
        timeStamp: Duration.zero,
      ),
    );
    console.keyEvent(
      const KeyUpEvent(
        physicalKey: PhysicalKeyboardKey.keyA,
        logicalKey: LogicalKeyboardKey.keyA,
        timeStamp: Duration.zero,
      ),
    );
    expect(events, [(65, false), (65, true)]);
  });

  test('all CP437 bytes render, including artwork, cursor and last cell', () {
    final console = TerraConsole((_, _) {});
    var rendered = 0;
    console.flush = () => rendered++;
    final bytes = Uint8List(6000);
    for (var i = 0; i < 2000; i++) {
      bytes[i * 3] = i % 256;
      bytes[i * 3 + 1] = 15;
    }
    bytes[5997] = 43;
    console.render(bytes, 3);
    final cells = console.buffer.expand((row) => row).toList();
    expect(cells, hasLength(2000));
    expect(cells[3].glyph, '♥');
    expect(cells[3].background, const Color(0xffffffff));
    expect(cells[186].glyph, '║');
    expect(cells[196].glyph, '─');
    expect(cells[219].glyph, '█');
    expect(cells.last.glyph, '+');
    for (int i = 128; i < 256; i++) {
      expect(terraKey(key(LogicalKeyboardKey.keyA, cells[i].glyph)), i);
    }
    console.render(bytes, -1);
    expect(console.buffer[0][3].foreground, const Color(0xffffffff));
    expect(console.buffer[0][3].background, const Color(0xff000000));
    expect(identical(cells[4], console.buffer[0][4]), isTrue);
    expect(rendered, 2);
    expect(() => console.render(Uint8List(12), -1), throwsFormatException);
  });
}
