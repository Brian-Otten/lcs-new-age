import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/newspaper/major_event.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/utils/game_options.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    final oldTone = gameOptions.lighterTone;
    addTearDown(() {
      gameState = oldState;
      gameOptions.lighterTone = oldTone;
      reseedRNG();
    });
    gameState = GameState();
    gameOptions.lighterTone = false;
  });

  String article([Publication outlet = Publication.times]) {
    final story = NewsStory.unpublished(NewsStories.majorEvent)
      ..publication = outlet;
    reseedRNG(seed: 2);
    final result = generateMajorEventContent(View.lgbtRights, true, story);
    expect(result.headline, 'CRIME OF HATE');
    return result.storyText!;
  }

  test('ordinary newspapers apply maximum censorship under a speech ban', () {
    laws[Law.lgbtRights] = DeepAlignment.archConservative;
    laws[Law.freeSpeech] = DeepAlignment.archConservative;
    final text = article();
    expect(text, contains('[confused man]'));
    expect(text, contains('as we all know'));
  });

  test('the Guardian and unrestricted papers keep the uncensored label', () {
    laws[Law.lgbtRights] = DeepAlignment.archConservative;
    laws[Law.freeSpeech] = DeepAlignment.archConservative;
    final guardian = article(Publication.liberalGuardian);
    expect(guardian, contains('a trans woman,'));
    expect(guardian, isNot(contains('as we all know')));

    laws[Law.freeSpeech] = DeepAlignment.eliteLiberal;
    expect(article(), contains('a trans woman,'));
  });
}
