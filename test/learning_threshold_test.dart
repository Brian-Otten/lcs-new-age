import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/activities/learning.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';

import 'test_support.dart';

class _ClassConsole extends Console {
  int messages = 0;
  @override
  Future<String> getkey() async {
    messages++;
    return ' ';
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  const skill = Skill.business;
  late _ClassConsole display;
  late Creature student;

  setUp(() {
    final old = console;
    addTearDown(() => console = old);
    console = display = _ClassConsole();
    gameState = GameState();
    ledger.forceSetFunds(60);
    student = Creature();
  });

  test('two introductory classes pass exactly at 100 XP', () async {
    student.activity = Activity(ActivityType.takeClass, skill: skill);
    await doActivityTakeClasses([student]);
    expect(student.skill(skill), 0);
    expect(student.skillXP(skill), 50);
    expect(display.messages, 0);
    await doActivityTakeClasses([student]);
    expect(student.skill(skill), 1);
    expect(student.skillXP(skill), 0);
    expect(ledger.funds, 0);
    expect(display.messages, 1);
  });

  test('a class keeps XP above the current threshold', () async {
    student.activity = Activity(ActivityType.takeClass, skill: skill);
    student.rawSkill[skill] = 2;
    student.rawSkillXP[skill] = 85;
    await doActivityTakeClasses([student]);
    expect(student.skill(skill), 3);
    expect(student.skillXP(skill), 5);
    expect(display.messages, 1);
  });

  test(
    'practice counts the exact threshold on the day it is reached',
    () async {
      student.activity = Activity(ActivityType.study, skill: skill);
      student.rawSkillXP[skill] = 95;
      await doActivityStudy([student]);
      expect(student.skill(skill), 1);
      expect(student.skillXP(skill), 0);
      expect(display.messages, 1);
      expect(ledger.funds, 60);
    },
  );
}
