import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/utils/colors.dart';

void main() {
  setUp(() {
    final previous = console;
    addTearDown(() => console = previous);
    console = Console();
  });

  String row(int y) => console.buffer[y].map((c) => c.glyph).join();

  test('a single exact-width word is visible on the final allowed line', () {
    addparagraph(3, 4, '12345', x2: 8, y2: 3);
    expect(row(3).substring(4, 9), '12345');
    expect(row(4).trim(), isEmpty);
  });

  test('the last column fits a visible letter after a colored word', () {
    addparagraph(2, 1, '&Rred&x sky blue', x2: 7, y2: 3);
    expect(row(2).substring(1, 8), 'red sky');
    expect(console.buffer[2][1].foreground, red);
    expect(console.buffer[2][5].foreground, lightGray);
    expect(row(3).trim(), 'blue');
  });

  test(
    'long labels wrap within the box and do not overwrite neighboring fields',
    () {
      mvaddstr(3, 8, 'Keep');
      mvaddstr(4, 3, 'Below');
      addparagraph(2, 3, '&RABCDEFGH&xIJK', x2: 7, y2: 3);
      expect(row(2).trim(), 'ABCDE');
      expect(row(3).trim(), 'FGHIJKeep');
      expect(console.buffer[3][5].foreground, red);
      expect(console.buffer[3][6].foreground, lightGray);
      expect(row(4).trim(), 'Below');
    },
  );

  test('blank lines and empty regions remain empty', () {
    addparagraph(2, 1, 'a\n\nb', x2: 6, y2: 5);
    expect(row(3).trim(), isEmpty);
    expect(row(4).trim(), 'b');
    addparagraph(5, 2, 'hidden', x2: 1, y2: 7);
    addparagraph(7, 2, 'hidden', x2: 12, y2: 6);
    for (final y in [5, 6, 7]) {
      expect(row(y).trim(), isEmpty);
    }
  });
}
