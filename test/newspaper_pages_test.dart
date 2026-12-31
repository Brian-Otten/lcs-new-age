import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/newspaper/run_news_cycle.dart';

import 'test_support.dart';

class _TrackedStory extends NewsStory {
  _TrackedStory(int score) : super.unpublished(NewsStories.ccsDefeated) {
    priority = score;
  }
  int reads = 0;
  @override
  int get priority {
    reads++;
    return super.priority;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState();
  });

  test('page assignment respects ties, prominence and display order', () {
    final lead = _TrackedStory(110);
    final a = _TrackedStory(70);
    final b = _TrackedStory(70);
    final lessProminent = _TrackedStory(50);
    final original = [a, lessProminent, lead, b];
    newsStories.addAll(original);
    assignPageNumbersToNewspaperStories();
    expect(newsStories, original);
    expect(newsStories.map((story) => story.page), [3, 5, 1, 4]);
    expect(newsStories.map((story) => story.guardianpage), [2, 4, 1, 3]);
  });

  test('suppressed actions do not consume a page', () {
    NewsStory.prepare(NewsStories.squadSiteAction);
    final lead = NewsStory.prepare(NewsStories.majorEvent);
    assignPageNumbersToNewspaperStories();
    expect(newsStories, [lead]);
    expect(lead.page, 1);
    expect(lead.guardianpage, 1);
  });

  test('a large edition does not scan all priorities for every page', () {
    final stories = List.generate(100, (i) => _TrackedStory(200 - i));
    newsStories.addAll(stories);
    assignPageNumbersToNewspaperStories();
    expect(stories.last.page, 100);
    expect(stories.fold<int>(0, (n, story) => n + story.reads), lessThan(5000));
  });
}
