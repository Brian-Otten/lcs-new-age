import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/activities/courses.dart';
import 'package:lcs_new_age/daily/activities/learning.dart';
import 'package:lcs_new_age/daily/activities/recruiting.dart';
import 'package:lcs_new_age/daily/activities/teaching.dart';
import 'package:lcs_new_age/daily/recruitment.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/saveload/load_xml_data.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;
  final screens = <String>[];
  @override
  Future<String> getkey() async {
    screens.add(buffer.map((row) => row.map((c) => c.glyph).join()).join('\n'));
    return keys.removeAt(0);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      PreparedGameData.fromMods([]).publish();
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState();
    console = _Input([]);
    final city = City('Home', 'H', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([SiteType.warehouse]);
  });

  Creature member() {
    final person = Creature()
      ..align = Alignment.liberal
      ..location = sites.first
      ..base = sites.first;
    pool.add(person);
    return person;
  }

  PreparedGameData prepare(String source) =>
      PreparedGameData.fromMods([XmlMod.parse('classes.xml', source)]);

  test(
    'reload updates a warm recruitment list and a paid class assignment',
    () async {
      const id = 'CREATURE_BUSKER';
      final before = recruitableCreatures;
      expect(before.any((r) => r.type.id == id), isFalse);
      final paid = courses[ActivityType.takeClass]!;
      expect(paid.length, 18);
      expect(paid.containsKey(Skill.streetSmarts), isFalse);
      final next = prepare(File('mods/street_music.xml').readAsStringSync());
      expect(recruitableCreatures, same(before));
      next.publish();
      final busker = recruitableCreatures.singleWhere((r) => r.type.id == id);
      expect(busker.difficulty, 3);
      expect(busker.contacts(9), 3);
      gameState.rules
        ..[Rule.recruitSearchBonus] = 15
        ..[Rule.contactLimit] = 7;
      expect(busker.contacts(9), 7);
      expect(
        courses[ActivityType.takeClass]![Skill.streetSmarts],
        contains('crowd'),
      );
      final student = member()
        ..activity = Activity(ActivityType.takeClass, skill: Skill.streetSmarts)
        ..rawSkill[Skill.streetSmarts] = 1;
      gameState.rules
        ..[Rule.classXp] = 27
        ..[Rule.classXpLoss] = 6;
      ledger.forceSetFunds(100);
      await doActivityTakeClasses([student]);
      expect(student.skillXP(Skill.streetSmarts), 21);
      expect(ledger.funds, 70);
      PreparedGameData.fromMods([]).publish();
      expect(recruitableCreatures.any((r) => r.type.id == id), isFalse);
      expect(recruitableCreatures.length, before.length);
      console = _Input([' ']);
      await doActivityTakeClasses([student]);
      expect(ledger.funds, 70);
      expect(student.activity.type, ActivityType.none);
    },
  );

  test('lowering the class cap stops billing but allows self-study', () async {
    gameState.rules
      ..[Rule.studyXp] = 17
      ..[Rule.classLevelLimit] = 1;
    final student = member()
      ..activity = Activity(ActivityType.takeClass, skill: Skill.art)
      ..rawSkill[Skill.art] = 1;
    ledger.forceSetFunds(100);
    console = _Input([' ']);
    await doActivityTakeClasses([student]);
    expect(student.activity.type, ActivityType.none);
    expect(ledger.funds, 100);
    student.activity = Activity(ActivityType.study, skill: Skill.art);
    await doActivityStudy([student]);
    expect(student.skillXP(Skill.art), 17);
    expect(ledger.funds, 100);
  });

  test(
    'teaching uses the mod list, workload, supply quote and both XP caps',
    () async {
      prepare('''<courses><course idname="teachFighting" mode="replace">
      <skill idname="music"/>
    </course></courses>''').publish();
      gameState.rules
        ..[Rule.lessonLimit] = 1
        ..[Rule.teacherXp] = 4
        ..[Rule.teachingBonus] = 8
        ..[Rule.lessonXpLimit] = 9;
      final teacher = member()
        ..activity = Activity(ActivityType.teachFighting)
        ..rawSkill[Skill.dodge] = 2
        ..rawSkill[Skill.music] = 2
        ..rawSkill[Skill.teaching] = 2;
      final student = member();
      member();
      ledger.forceSetFunds(10);
      expect(teachingCost(ActivityType.teachFighting), 10);
      await doActivityTeach([teacher]);
      expect(ledger.funds, 0);
      expect(student.skillXP(Skill.dodge), 0);
      expect(student.skillXP(Skill.music), 9);
      expect(teacher.skillXP(Skill.teaching), 8);
    },
  );

  test(
    'recruitment dialogue and meeting cost follow the adjusted threshold',
    () async {
      gameState.rules
        ..[Rule.meetingThreshold] = 1
        ..[Rule.conservativeReserve] = 1
        ..[Rule.moderateReserve] = 0
        ..[Rule.meetingXp] = 8;
      final recruiter = member();
      final contact = Creature()
        ..location = sites.first
        ..align = Alignment.conservative;
      final meeting = RecruitmentSession(contact, recruiter)..rawEagerness = 2;
      expect(meeting.eagerness, 1);
      contact.align = Alignment.moderate;
      expect(meeting.eagerness, 2);
      final input = _Input(['b', ' ', ' ']);
      console = input;
      await completeRecruitMeeting(meeting, recruiter);
      expect(input.screens.first, contains('ready to fight'));
      expect(recruiter.skillXP(Skill.persuasion), 8);
    },
  );

  test('invalid skills, duplicates and bad recruitment divisors never apply', () {
    final original = courses;
    for (final source in [
      '<courses><course idname="teachAnything"/></courses>',
      '<courses><course idname="teachFighting" mode="replace"/></courses>',
      '<courses><course idname="takeClass"><skill idname="fly"/></course></courses>',
      '<courses><course idname="teachCovert"><skill idname="art"/><skill idname="art"/></course></courses>',
      '<creatures><creaturetype idname="CREATURE_BUSKER"><recruit_activity_difficulty>-2</recruit_activity_difficulty></creaturetype></creatures>',
    ]) {
      expect(() => prepare(source), throwsFormatException, reason: source);
      expect(courses, same(original));
    }
  });
}
