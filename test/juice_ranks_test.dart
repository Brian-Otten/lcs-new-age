import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_display/print_creature_info.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/juice_ranks.dart';
import 'package:lcs_new_age/creature/level.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

void main() {
  late String xml;
  setUpAll(() async {
    await ensureGameDataLoaded();
    xml = await rootBundle.loadString('assets/xml/juice_ranks.xml');
  });
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    final oldTable = juiceRanks;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      juiceRanks = oldTable;
    });
    gameState = GameState();
    console = Console();
  });

  test('scaled rank targets match thresholds and preserve recovery', () {
    for (final percent in [0, 25, 99, 150, 200, 500]) {
      gameState.rules[Rule.juiceRankPercent] = percent;
      expect(levelFromXP(-50), -2);
      expect(juiceRanks.nextTarget(-1, percent: percent), 0);
      for (int juice = 0; juice <= 1000; juice++) {
        final next = juiceRanks.nextTarget(juice, percent: percent);
        if (next == null) {
          expect(levelFromXP(juice), levelFromXP(1000));
        } else {
          expect(levelFromXP(next - 1), levelFromXP(juice));
          expect(levelFromXP(next), greaterThan(levelFromXP(juice)));
        }
      }
    }
  });

  test('rank bonuses, penalties and recruitment scale independently', () {
    final member = Creature()
      ..align = Alignment.liberal
      ..hireId = 51
      ..birthDate = DateTime(1995, 6, 1)
      ..juice = 25;
    final rules = gameState.rules;
    rules[Rule.juiceRankPercent] = 200;
    rules[Rule.juiceAttributeBonusPercent] = 200;
    rules[Rule.juiceRecruitPercent] = 300;
    rules[Rule.recruitBonus] = 2;
    expect(member.level, 3);
    expect(member.maxSubordinates, 5);
    expect(member.juice, 25);
    final base = member.permanentAttribute(Attribute.intelligence);
    expect(
      levelAttribute(member, Attribute.intelligence),
      (base * 1.4).round(),
    );
    expect(
      levelAttribute(member, Attribute.wisdom),
      member.permanentAttribute(Attribute.wisdom),
    );
    member.juice = -50;
    expect(levelAttribute(member, Attribute.intelligence), 1);
    rules[Rule.juiceAttributePenaltyPercent] = 0;
    expect(levelAttribute(member, Attribute.intelligence), base);
  });

  test('packaged data and fallback agree at all rank boundaries', () {
    expect(juiceRanks, isNot(same(JuiceRanks.standard)));
    const thresholds = [-50, -49, -9, 0, 10, 50, 100, 200, 500, 1000];
    final member = Creature()
      ..align = Alignment.liberal
      ..birthDate = DateTime(1995, 6, 1)
      ..hireId = 51;
    for (int i = 0; i < thresholds.length; i++) {
      final level = i - 2;
      final start = thresholds[i];
      final stock = JuiceRanks.standard[level];
      expect(stock.minJuice, start);
      member.juice = start;
      expect(member.level, level);
      expect(levelFromXP(start - 1), max(-2, level - 1));
      expect(member.maxSubordinates, stock.recruits);
      expect(juiceRanks[level].attributePercent, stock.attributePercent);
      for (final alignment in Alignment.values) {
        expect(levelTitle(level, alignment), stock.title(alignment));
      }
      for (int value = 1; value <= 40; value++) {
        member.rawAttributes[Attribute.strength] = value;
        final multiplier = switch (level) {
          -2 => 0.0,
          -1 => 0.6,
          0 => 0.8,
          _ => 1 + (level - 1) / 10,
        };
        expect(
          levelAttribute(member, Attribute.strength),
          max(1, (value * multiplier).round()),
        );
      }
    }
    expect(levelFromXP(1100), 7);
    expect(juiceRanks.nextTarget(-49), 0);
    expect(juiceRanks.nextTarget(1000), isNull);
    expect(levelTitle(8, Alignment.liberal), 'Elite Liberal II');
  });

  test(
    'a custom rank changes recruitment, attributes and the on-screen target',
    () {
      juiceRanks = JuiceRanks.fromXml(
        xml
            .replaceFirst('minJuice="50"', 'minJuice="35"')
            .replaceFirst('recruits="1"', 'recruits="4"')
            .replaceFirst('attributePercent="120"', 'attributePercent="175"')
            .replaceFirst('Socialist Threat', 'Organizer'),
      );
      gameState.rules[Rule.recruitBonus] = 2;
      final member = Creature()
        ..align = Alignment.liberal
        ..birthDate = DateTime(1995, 6, 1)
        ..hireId = 51
        ..juice = 34;
      expect(member.level, 2);
      printFullCreatureStats(member);
      expect(
        console.buffer[10].map((c) => c.glyph).join(),
        contains('Next:  35'),
      );
      member.juice = 35;
      expect(member.title, 'Organizer');
      expect(member.maxSubordinates, 6);
      expect(member.attribute(Attribute.strength), 18);
      expect(member.attribute(Attribute.wisdom), 10);
      expect(juiceRanks.nextTarget(35), 100);
    },
  );

  test('invalid rank files never partially replace the active table', () {
    final before = juiceRanks;
    for (final invalid in [
      '<juiceRanks/>',
      '<juiceRanks>',
      xml.replaceFirst('level="5"', 'level="4"'),
      xml.replaceFirst('minJuice="50"', 'minJuice="10"'),
      xml.replaceFirst('minJuice="0"', 'minJuice="1"'),
      xml.replaceFirst('minJuice="1000"', 'minJuice="999"'),
      xml.replaceFirst('recruits="1"', 'recruits="-1"'),
      xml.replaceFirst('attributePercent="120"', 'attributePercent="301"'),
      xml.replaceFirst('Socialist Threat', ' '),
    ]) {
      expect(
        () => juiceRanks = JuiceRanks.fromXml(invalid),
        throwsFormatException,
      );
      expect(juiceRanks, same(before));
    }
  });
}
