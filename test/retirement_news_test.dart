import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/newspaper/major_event.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    final old = gameState;
    addTearDown(() => gameState = old);
    gameState = GameState();
  });

  int forecast(int inGameYear) {
    gameState.date = DateTime(inGameYear, 6);
    reseedRNG(seed: 17);
    final article = generateMajorEventContent(
      View.retirement,
      false,
      NewsStory.unpublished(NewsStories.majorEvent),
    );
    final match = RegExp(r'depleted by (\d{4})').firstMatch(article.storyText!);
    return int.parse(match![1]!);
  }

  test('an insolvency forecast stays in the future in a late campaign', () {
    expect(forecast(2100), inInclusiveRange(2105, 2109));
  });

  test(
    'the forecast follows the campaign year with the same random choices',
    () {
      expect(forecast(2070) - forecast(2040), 30);
    },
  );
}
