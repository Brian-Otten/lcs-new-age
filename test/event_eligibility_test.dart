import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/newspaper/major_event.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/newspaper/run_news_cycle.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    addTearDown(() {
      gameState = oldState;
      reseedRNG();
    });
    gameState = GameState();
    publicOpinion[View.cableNews] = 0;
    publicOpinion[View.amRadio] = 0;
  });

  test('conservative media cannot select a prohibited radio story', () {
    laws[Law.freeSpeech] = DeepAlignment.archConservative;
    final story = NewsStory.prepare(NewsStories.majorEvent)
      ..view = View.amRadio
      ..liberalSpin = true;
    assignPublicationsToNewspaperStories();
    expect(story.publicationAlignment, DeepAlignment.archConservative);
    expect(story.liberalSpin, isTrue);
  });

  test('the Guardian cannot report a new execution after abolition', () {
    laws[Law.deathPenalty] = DeepAlignment.eliteLiberal;
    publicOpinion[View.lcsKnown] = 100;
    publicOpinion[View.lcsLiked] = 100;
    final writer = Creature()
      ..align = Alignment.liberal
      ..activity = Activity(ActivityType.writeGuardian);
    writer.rawSkill[Skill.writing] = 10;
    pool.add(writer);
    final story = NewsStory.prepare(NewsStories.majorEvent)
      ..view = View.deathPenalty
      ..liberalSpin = false;
    reseedRNG(seed: 10);
    assignPublicationsToNewspaperStories();
    expect(story.publication, Publication.liberalGuardian);
    expect(story.liberalSpin, isFalse);
  });

  test('publication bias still chooses an eligible alternative', () {
    laws[Law.freeSpeech] = DeepAlignment.moderate;
    final story = NewsStory.prepare(NewsStories.majorEvent)
      ..view = View.amRadio
      ..liberalSpin = true;
    assignPublicationsToNewspaperStories();
    expect(story.liberalSpin, isFalse);
  });

  test('random events still exclude both sides of a settled issue', () {
    laws[Law.housing] = DeepAlignment.eliteLiberal;
    laws[Law.genderEquality] = DeepAlignment.archConservative;
    reseedRNG(seed: 17);
    final stories = List.generate(500, (_) => randomMajorEventStory());
    expect(stories.map((story) => story.view), isNot(contains(View.housing)));
    final equality = stories.where((s) => s.view == View.womensRights);
    expect(equality, isNotEmpty);
    expect(equality.every((story) => !story.liberalSpin), isTrue);
  });
}
