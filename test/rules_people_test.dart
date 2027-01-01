import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_actions/common_actions.dart';
import 'package:lcs_new_age/common_display/print_creature_info.dart';
import 'package:lcs_new_age/common_display/print_party.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/body.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/sitemode/chase_sequence.dart';
import 'package:lcs_new_age/sitemode/miscactions.dart';
import 'package:lcs_new_age/utils/colors.dart';

import 'test_support.dart';

class _Input extends Console {
  @override
  Future<String> getkey() async => 'b';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState();
    console = _Input();
  });

  Creature member({Creature? boss}) {
    final recruit = Creature()
      ..align = Alignment.liberal
      ..birthDate = DateTime(1995, 6, 1)
      ..boss = boss;
    pool.add(recruit);
    return recruit;
  }

  Creature startRaid() {
    mode = GameMode.site;
    activeSite = Site(SiteType.warehouse);
    squads.add(Squad());
    activeSquad = squads.single;
    return member()..squad = activeSquad;
  }

  test('attribute XP applies before campaign scaling and rounds down', () {
    final student = member()
      ..rawAttributes[Attribute.agility] = 12
      ..rawAttributes[Attribute.intelligence] = 6
      ..rawAttributes[Attribute.charisma] = 3;
    student.train(Skill.driving, 10);
    expect(student.skillXP(Skill.driving), 10);
    gameState.rules[Rule.attributeSkillXp] = 1;
    gameState.rules[Rule.skillXpPercent] = 150;
    student.train(Skill.firearms, 10);
    expect(student.skillXP(Skill.firearms), 30);
    student.train(Skill.computers, 10);
    expect(student.skillXP(Skill.computers), 15);
    student.train(Skill.persuasion, 11); // 5.5 truncates to 5 before 150%.
    expect(student.skillXP(Skill.persuasion), 8);
    student.train(Skill.teaching, 0);
    student.train(Skill.teaching, -1);
    expect(student.skillXP(Skill.teaching), 0);
    student.train(Skill.teaching, 1);
    expect(student.skillXP(Skill.teaching), 2);
  });

  test('each XP award reflects age, injuries, Juice and recovery', () {
    final student = member()
      ..birthDate = DateTime(1965)
      ..rawAttributes[Attribute.charisma] = 10;
    gameState.rules[Rule.attributeSkillXp] = 1;
    void checkGain(int expected) {
      final before = student.skillXP(Skill.persuasion);
      student.train(Skill.persuasion, 6);
      expect(student.skillXP(Skill.persuasion) - before, expected);
    }

    checkGain(12); // +2 Charisma for age.
    (student.body as HumanoidBody).missingLeftEye = true;
    checkGain(10);
    student.juice = 50;
    checkGain(12);
    student.blood = student.maxBlood ~/ 2;
    checkGain(6);
    student.blood = student.maxBlood;
    checkGain(12);
    student.juice = -10;
    checkGain(6);
    gameState.rules[Rule.juiceAttributePenaltyPercent] = 0;
    checkGain(10);
  });

  test('standard raids still bank only 1.5 levels of XP until rollover', () {
    final raider = startRaid();
    raider.train(Skill.firearms, 500);
    expect(raider.skill(Skill.firearms), 0);
    expect(raider.skillXP(Skill.firearms), 150);
    raider.skillUp();
    expect(raider.skill(Skill.firearms), 1);
    expect(raider.skillXP(Skill.firearms), 50);
  });

  test('raid awards cross repeated thresholds and stop at the attribute', () {
    final raider = startRaid()..rawAttributes[Attribute.agility] = 5;
    gameState.rules[Rule.raidSkillUps] = 1;
    raider.rawSkillXP[Skill.law] = 100;
    raider.train(Skill.firearms, 337);
    expect(raider.skill(Skill.firearms), 3);
    expect(raider.skillXP(Skill.firearms), 7);
    expect(raider.skill(Skill.law), 0);
    raider.train(Skill.firearms, 123);
    expect(raider.skill(Skill.firearms), 4);
    expect(raider.skillXP(Skill.firearms), 0);
    raider.train(Skill.firearms, 1000);
    raider.train(Skill.firearms, 1000);
    expect(raider.skill(Skill.firearms), 5);
    expect(raider.skillXP(Skill.firearms), 0);
    raider.skillUp();
    expect(raider.skill(Skill.firearms), 5);
    expect(raider.skill(Skill.law), 1);
  });

  test(
    'picking a lock improves the next check and saves the new level',
    () async {
      final raider = startRaid()
        ..rawAttributes[Attribute.intelligence] = 10
        ..juice = 50
        ..rawSkill[Skill.security] = 3;
      gameState.rules[Rule.raidSkillUps] = 1;
      gameState.rules[Rule.attributeSkillXp] = 1;
      gameState.rules[Rule.skillXpBase] = 25;
      gameState.rules[Rule.skillXpStep] = 0;
      expect(raider.skillCheck(Skill.security, 12, take10: true), isFalse);
      // Even the lowest roll opens a cage. Juice raises Intelligence to 12,
      // doubling the 30 XP award to 60.
      expect(await unlock(UnlockTypes.cage), UnlockResult.unlocked);
      expect(raider.skillCheck(Skill.security, 12, take10: true), isTrue);
      expect(raider.skill(Skill.security), 5);
      expect(raider.skillXP(Skill.security), 10);
      final restored = GameState.fromJson(jsonDecode(jsonEncode(gameState)));
      expect(restored.rules[Rule.raidSkillUps], 1);
      expect(restored.rules[Rule.attributeSkillXp], 1);
      final saved = restored.lcs.pool.single;
      expect(saved.skill(Skill.security), 5);
      expect(saved.skillXP(Skill.security), 10);
    },
  );

  test(
    'only raiding squad members gain levels immediately, including escape',
    () {
      final raider = startRaid();
      final enemy = Creature()..align = Alignment.conservative;
      final reserve = member();
      gameState.rules[Rule.raidSkillUps] = 1;
      for (final other in [enemy, reserve]) {
        other.train(Skill.dodge, 200);
        expect(other.skill(Skill.dodge), 0);
        expect(other.skillXP(Skill.dodge), 150);
      }
      final originalChase = chaseSequence;
      addTearDown(() => chaseSequence = originalChase);
      chaseSequence = ChaseSequence(activeSite!, fromRaid: true)
        ..location = City('Washington', 'DC', '').addDistrict('Central', '');
      mode = GameMode.carChase;
      raider.train(Skill.driving, 100);
      expect(raider.skill(Skill.driving), 1);
      mode = GameMode.footChase;
      raider.train(Skill.dodge, 100);
      expect(raider.skill(Skill.dodge), 1);
      chaseSequence = ChaseSequence(chaseSequence!.location);
      raider.train(Skill.dodge, 200);
      expect(raider.skill(Skill.dodge), 1);
      mode = GameMode.base;
      raider.train(Skill.business, 500);
      expect(raider.skill(Skill.business), 0);
      expect(raider.skillXP(Skill.business), 150);
    },
  );

  test('training, level indicators and rollover use the same XP curve', () {
    gameState.rules[Rule.skillXpBase] = 50;
    gameState.rules[Rule.skillXpStep] = 5;
    gameState.rules[Rule.skillXpPercent] = 200;
    const skill = Skill.business;
    final student = member()..rawSkill[skill] = 2;
    student.train(skill, 15);
    expect(student.skillXP(skill), 30);
    printSkillValue(student, skill, 1, 0);
    expect(console.buffer[1].map((c) => c.glyph).join(), contains('2.50'));
    printSkillSummary(2, 0, student, showWeaponSkill: false);
    expect(console.buffer[2].first.foreground, lightGray);
    student.train(skill, 16);
    printSkillSummary(2, 0, student, showWeaponSkill: false);
    expect(console.buffer[2].first.foreground, white);
    student.skillUp();
    expect(student.skill(skill), 3);
    expect(student.skillXP(skill), 2);
    student.train(skill, 1000);
    expect(student.skillXP(skill), (65 * 1.5).round());
  });

  test(
    'small awards, negative starting skills and the skill cap stay bounded',
    () {
      gameState.rules[Rule.skillXpBase] = 10;
      gameState.rules[Rule.skillXpStep] = 10;
      gameState.rules[Rule.skillXpPercent] = 10;
      const skill = Skill.business;
      final student = member()..rawSkill[skill] = -1;
      expect(skillXpNeeded(-1), 10);
      student.train(skill, 0);
      expect(student.skillXP(skill), 0);
      student.train(skill, 1);
      expect(student.skillXP(skill), 1);
      student.train(skill, 90);
      student.skillUp();
      expect(student.skill(skill), 0);
      expect(student.skillXP(skill), 0);
      student.rawSkill[skill] = student.skillCap(skill);
      student.train(skill, 1000);
      expect(student.skillXP(skill), 0);
    },
  );

  test('large XP totals preserve level order and show the exact threshold', () {
    gameState.rules[Rule.skillXpBase] = 1000;
    gameState.rules[Rule.skillXpStep] = 100;
    final student = member()
      ..rawAttributes[Attribute.intelligence] = 90
      ..rawSkill[Skill.business] = 70
      ..rawSkill[Skill.law] = 71;
    student.train(Skill.business, 11000);
    String row(int y) => console.buffer[y].map((c) => c.glyph).join();
    printTopSkills(0, 0, student, 2);
    expect(row(1), contains('Law: 71.00'));
    expect(row(2), contains('Business: 70.99+'));
    printFullCreatureStats(student);
    expect(row(6), contains('Law:'));
    expect(row(7), contains('Business:'));
    student.train(Skill.law, 8099);
    printSkillValue(student, Skill.law, 22, 0);
    expect(row(22), startsWith('71.99 '));
    student.train(Skill.law, 1);
    printSkillValue(student, Skill.law, 23, 0);
    expect(row(23), startsWith('71.99+'));
  });

  test('extra recruit slots stack with rank and respect exclusions', () {
    gameState.rules[Rule.founderRecruitBonus] = 3;
    gameState.rules[Rule.recruitBonus] = 2;
    final founder = member()..juice = 100;
    final recruit = member(boss: founder);
    member(boss: founder).seduced = true;
    expect(founder.maxSubordinates, 8);
    expect(founder.subordinatesLeft, 7);
    expect(recruit.maxSubordinates, 2);
    recruit.brainwashed = true;
    expect(recruit.maxSubordinates, 0);
    expect(founder.subordinatesLeft, 8);
  });

  test('recruiter share can be changed or switched off', () {
    gameState.rules[Rule.recruiterSharePercent] = 25;
    final founder = member();
    final recruiter = member(boss: founder);
    final recruit = member(boss: recruiter);
    addjuice(recruit, 80, 1000);
    addjuice(recruit, -16, -50);
    expect([recruit.juice, recruiter.juice, founder.juice], [64, 16, 4]);
    gameState.rules[Rule.recruiterSharePercent] = 0;
    addjuice(recruit, 80, 1000);
    expect([recruit.juice, recruiter.juice, founder.juice], [144, 16, 4]);
  });

  test('succession uses inclusive thresholds for both positions', () async {
    gameState.rules[Rule.promotionJuice] = 20;
    gameState.rules[Rule.founderSuccessionJuice] = 40;
    gameState.rules[Rule.seducedPromotionJuice] = 60;
    final founder = member();
    final manager = member(boss: founder)..alive = false;
    final recruit = member(boss: manager)..juice = 19;
    expect(await promoteSubordinates(manager), isNull);
    recruit.juice = 20;
    expect(await promoteSubordinates(manager), same(recruit));
    founder.alive = false;
    member(boss: founder)
      ..juice = 59
      ..seduced = true;
    recruit.juice = 39;
    expect(await promoteSubordinates(founder), isNull);
    recruit.juice = 40;
    expect(await promoteSubordinates(founder), same(recruit));
  });

  test(
    'natural recovery affects living members and stops at full health',
    () async {
      gameState.rules[Rule.baseHealing] = 5;
      final injured = member();
      injured.blood -= 6;
      final dead = member()
        ..alive = false
        ..blood = 0;
      await advanceRosterDay();
      expect(injured.blood, injured.maxBlood - 1);
      await advanceRosterDay();
      expect(injured.blood, injured.maxBlood);
      expect(dead.blood, 0);
    },
  );

  test(
    'daily care uses site support and discharges at the stay limit',
    () async {
      gameState.rules[Rule.hospitalSkill] = 12;
      gameState.rules[Rule.outsideCareSkill] = 8;
      gameState.rules[Rule.firstAidPerBlood] = 4;
      gameState.rules[Rule.careHealing] = 2;
      gameState.rules[Rule.maxHospitalDays] = 2;
      gameState.rules[Rule.hospitalBillPercent] = 50;
      laws[Law.healthcare] = DeepAlignment.moderate;
      final city = City('City', 'C', '');
      cities.add(city);
      final district = city.addDistrict('Center', '');
      district.addSites([
        SiteType.warehouse,
        SiteType.bank,
        SiteType.universityHospital,
      ]);
      final home = district.sites.first;
      final outside = member()..location = district.sites[1];
      final patient = member()
        ..base = home
        ..medicalBills = 25
        ..location = district.sites.last;
      outside.blood -= 20;
      patient.blood -= 20;
      await dailyHealing();
      expect(outside.blood, outside.maxBlood - 16);
      expect(patient.blood, patient.maxBlood - 15);
      expect(patient.hospitalized, isTrue);
      expect(patient.medicalBills, 75);
      gameState.rules[Rule.hospitalBillPercent] = 0;
      await dailyHealing();
      expect(patient.blood, patient.maxBlood - 10);
      expect(patient.medicalBills, 75);
      expect(patient.site, same(home));
      expect(patient.daysHospitalized, 0);
    },
  );
}
