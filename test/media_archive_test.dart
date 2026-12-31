import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/media_overview.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;
  final screens = <String>[];

  @override
  Future<String> getkey() async {
    screens.add(buffer.map((row) => row.map((c) => c.glyph).join()).join('\n'));
    return keys.removeAt(0);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    final previous = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = previous;
      console = oldConsole;
    });
    gameState = GameState();
    gameState.newsArchive.addAll([
      for (int i = 0; i < 19; i++)
        NewsStory()
          ..headline = 'Story $i'
          ..body = 'Report $i',
    ]);
  });

  test('reading each article on page two keeps the archive there', () async {
    final input = _Input([']', 'a', 'Enter', 'b', 'Enter', 'Enter']);
    console = input;
    await mediaOverview();
    expect(
      gameState.newsArchive.where((n) => !n.unread).map((n) => n.headline),
      ['Story 0', 'Story 1'],
    );
    expect(input.screens.last, contains('(2/2)'));
    expect(input.screens.last, contains('A - Story 1'));
    expect(input.screens.last, contains('support the Liberal Crime Squad'));
  });

  test('the newest story is first and an empty archive still closes', () async {
    console = _Input(['a', 'Enter', 'Enter']);
    await mediaOverview();
    expect(gameState.newsArchive.last.unread, isFalse);
    gameState.newsArchive.clear();
    console = _Input(['Enter']);
    await mediaOverview();
  });
}
