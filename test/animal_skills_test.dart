import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/body.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/sitemode/fight.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState();
    final city = City('Seattle', 'SEA', '');
    cities.add(city);
    city.addDistrict('Downtown', '').addSites([
      SiteType.geneticsLab,
      SiteType.policeStation,
      SiteType.armyBase,
      SiteType.prison,
      SiteType.ceoHouse,
    ]);
    activeSite = sites.first;
    reseedRNG(seed: 42);
  });

  test('a healthy dog counters a melee miss by more than ten', () {
    final dog = Creature.fromId(CreatureTypeIds.guardDog);
    dog.rawAttributes[Attribute.strength] = 15;
    dog.blood = 100;
    expect(canCounterMelee(dog, 10), isFalse);
    expect(canCounterMelee(dog, 11), isTrue);
    dog.blood = 70;
    expect(canCounterMelee(dog, 11), isFalse);
  });

  test('all stock animals roll their mapped attacks and counter in melee', () {
    final expected = {
      BodyType.canine: (35, 2, 4, 2),
      BodyType.monster: (50, 3, 4, 0),
      BodyType.warpedBear: (65, 3, 5, 0),
      BodyType.purpleGorilla: (55, 3, 3, 0),
      BodyType.pinkElephant: (100, 2, 6, -2),
      BodyType.madCow: (80, 2, 4, 0),
      BodyType.sixLeggedPig: (35, 5, 3, 0),
      BodyType.giantMosquito: (60, 2, 3, 2),
      BodyType.flamingRabbit: (150, 2, 4, 0),
    };
    for (var i = 0; i < 250 && expected.isNotEmpty; i++) {
      final c = Creature.fromId(
        i == 0 ? CreatureTypeIds.guardDog : CreatureTypeIds.genetic,
      );
      final stats = expected.remove(c.body.type);
      if (stats == null) continue;
      final attack = c.getAttack(false, false, true)!;
      expect((
        attack.damage,
        attack.numberOfAttacks,
        attack.successiveAttacksDifficulty,
        attack.accuracyBonus,
      ), stats);
      expect(attack.skill, Skill.martialArts);
      final counter = c.getAttack(false, true, true)!;
      expect(counter.ranged, isFalse);
      if (c.body.type == BodyType.flamingRabbit) {
        expect(attack.ranged, isTrue);
        expect(attack.fire!.chance, 10);
        expect(counter.damage, 30);
        expect(counter.fire, isNull);
      }
    }
    expect(expected, isEmpty);
  });

  test('old unarmed gorilla keeps wounds when acquiring its XML weapon', () {
    final c = Creature.fromId(CreatureTypeIds.genetic)
      ..body = purpleGorillaBody();
    c.body.parts.first.relativeHealth = 0.5;
    final restored = Creature.fromJson(jsonDecode(jsonEncode(c)));
    expect(restored.weapon.typeName, 'WEAPON_CRUSHING_FISTS');
    expect(restored.body.parts.first.relativeHealth, 0.5);
  });

  test('custom animal skills get no automatic combat bonus', () {
    final type = creatureTypes[CreatureTypeIds.guardDog]!;
    final original = type.skillPoints;
    addTearDown(() => type.skillPoints = original);
    type.skillPoints = {Skill.dodge: (1, 1)};
    final dog = Creature.fromId(CreatureTypeIds.guardDog);
    expect(dog.skill(Skill.dodge), 1);
    expect(dog.skill(Skill.martialArts), 0);
  });

  for (final id in [CreatureTypeIds.guardDog, CreatureTypeIds.genetic]) {
    test('$id rolls only its combat skills and respects caps', () {
      final dog = id == CreatureTypeIds.guardDog;
      for (var i = 0; i < 100; i++) {
        final c = Creature.fromId(id);
        expect(
          c.skill(Skill.martialArts),
          dog ? inInclusiveRange(4, 5) : inInclusiveRange(6, 8),
        );
        expect(
          c.skill(Skill.dodge),
          dog ? inInclusiveRange(3, 4) : inInclusiveRange(6, 8),
        );
        for (final skill in Skill.values) {
          expect(c.skill(skill), lessThanOrEqualTo(c.skillCap(skill)));
          if (skill != Skill.martialArts && skill != Skill.dodge) {
            expect(c.skill(skill), 0);
          }
        }
      }
    });

    test('$id keeps trained skills on reload', () {
      final c = Creature.fromId(id);
      c.rawSkill[Skill.dodge] = 3;
      final restored = Creature.fromJson(jsonDecode(jsonEncode(c)));
      expect(restored.rawSkill, c.rawSkill);
    });
  }
}
