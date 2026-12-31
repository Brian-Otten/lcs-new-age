import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/newspaper/run_news_cycle.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/views.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState();
    final city = City('City', 'City', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([SiteType.bank]);
    publicOpinion[View.ccsHated] = 50;
  });

  for (final type in [
    NewsStories.ccsSiteAction,
    NewsStories.ccsKilledInSiteAction,
  ]) {
    test('neutral coverage of $type reflects violence in the final story', () {
      publicOpinion[View.amRadio] = 100;
      publicOpinion[View.cableNews] = 100;
      final story = NewsStory.prepare(type)..loc = sites.first;

      assignPublicationsToNewspaperStories();
      assignPageNumbersToNewspaperStories();
      expect(story.publicationAlignment, DeepAlignment.moderate);
      expect(story.drama, contains(Drama.illegalGunUsed));
      expect(story.liberalSpin, isTrue);
      handlePublicOpinionImpact(story);
      expect(publicOpinion[View.ccsHated], greaterThan(50));
    });
  }

  test('partisan outlets keep their own spin on a CCS attack', () {
    publicOpinion[View.amRadio] = 0;
    publicOpinion[View.cableNews] = 0;
    final story = NewsStory.prepare(NewsStories.ccsSiteAction)
      ..loc = sites.first;

    assignPublicationsToNewspaperStories();
    assignPageNumbersToNewspaperStories();
    expect(story.publicationAlignment, DeepAlignment.archConservative);
    expect(story.liberalSpin, isFalse);
  });
}
