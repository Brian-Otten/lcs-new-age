import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/sitemode/advance.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _AidConsole extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature patient;
  late Creature medic;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState();
    console = _AidConsole();
    squads.add(Squad());
    activeSquad = squads.single;
    patient = Creature()..squad = activeSquad;
    patient.body.parts.first.bleeding = 3;
    medic = Creature()
      ..squad = activeSquad
      ..rawSkill[Skill.firstAid] = 20;
    // The wound does not clot spontaneously on this roll.
    reseedRNG(seed: 123);
  });

  test('an unstunned medic can stop another member bleeding', () async {
    final blood = patient.blood;
    await advancecreature(patient);
    expect(patient.body.parts.first.bleeding, 0);
    expect(patient.blood, blood);
  });

  test('a stunned medic cannot treat a wound', () async {
    medic.stunned = 1;
    final blood = patient.blood;
    await advancecreature(patient);
    expect(patient.body.parts.first.bleeding, 3);
    expect(patient.blood, blood - 3);
  });

  test(
    'the patient cannot treat themselves when the medic is too weak',
    () async {
      medic.blood = 40;
      patient.rawSkill[Skill.firstAid] = 20;
      await advancecreature(patient);
      expect(patient.body.parts.first.bleeding, 3);
    },
  );
}
