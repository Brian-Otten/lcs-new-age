import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/activities/fundraising.dart';
import 'package:lcs_new_age/daily/activities/fundraising_rules.dart';
import 'package:lcs_new_age/daily/activities/graffiti.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/saveload/load_xml_data.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _Input extends Console {
  @override
  Future<String> getkey() async => ' ';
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
    gameState = GameState()..date = DateTime(2026, 2, 3);
    console = _Input();
    final city = City('Home', 'H', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([SiteType.tenement]);
    sites.first.controller = SiteController.lcs;
    ledger.forceSetFunds(0);
  });

  Creature member() {
    final person = Creature()
      ..align = Alignment.liberal
      ..location = sites.first
      ..base = sites.first
      ..equippedClothing = Clothing('CLOTHING_CLOTHES');
    pool.add(person);
    return person;
  }

  PreparedGameData music(String fields) => PreparedGameData.fromMods([
    XmlMod.parse(
      'music.xml',
      '<fundraising><activity idname="sellMusic" $fields/></fundraising>',
    ),
  ]);

  test(
    'stock income tables preserve boundaries and all five drug law rates',
    () {
      final worker = member();
      for (final (score, donations, art) in [
        (10, 0.5, 1.0),
        (11, 0.25, 1.0),
        (35, 0.25, 1.0),
        (36, 0.125, 0.5),
        (65, 0.125, 0.5),
        (66, 0.0625, 0.25),
        (90, 0.0625, 0.25),
        (91, 0.03125, 0.25),
      ]) {
        publicOpinion.updateAll((key, value) => score.toDouble());
        final clothes = worker.clothing.type.professionalism + 1;
        expect(
          estimateDonationsIncome(worker, estimate: true),
          (7 * donations * clothes).round(),
        );
        expect(estimateArtIncome(worker, estimate: true), (7 * art).round());
        expect(
          estimateMusicIncome(worker, estimate: true),
          (7 * art / 4).round(),
        );
      }
      for (final law in DeepAlignment.values) {
        laws[Law.drugs] = law;
        expect(
          estimateBrownieIncome(worker, estimate: true),
          (21 * [4, 2, 1, 0.5, 0.25][law.index]).round(),
        );
      }
    },
  );

  test(
    'modded music jobs share skill weights, pay and training with previews',
    () async {
      music(
        'skills="art art law" influence="none" mood="100 100 100 100 100" pay="200" noInstrument="100"',
      ).publish();
      gameState.rules
        ..[Rule.musicIncomePercent] = 50
        ..[Rule.artsIncomePercent] = 200
        ..[Rule.fundraisingXp] = 8;
      final worker = member()..rawSkill[Skill.art] = 1;
      expect(fundraisers[ActivityType.sellMusic]!.skillText, 'Art x2, Law');
      reseedRNG(seed: 17);
      expect(estimateMusicIncome(worker, estimate: true), 16);
      expect(nextRngSeed, Random(17).nextInt(0x7fffffff));
      expect(worker.skillXP(Skill.art), 0);
      await doActivitySellMusic([worker]);
      expect(worker.skillXP(Skill.music), 0);
      expect(worker.skillXP(Skill.art), 16);
      expect(worker.skillXP(Skill.law), 8);
      expect(ledger.funds, worker.income);
      expect(worker.income, inInclusiveRange(6, 26));
      expect(worker.income.isEven, isTrue);
    },
  );

  test('bad pay tables leave live jobs intact', () {
    final before = fundraisers;
    for (final fields in [
      'skills="noSuchSkill"',
      'skills=""',
      'influence="bad"',
      'mood="100 NaN 12 4 2"',
      'thresholds="10 10 30 40"',
      'drugLaw="10 20 30 40"',
      'noInstrument="-2"',
      'pay="1001"',
      'skills="law law law law law law law law law"',
    ]) {
      expect(() => music(fields), throwsFormatException, reason: fields);
    }
    expect(fundraisers, same(before));
  });

  test(
    'rent day, aging and disabling probabilistic checks work in play',
    () async {
      ledger.forceSetFunds(200);
      sites.first.rent = 90;
      gameState.rules
        ..[Rule.rentDay] = 28
        ..[Rule.agingStart] = 60
        ..[Rule.agingDays] = 1
        ..[Rule.agingStep] = 10
        ..[Rule.graffitiChecks] = 0;
      await collectRent();
      expect(ledger.funds, 200);
      gameState.date = DateTime(2026, 2, 28);
      await collectRent();
      expect(ledger.funds, 110);
      final older = member()..birthDate = DateTime(1960, 1, 1);
      await advanceRosterDay();
      expect(older.permanentHealthDamage, 1);
      gameState.rules[Rule.agingDays] = 0;
      await advanceRosterDay();
      expect(older.permanentHealthDamage, 1);
      reseedRNG(seed: 23);
      expect(gameState.rules.chance(Rule.graffitiChecks), isFalse);
      expect(nextRngSeed, Random(23).nextInt(0x7fffffff));
    },
  );

  test(
    'a failed bleeding check costs the configured blood loss and trains the medic',
    () async {
      final patient = member();
      final medic = member()..rawSkill[Skill.firstAid] = 2;
      patient.body.parts.first.bleeding = 2;
      patient.blood -= 15;
      final before = patient.blood;
      gameState.rules
        ..[Rule.careHealing] = 0
        ..[Rule.medicalRoll] = 1
        ..[Rule.bleedingDifficulty] = 2
        ..[Rule.bleedingDamage] = 3
        ..[Rule.medicXpLimit] = 2;
      await dailyHealing();
      expect(patient.blood, before - 6);
      expect(medic.skillXP(Skill.firstAid), 2);
      gameState.rules[Rule.bleedingDifficulty] = 1;
      await dailyHealing();
      expect(patient.body.parts.first.bleeding, 0);
      expect(patient.blood, before - 6);
    },
  );

  test(
    'graffiti can switch between tagging and a guaranteed two-day mural',
    () async {
      final artist = member()..activity = Activity(ActivityType.graffiti);
      sites.single.loot.add(Weapon('WEAPON_SPRAYCAN'));
      gameState.rules
        ..[Rule.graffitiChecks] = 0
        ..[Rule.muralStart] = 0
        ..[Rule.tagArtXp] = 7
        ..[Rule.graffitiArtXp] = 2
        ..[Rule.graffitiStreetXp] = 3
        ..[Rule.muralArtXp] = 10;
      await doActivityGraffiti([artist]);
      expect(artist.skillXP(Skill.art), 9);
      expect(artist.skillXP(Skill.streetSmarts), 3);
      expect(artist.activity.view, isNull);
      gameState.rules
        ..[Rule.muralStart] = 1
        ..[Rule.muralStartFloor] = 1
        ..[Rule.muralDays] = 1;
      await doActivityGraffiti([artist]);
      expect(artist.activity.view, isNotNull);
      await doActivityGraffiti([artist]);
      expect(artist.activity.view, isNull);
      expect(artist.skillXP(Skill.art), 33);
      expect(artist.skillXP(Skill.streetSmarts), 9);
    },
  );
}
