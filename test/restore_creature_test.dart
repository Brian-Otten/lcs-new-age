import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/body.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  late Map<String, dynamic> record;
  setUp(() {
    final old = gameState;
    addTearDown(() {
      gameState = old;
      reseedRNG();
    });
    gameState = GameState();
    final saved = Creature()
      ..name = 'On file'
      ..birthDate = DateTime(1971, 7, 27);
    (saved.body as HumanoidBody).teeth = 19;
    saved.rawAttributes[Attribute.strength] = 15;
    record = jsonDecode(jsonEncode(saved));
    gameState.nextCreatureId = 501;
  });

  test('reading a roster entry preserves data without using the next ID', () {
    final restored = Creature.fromJson(record);
    expect(jsonDecode(jsonEncode(restored)), record);
    final next = Creature();
    expect(next.id, 501);
    expect((next.body as HumanoidBody).teeth, 32);
    expect(next.rawAttributes[Attribute.strength], 10);
  });

  test('reading a saved gender does not consume the next random roll', () {
    reseedRNG(seed: 830);
    final expected = nextRngSeed;
    reseedRNG(seed: 830);
    Creature.fromJson(record);
    expect(nextRngSeed, expected);
  });

  test('a failed decode does not consume a live ID', () {
    record['rawSkillXP'] = null;
    expect(() => Creature.fromJson(record), throwsA(isA<TypeError>()));
    expect(gameState.nextCreatureId, 501);
  });
}
