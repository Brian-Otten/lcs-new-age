import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/newspaper/display_news.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';

// Keep a regression in the synchronous line-justification loop from hanging
// the whole test process.
void _drawNarrowColumn(SendPort result) {
  const start = 10;
  final left = List.filled(25, start);
  final right = List.filled(25, start + 7);
  displayNewsStory('Election news&rABCDEFGHIJK&r&cVote', left, right, 2, null);
  result.send([
    for (final row in console.buffer.skip(2).take(5))
      row.skip(start).take(9).map((cell) => cell.glyph).join(),
  ]);
}

void main() {
  setUp(() {
    final oldConsole = console;
    addTearDown(() => console = oldConsole);
    console = Console();
  });

  test('single words and long words wrap inside narrow columns', () async {
    final result = ReceivePort();
    addTearDown(result.close);
    final worker = await Isolate.spawn(_drawNarrowColumn, result.sendPort);
    addTearDown(() => worker.kill(priority: Isolate.immediate));
    expect(await result.first.timeout(const Duration(seconds: 5)), [
      'Election ',
      'news     ',
      'ABCDEFGH ',
      'IJK      ',
      '  Vote   ',
    ]);
  });

  test('wrapped words stay inside changing ad margins until the last row', () {
    final story = NewsStory();
    final left = List.filled(25, 4)..[24] = 2;
    final right = List.filled(25, 6);
    displayNewsStory('ABCDEFGHIJK', left, right, 23, story);
    String row(int y) =>
        console.buffer[y].take(8).map((cell) => cell.glyph).join();
    expect(row(23), '    ABC ');
    expect(row(24), '  DEFGH ');
    expect(story.body, 'ABCDEFGHIJK');
  });

  test('full lines are justified and paragraph breaks stay blank', () {
    final left = List.filled(25, 0);
    final right = List.filled(25, 7);
    displayNewsStory('one two three&r&rfour', left, right, 0, null);
    String row(int y) =>
        console.buffer[y].take(8).map((cell) => cell.glyph).join();
    expect(row(0), 'one  two');
    expect(row(1), 'three   ');
    expect(row(2), '        ');
    expect(row(3), 'four    ');
  });
}
