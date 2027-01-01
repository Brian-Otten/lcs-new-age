import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/body.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    gameState = GameState()
      ..date = DateTime(2026, 1, 1)
      ..disbanding = true;
  });

  Creature reload(Creature c) => Creature.fromJson(jsonDecode(jsonEncode(c)));

  test('young monsters have adult stats without changing calendar age', () {
    final c = Creature()
      ..typeId = CreatureTypeIds.genetic
      ..birthDate = DateTime(2023)
      ..rawAttributes[Attribute.strength] = 20;
    expect(c.age, 3);
    expect(c.skillCap(Skill.martialArts), 20);
    expect(c.permanentAttribute(Attribute.intelligence), 10);
    c.birthDate = DateTime(1956);
    expect(c.permanentAttribute(Attribute.strength), 14);
  });

  test('guard dogs keep full Strength while young and still age later', () {
    final c = Creature()
      ..typeId = CreatureTypeIds.guardDog
      ..body = dogBody()
      ..birthDate = DateTime(2023)
      ..rawAttributes[Attribute.strength] = 12;
    expect(c.age, 3);
    expect(c.skillCap(Skill.martialArts), 12);
    c.birthDate = DateTime(1956);
    expect(c.permanentAttribute(Attribute.strength), 6);
  });

  test('human children keep existing youth modifiers', () {
    final c = Creature()
      ..typeId = CreatureTypeIds.childLaborer
      ..birthDate = DateTime(2023)
      ..rawAttributes[Attribute.strength] = 20;
    expect(c.permanentAttribute(Attribute.strength), 10);
  });

  for (final (age, oldType) in [
    (13, CreatureTypeIds.teenager),
    (18, CreatureTypeIds.politicalActivist),
  ]) {
    test('birthday $age preserves dogs and repairs canine saves', () async {
      final dog = Creature()
        ..typeId = CreatureTypeIds.guardDog
        ..body = dogBody()
        ..birthDate = DateTime(2026 - age, 1, 2);
      pool.add(dog);
      await advanceRosterDay();
      expect(dog.age, age);
      expect(dog.typeId, CreatureTypeIds.guardDog);
      dog.typeId = oldType;
      final restored = reload(dog);
      expect(restored.typeId, CreatureTypeIds.guardDog);
      expect(restored.weapon.typeName, 'WEAPON_BITE');
      expect(restored.birthDate, dog.birthDate);
    });

    test('birthday $age preserves monster type and repairs old saves', () async {
      final c = Creature()
        ..typeId = CreatureTypeIds.genetic
        ..body = giantMosquitoBody()
        ..birthDate = DateTime(2026 - age, 1, 2);
      pool.add(c);
      await advanceRosterDay();
      expect(c.age, age);
      expect(c.typeId, CreatureTypeIds.genetic);
      c.typeId = oldType;
      final restored = reload(c);
      expect(restored.typeId, CreatureTypeIds.genetic);
      expect(restored.weapon.typeName, 'WEAPON_PROBOSCIS');
      expect(restored.birthDate, c.birthDate);
      expect(reload(Creature()..typeId = oldType).typeId, oldType);
    });
  }
}
