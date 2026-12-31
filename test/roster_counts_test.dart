import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/justice/crimes.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState();
  });

  Map<String, dynamic> saved(Creature person) =>
      jsonDecode(jsonEncode(person)) as Map<String, dynamic>;

  test('all skill and crime keys round-trip with independent values', () {
    final person = Creature();
    for (final skill in Skill.values) {
      person.rawSkill[skill] = skill.index;
      person.rawSkillXP[skill] = skill.index + 10;
    }
    for (final crime in Crime.values) {
      person.wantedForCrimes[crime] = crime.index;
      person.pastConvictions[crime] = crime.index + 100;
    }
    final data = saved(person);
    final restored = Creature.fromJson(data);
    expect(restored.rawSkill, person.rawSkill);
    expect(restored.rawSkillXP, person.rawSkillXP);
    expect(restored.wantedForCrimes, person.wantedForCrimes);
    expect(restored.pastConvictions, person.pastConvictions);
    expect(saved(restored), data);
  });

  test('sparse maps retain order, integer conversion and writable values', () {
    final data = saved(Creature())
      ..['rawSkill'] = {'writing': 4.0, 'art': 2}
      ..['pastConvictions'] = {'theft': 3.0};
    final restored = Creature.fromJson(data);
    expect(restored.rawSkill.keys, orderedEquals([Skill.writing, Skill.art]));
    expect(restored.rawSkill[Skill.writing], isA<int>());
    expect(restored.pastConvictions, {Crime.theft: 3});
    restored.pastConvictions[Crime.arson] = 4;
    expect(restored.wantedForCrimes[Crime.arson], 0);
    expect(Creature().pastConvictions[Crime.arson], 0);
  });

  test('unknown table keys still fail instead of silently losing entries', () {
    for (final field in [
      'rawSkill',
      'rawSkillXP',
      'wantedForCrimes',
      'pastConvictions',
    ]) {
      final data = saved(Creature())..[field] = {'unknown': 7};
      expect(() => Creature.fromJson(data), throwsArgumentError);
    }
  });
}
