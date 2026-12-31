import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_builder.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature creature;
  late CreatureType type;

  setUp(() {
    type = CreatureType('TEST_ATTRIBUTES')
      ..attributePoints = {
        for (final attribute in Attribute.values)
          attribute: (5 - attribute.index, 5 + attribute.index),
      };
    creature = Creature();
    creature.rawAttributes.updateAll((key, value) => 5);
  });

  tearDown(() => creatureTypes.remove(type.id));

  for (final points in [-100, -12, 0, 12, 100]) {
    test('allocating $points points preserves seeded choices and limits', () {
      for (var seed = 0; seed < 10; seed++) {
        creature.rawAttributes.updateAll((key, value) => 5);
        final expected = Map.of(creature.rawAttributes);
        final rng = Random(seed);
        for (var i = 0; i < points.abs(); i++) {
          final available = Attribute.values.where((attribute) {
            final next = expected[attribute]! + points.sign;
            return (next - 5).abs() <= attribute.index;
          }).toList();
          if (available.isEmpty) break;
          final choice = available[rng.nextInt(available.length)];
          expected[choice] = expected[choice]! + points.sign;
        }

        reseedRNG(seed: seed);
        distributeAttributePoints(creature, type, points);
        expect(creature.rawAttributes, expected);
        expect(nextRngSeed, rng.nextInt(0x7fffffff));
      }
    });
  }

  test('alignment-adjusted values can only step into the allowed range', () {
    creature.rawAttributes[Attribute.heart] = 12;
    creature.rawAttributes[Attribute.wisdom] = 10;
    distributeAttributePoints(creature, type, -100);
    expect(creature.rawAttributes[Attribute.heart], 12);
    expect(creature.rawAttributes[Attribute.wisdom], 1);
  });
}
