import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_display/print_creature_info.dart';
import 'package:lcs_new_age/common_display/print_party.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/saveload/save_load.dart';

import 'test_support.dart';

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
    console = Console();
  });

  Future<void> startWith(Map<String, Object> fields) async {
    final raw =
        jsonDecode(await File('test/saves/moe_1_5.json').readAsString())
            as Map<String, dynamic>;
    final data = raw['saveData'] as Map<String, dynamic>;
    final squad = data['lcs'] as Map<String, dynamic>;
    final people = squad['pool'] as List<dynamic>;
    (people.first as Map<String, dynamic>).addAll(fields);
    expect(await loadGameFromSave(SaveFile.fromJson(raw)), isTrue);
  }

  test(
    'a partial skill table can be displayed and trained after loading',
    () async {
      await startWith({
        'rawSkill': {'art': 4},
        'rawSkillXP': {'art': 7},
      });
      final founder = pool.first;
      printSkillSummary(2, 0, founder);
      expect(founder.skill(Skill.art), 4);
      expect(founder.skillXP(Skill.art), 7);
      expect(founder.rawSkill[Skill.computers], 0);
      expect(founder.rawSkillXP[Skill.computers], 0);
      founder.train(Skill.computers, 3);
      expect(founder.skillXP(Skill.computers), greaterThan(0));
    },
  );

  test('missing attributes use a new character’s defaults on load', () async {
    await startWith({
      'rawAttributes': {'heart': 14, 'agility': 6},
    });
    final founder = pool.first;
    expect(founder.skillCap(Skill.computers), greaterThan(0));
    expect(founder.rawAttributes[Attribute.heart], 14);
    expect(founder.rawAttributes[Attribute.agility], 6);
    expect(founder.rawAttributes[Attribute.intelligence], 10);
    founder.adjustAttribute(Attribute.intelligence, 1);
    final restored = GameState.fromJson(
      jsonDecode(jsonEncode(gameState)) as Map<String, dynamic>,
    );
    expect(restored.lcs.pool.first.rawAttributes[Attribute.intelligence], 11);
  });

  test(
    'the crime sheet accepts partial counts and preserves existing charges',
    () async {
      await startWith({
        'wantedForCrimes': {'theft': 3},
        'pastConvictions': {'theft': 1},
      });
      final founder = pool.first;
      printFullCreatureCrimes(founder);
      expect(founder.wantedForCrimes[Crime.theft], 3);
      expect(founder.pastConvictions[Crime.theft], 1);
      expect(founder.wantedForCrimes[Crime.arson], 0);
      expect(founder.pastConvictions[Crime.arson], 0);
      final restored = GameState.fromJson(
        jsonDecode(jsonEncode(gameState)) as Map<String, dynamic>,
      );
      expect(restored.lcs.pool.first.wantedForCrimes, founder.wantedForCrimes);
    },
  );
}
