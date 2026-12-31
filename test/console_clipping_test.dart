import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';

void main() {
  setUp(() {
    final old = console;
    addTearDown(() => console = old);
    console = Console();
  });

  test('a centered name wider than the screen keeps its visible columns', () {
    final name = 'ABCD${'X' * 78}YZ';
    mvaddstrCenter(0, name);
    expect(
      console.buffer.first.map((c) => c.glyph).join(),
      name.substring(3, 83),
    );
  });

  test('the visible part of a clipped option remains clickable', () {
    addOptionText(3, -3, 'A', 'A - Read');
    expect(console.buffer[3][0].glyph, ' ');
    expect(console.buffer[3][1].glyph, 'R');
    expect(console.buffer[3][1].mouseClickKey, 'A');
    expect(console.buffer[3][5].mouseClickKey, isNull);
  });

  test('offscreen rows and clicks leave the screen and input alone', () {
    console.mvaddstr(-1, 0, 'invisible');
    console.mvaddstr(console.height, 0, 'invisible');
    console.handleMouseClick(-1, 0);
    console.handleMouseClick(0, -1);
    expect(console.buffer.first.first.glyph, ' ');
    expect(console.checkkey(), isEmpty);
  });

  test('a partial mouse region touches only its visible cells after erase', () {
    console.erase();
    console.registerMouseRegion(-1, -1, 3, 2, 'A');
    expect(console.buffer[0][0].mouseClickKey, 'A');
    expect(console.buffer[0][1].mouseClickKey, 'A');
    expect(console.buffer[0][2].mouseClickKey, isNull);
    expect(console.buffer[1][0].mouseClickKey, isNull);
  });
}
