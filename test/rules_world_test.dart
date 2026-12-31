import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/base_mode.dart' show CantSeeReason;
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/juice_ranks.dart';
import 'package:lcs_new_age/gamestate/economy.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/monthly/advance_month.dart';
import 'package:lcs_new_age/newspaper/major_event.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/newspaper/news_weights.dart';
import 'package:lcs_new_age/newspaper/run_news_cycle.dart';
import 'package:lcs_new_age/newspaper/site_news.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/congress.dart';
import 'package:lcs_new_age/politics/politics.dart';
import 'package:lcs_new_age/politics/supreme_court.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/saveload/load_xml_data.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    final originalCoverage = siteNews;
    final originalWeights = newsWeights;
    addTearDown(() {
      gameState = oldState;
      siteNews = originalCoverage;
      newsWeights = originalWeights;
    });
    gameState = GameState();
    publicOpinion.updateAll((_, _) => 50);
  });

  void addSites(List<SiteType> types) {
    final city = City('City', 'City', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites(types);
  }

  test(
    'major events can be disabled or guaranteed and have signed power',
    () async {
      gameState.rules[Rule.majorEventDays] = 0;
      await generateRandomEventNewsStories();
      expect(newsStories, isEmpty);
      gameState.rules[Rule.majorEventDays] = 1;
      await generateRandomEventNewsStories();
      final story = newsStories.single;
      expect(story.type, NewsStories.majorEvent);
      final issue = story.view!;
      story.liberalSpin = false;
      applyMajorEventOpinion(story);
      expect(publicOpinion[issue], 40); // Default power 20.
      politics.publicInterest[issue] = 0;
      gameState.rules[Rule.majorEventPower] = 50;
      story.liberalSpin = true;
      applyMajorEventOpinion(story);
      expect(publicOpinion[issue], 70);
    },
  );

  test(
    'CCS age thresholds use campaign years and advance one stage at a time',
    () {
      gameState.rules[Rule.ccsEscalationMonths] = 1;
      gameState.rules[Rule.ccsActiveYears] = 0;
      gameState.rules[Rule.ccsAttackYears] = 4;
      gameState.rules[Rule.ccsSiegeYears] = 4;
      gameState.date = gameStartDate;
      updateCcsStrength();
      expect(ccsState, CCSStrength.active);
      gameState.date = DateTime(gameStartDate.year + 3, 12, 31);
      updateCcsStrength();
      expect(ccsState, CCSStrength.active);
      gameState.date = DateTime(gameStartDate.year + 4);
      updateCcsStrength();
      expect(ccsState, CCSStrength.attacks);
      gameState.rules[Rule.ccsEscalationMonths] = 0;
      updateCcsStrength();
      expect(ccsState, CCSStrength.attacks);
      publicOpinion.updateAll((_, _) => 95);
      updateCcsStrength();
      expect(ccsState, CCSStrength.sieges);
    },
  );

  test(
    'each CCS mood trigger is independent and strictly above its threshold',
    () {
      gameState.rules[Rule.ccsEscalationMonths] = 0;
      for (final (rule, stage) in [
        (Rule.ccsActiveMood, CCSStrength.active),
        (Rule.ccsAttackMood, CCSStrength.attacks),
        (Rule.ccsSiegeMood, CCSStrength.sieges),
      ]) {
        final previous = ccsState;
        gameState.rules[rule] = 50;
        updateCcsStrength();
        expect(ccsState, previous);
        gameState.rules[rule] = 49;
        updateCcsStrength();
        expect(ccsState, stage);
      }
    },
  );

  test('CCS coverage, backer arrests and defeat use separate rolls', () async {
    addSites([SiteType.bank]);
    gameState.rules[Rule.majorEventDays] = 0;
    gameState.rules[Rule.ccsStrikeDays] = 1;
    ccsState = CCSStrength.active;
    await generateRandomEventNewsStories();
    expect(newsStories.single.loc, same(sites.single));
    newsStories.clear();
    gameState.rules[Rule.ccsStrikeDays] = 0;
    gameState.rules[Rule.ccsBackerDays] = 1;
    gameState.rules[Rule.ccsRaidDays] = 1;
    ccsExposure = CCSExposure.exposed;
    await generateRandomEventNewsStories();
    expect(newsStories.single.type, NewsStories.ccsNoBackers);
    expect(ccsExposure, CCSExposure.nobackers);
    await generateRandomEventNewsStories();
    expect(newsStories.last.type, NewsStories.ccsDefeated);
    expect(ccsState, CCSStrength.defeated);
  });

  test(
    'monthly interest, influence and broadcast pressure are independent',
    () async {
      gameState.cantSeeReason = CantSeeReason.other;
      pool.add(Creature()..align = Alignment.liberal);
      politics.publicInterest[View.lcsKnown] = 9;
      politics.backgroundInfluence[View.lcsKnown] = 100;
      await advanceMonth();
      expect(politics.publicInterest[View.lcsKnown], 4);
      expect(politics.backgroundInfluence[View.lcsKnown], 66);

      gameState.rules[Rule.interestRetention] = 100;
      gameState.rules[Rule.influenceRetention] = 0;
      for (final pressure in [0, 300]) {
        gameState.rules[Rule.mediaPressure] = pressure;
        publicOpinion[View.amRadio] = 0;
        publicOpinion[View.cableNews] = 0;
        publicOpinion[View.taxes] = 50;
        // These opposing forces outweigh even the most extreme random rolls.
        politics.backgroundInfluence[View.taxes] = 300;
        await advanceMonth();
        expect(
          publicOpinion[View.taxes],
          pressure == 0 ? greaterThan(50) : lessThan(50),
        );
        expect(politics.publicInterest[View.lcsKnown], 4);
        expect(politics.backgroundInfluence[View.taxes], 0);
      }
    },
  );

  test(
    'poll weight can redirect a one-bill agenda against its majority',
    () async {
      gameState.cantSeeReason = CantSeeReason.other;
      politics.supremeCourtPurged = true;
      politics.termLimitsPassed = true;
      politics.house = List.filled(10, DeepAlignment.eliteLiberal);
      politics.senate = List.filled(4, DeepAlignment.eliteLiberal);
      exec[Exec.president] = DeepAlignment.eliteLiberal;
      publicOpinion.updateAll((_, _) => 0);
      laws.updateAll((_, _) => DeepAlignment.moderate);
      gameState.rules[Rule.maxBills] = 1;
      gameState.rules[Rule.publicPressure] = 1000;
      await congress();
      expect(laws.values, everyElement(DeepAlignment.moderate));
      gameState.rules[Rule.publicPressure] = 0;
      await congress();
      expect(
        laws.values.where((law) => law == DeepAlignment.liberal),
        hasLength(1),
      );
    },
  );

  test('a two-case docket hears exactly two different laws', () async {
    gameState.cantSeeReason = CantSeeReason.other;
    gameState.rules[Rule.maxCourtCases] = 2;
    politics.court = List.filled(9, DeepAlignment.eliteLiberal);
    laws.updateAll((_, _) => DeepAlignment.archConservative);
    await supremeCourt();
    expect(
      laws.values.where((law) => law == DeepAlignment.conservative),
      hasLength(2),
    );
  });

  test(
    'the bundled news weights match every standard score and repeat cap',
    () {
      for (final action in Drama.values) {
        expect(newsWeights[action], (
          points: action.standardPoints,
          limit: action.standardLimit,
        ), reason: action.name);
      }
    },
  );

  test('custom action weights change priority without hiding gun use', () {
    lcsInPublicEye = true;
    final story = NewsStory.unpublished(NewsStories.squadSiteAction)
      ..drama.addAll(List.filled(12, Drama.tagging))
      ..drama.addAll(List.filled(4, Drama.stoleSomething))
      ..drama.addAll([Drama.carCrash, Drama.legalGunUsed]);
    setpriority(story);
    expect(story.priority, 50); // 10 tags and an uncapped crash.
    final warnings = <String>[];
    newsWeights = parseNewsWeights('''
      <newsWeights>
        <action idname="tagging" points="4"/>
        <action idname="stoleSomething" points="7" limit="2"/>
        <action idname="carCrash" points="-2"/>
        <action idname="unknown" points="3"/>
      </newsWeights>
    ''', warn: warnings.add);
    expect(warnings, hasLength(2));
    setpriority(story);
    expect(story.priority, 12 * 4 + 2 * 7 + 30);
    expect(story.legalGunUsed, isTrue);
    expect(story.illegalGunUsed, isFalse);
    expect(story.drama, hasLength(18));
  });

  test(
    'missing and malformed tables fall back independently at startup',
    () async {
      final oldRanks = juiceRanks;
      final oldEconomy = economy;
      addTearDown(() {
        juiceRanks = oldRanks;
        economy = oldEconomy;
      });
      await loadRuleTables((file) async {
        if (file.endsWith('juice_ranks.xml')) throw FlutterError('missing');
        if (file.endsWith('economy.xml')) return '<economy>';
        if (file.endsWith('site_news.xml')) return '';
        return '<newsWeights><action idname="tagging" points="10"/></newsWeights>';
      });
      expect(juiceRanks, same(JuiceRanks.standard));
      expect(economy, same(const Economy()));
      expect(siteNews, same(standardSiteNews));
      expect(newsPriorityFromActions({Drama.tagging: 2}), 20);
      await loadRuleTables((file) async => throw FlutterError('missing'));
      expect(newsPriorityFromActions({Drama.tagging: 12}), 20);
      expect(siteNews, same(standardSiteNews));
    },
  );

  test('bundled site coverage keeps special cases and normal priority', () {
    expect(siteNews, hasLength(25));
    for (final entry in standardSiteNews.entries) {
      final actual = siteNews[entry.key]!;
      final standard = entry.value;
      expect(
        actual,
        isNot(same(standard)),
        reason: 'Missing XML for ${entry.key}',
      );
      expect(actual.focus, standard.focus);
      expect(actual.issues, standard.issues);
      expect(actual.censorshipIssues, standard.censorshipIssues);
      expect(actual.priority, standard.priority);
      expect(actual.actionPriority, standard.actionPriority);
    }
    expect(siteNews[SiteType.bank]!.focus, View.taxes);
    final fire = siteNews[SiteType.fireStation]!;
    expect(fire.affectedIssues(censored: false), isEmpty);
    expect(fire.affectedIssues(censored: true), [View.freeSpeech]);
    addSites([
      SiteType.bank,
      SiteType.tenement,
      SiteType.drugHouse,
      SiteType.clinic,
    ]);
    lcsInPublicEye = true;
    for (final (index, location) in sites.indexed) {
      final story = NewsStory.unpublished(NewsStories.squadSiteAction)
        ..loc = location
        ..drama.add(Drama.bankStickup);
      setpriority(story);
      expect(story.priority, [200, 10, 0, 100][index]);
    }
  });

  test('modded site changes coverage and opinions, ignoring bad fields', () {
    final warnings = <String>[];
    siteNews = parseSiteNews('''
      <siteNews>
        <site idname="clinic" actionPriority="150"
              focus="taxes" issues="taxes taxes" />
        <site idname="clinic" priority="0" />
        <site idname="nonexistent" />
        <site idname="bank" priority="-7" />
        <site idname="policeStation" issues="unknown" />
      </siteNews>
    ''', warn: warnings.add);
    expect(warnings, hasLength(4));
    expect(siteNews[SiteType.bank], same(standardSiteNews[SiteType.bank]));
    expect(siteNews[SiteType.policeStation]!.priority, 200);
    expect(siteNews[SiteType.clinic]!.issues, [View.taxes]);
    expect(siteNews[SiteType.clinic]!.priority, 100);
    addSites([SiteType.clinic]);
    lcsInPublicEye = true;
    final story = NewsStory.unpublished(NewsStories.squadSiteAction)
      ..loc = sites.single
      ..drama.add(Drama.bankStickup)
      ..page = 1
      ..liberalSpin = true;
    setpriority(story);
    expect(story.priority, 150);
    handlePublicOpinionImpact(story);
    expect(publicOpinion[View.taxes], greaterThan(50));
    expect(publicOpinion[View.healthcare], 50);
  });
}
