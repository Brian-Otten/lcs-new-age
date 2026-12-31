import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    addTearDown(() {
      gameState = oldState;
      reseedRNG();
    });
    gameState = GameState();
  });

  for (final today in [DateTime(2023, 1, 1), DateTime(2024, 2, 29)]) {
    test('young adults reach the configured minimum on $today', () {
      gameState.date = today;
      final type = creatureTypes.values.firstWhere((t) => t.age == (18, 25));
      final creature = Creature();
      reseedRNG(seed: 42);
      final ages = List.generate(5000, (_) {
        creature.birthDate = type.randomBirthay;
        return creature.age;
      });
      expect(ages.reduce(min), 18);
      expect(ages.reduce(max), 24);
    });
  }
}
