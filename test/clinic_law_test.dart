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
    final result = generateMajorEventContent(View.womensRights, true, story);
    expect(result.headline, 'CLINIC MURDER');
    return result.storyText!;
  }

  test('clinic wording follows abortion law independently of equality', () {
    laws[Law.genderEquality] = DeepAlignment.eliteLiberal;
    laws[Law.abortion] = DeepAlignment.conservative;
    expect(article(), contains('performed illegal abortions'));

    laws[Law.genderEquality] = DeepAlignment.conservative;
    laws[Law.abortion] = DeepAlignment.liberal;
    expect(article(), contains('performed abortions'));
    laws[Law.abortion] = DeepAlignment.moderate;
    expect(article(), contains('performed semi-legal abortions'));
  });

  test('the Guardian keeps neutral wording under an abortion ban', () {
    laws[Law.abortion] = DeepAlignment.archConservative;
    expect(article(Publication.liberalGuardian), contains('performed abortions'));
  });
}
