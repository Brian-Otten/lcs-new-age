import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/terra/simulation.dart';
import 'package:lcs_new_age/terra/simulation/random.dart';

class _WarHost extends SimulationHost {
  int prompts = 0;
  @override
  void frame(Uint8List cells, int cursor) {}
  @override
  Future<int> readKey() async {
    prompts++;
    return 32;
  }

  @override
  Future<void> persist(Map<String, Uint8List> snapshot) async {}
}

RevolutionaryArmy _army(String name, int land, int strength) =>
    RevolutionaryArmy()
      ..name.setText(name)
      ..mapcoverage = land
      ..strength = strength;

void main() {
  late TerraSimulation game;
  late _WarHost host;
  setUp(() {
    host = _WarHost();
    game = TerraSimulation(host, {
      'art/Revolutionary_Armies.txt': Uint8List.fromList(
        'NewArmy m= North\nEndArmy\nNewArmy m= South\nEndArmy\n'.codeUnits,
      ),
    }, initialSeed: 42);
  });

  test('a removed army cannot control a siege before monthly cleanup', () {
    game.locations.add(
      Location(game)
        ..armyController = 1
        ..city = -1,
    );
    game.revolutionaryArmies.add(_army('North', 100, 50));
    expect(game.getArmyForLocation(0), -1);
    game.locations.single.armyController = 0;
    expect(game.getArmyForLocation(0), 0);
  });

  test('all mission tracks contribute to reduced NEC corruption', () {
    game.globalDifficultyCounter = 600;
    expect(game.necCorruptionStrength, 10);
    game.necDefeats[SKILL_SCIENCE] = 9;
    expect(game.necCorruptionStrength, 7);
    game.necDefeats.last = 7;
    expect(game.necCorruptionStrength, 6);
    game.globalDifficultyCounter = 0;
    expect(game.necCorruptionStrength, 0);
  });

  test('violence decays before war, then starts one campaign only', () async {
    game.globalViolenceCounter = 1000;
    game.globalViolenceThreshold = 2000;
    await game.advanceCivilWar();
    expect(game.globalViolenceCounter, 944);
    game.globalViolenceCounter = game.globalViolenceThreshold;
    await game.advanceCivilWar();
    expect(game.civilwarcherry, 1);
    expect(game.revolutionaryArmies, hasLength(2));
    expect(game.newsStories.single.type, NEWSSTORY_CIVILWAR_STARTED);
    await game.advanceCivilWar();
    expect(game.revolutionaryArmies, hasLength(2));
    expect(game.newsStories.last.type, NEWSSTORY_CIVILWAR_BATTLE);
    expect(
      game.newsStories.last.attackerArmyName.toString(),
      isNot(game.newsStories.last.defenderArmyName.toString()),
    );
  });

  test(
    'legacy active armies survive a stale trigger and skipped papers',
    () async {
      game.globalViolenceCounter = game.globalViolenceThreshold;
      final north = _army('North', 45, 0);
      final south = _army('South', 55, -4);
      game.revolutionaryArmies.addAll([
        _army('Gone', 0, 0),
        north,
        _army('Lost', 0, 10),
        south,
      ]);
      for (final id in [-1, 0, 1, 2, 3, 10]) {
        game.locations.add(Location(game)..armyController = id);
      }
      await game.advanceCivilWar();
      expect(game.civilwarcherry, 1);
      expect(game.revolutionaryArmies, [north, south]);
      expect(game.locations.map((site) => site.armyController), [
        -1,
        -1,
        0,
        -1,
        1,
        -1,
      ]);
      expect(game.newsStories, isEmpty);
    },
  );

  test('declining an early allied victory continues the war', () async {
    game.civilwarcherry = 1;
    game.revolutionaryArmies.addAll([
      _army('Lost', 0, 0),
      _army('North', 50, 0)..lcsAlignment = 1,
      _army('South', 50, 0)..lcsAlignment = 1,
    ]);
    await game.advanceCivilWar();
    expect(host.prompts, 1);
    await game.advanceCivilWar();
    expect(host.prompts, 1);
    expect(game.revolutionaryArmies, hasLength(2));
  });

  test(
    'sole neutral army restores government once without fighting itself',
    () async {
      game.civilwarcherry = 1;
      game.revolutionaryArmies.addAll([
        _army('North', 100, 100)..laws[LAW_GAY] = ALIGN_LIBERAL,
        _army('Lost', 0, 0),
      ]);
      game.locations.add(Location(game)..armyController = 0);
      await game.advanceCivilWar();
      expect(game.laws[LAW_GAY], ALIGN_LIBERAL);
      expect(game.newsStories, isEmpty);
      expect(game.civilwarcherry, -1);
      expect(game.locations.single.armyController, -1);
      expect(game.revolutionaryArmies, isEmpty);
      game.laws[LAW_GAY] = ALIGN_MODERATE;
      await game.advanceCivilWar();
      expect(game.laws[LAW_GAY], ALIGN_MODERATE);
      expect(host.prompts, 1);
    },
  );

  test('civil war announcements retain their headline priority', () {
    for (final type in [
      NEWSSTORY_CIVILWAR_STARTED,
      NEWSSTORY_CIVILWAR_ARMYVANQUISHED,
    ]) {
      final story = NewsStory()..type = type;
      game.setPriority(story);
      expect(story.priority, 60000);
    }
  });

  test(
    'law changes rename existing sites without wiping campaign progress',
    () {
      final fire = Location.ofType(game, SITE_GOVERNMENT_FIRESTATION, -1)
        ..heat = 23
        ..closed = 7
        ..mapped = true
        ..armyController = 2
        ..highsecurity = 4;
      fire.changes.add(SiteChange.at(2, 4, 0, 1));
      game.locations.add(fire);
      final oldMap = List<int>.of(fire.mapSeed);
      final oldLaws = List<int>.of(game.laws);
      game.laws[LAW_FREESPEECH] = ALIGN_ARCHCONSERVATIVE;
      game.updateworldLaws(game.laws, oldLaws);
      expect(fire.name.toString(), 'Fireman HQ');
      expect(fire.hidden, isFalse);
      expect(fire.mapSeed, oldMap);
      expect(fire.heat, 23);
      expect(fire.closed, 7);
      expect(fire.mapped, isTrue);
      expect(fire.armyController, 2);
      expect(fire.highsecurity, 4);
      expect(fire.changes, hasLength(1));
    },
  );

  test(
    'a term-limited election retires the outgoing encounter identity',
    () async {
      game.year = 2012;
      game.month = 11;
      game.execTerm = 2;
      game.uniqueCreatures.presID = 123;
      await game.elections(0, 0);
      expect(game.uniqueCreatures.presID, -1);
      expect(game.execTerm, 1);
    },
  );

  test('a villain coup retires the old president during disbanding', () async {
    final villain = Creature(game);
    game.uniqueCreatures.presID = 123;
    game.rng = CampaignRandom(21); // Executive replacement
    await game.completeEvilPlan(villain, 1, ALIGN_ARCHCONSERVATIVE, 0);
    expect(game.uniqueCreatures.presID, -1);
    expect(game.executive[EXEC_PRESIDENT], ALIGN_ARCHCONSERVATIVE);
    expect(host.prompts, 0);
  });

  test('a villain law change updates matching sites immediately', () async {
    final villain = Creature(game);
    final court = Location.ofType(game, SITE_GOVERNMENT_COURTHOUSE, -1);
    game.locations.add(court);
    game.rng = CampaignRandom(131); // Change death penalty
    await game.completeEvilPlan(villain, 1, ALIGN_ARCHCONSERVATIVE, 0);
    expect(game.laws[LAW_DEATHPENALTY], ALIGN_ARCHCONSERVATIVE);
    expect(court.name.toString(), 'Halls of Ultimate Judgment');
    expect(host.prompts, 0);
  });

  test('a forced Stalinist appointment uses temporary court bias', () async {
    final villain = Creature(game);
    game.courtLiberal = 11;
    game.courtStalin = 22;
    game.rng = CampaignRandom(4); // Supreme Court replacement
    await game.completeEvilPlan(villain, 1, ALIGN_STALINIST, 0);
    expect(game.court.where((judge) => judge == ALIGN_STALINIST), hasLength(1));
    expect(game.courtLiberal, 11);
    expect(game.courtStalin, 22);
    expect(host.prompts, 0);
  });
}
