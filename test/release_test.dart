import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/body.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/haul_kidnap.dart';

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
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState()..mode = GameMode.site;
    console = _Input();
    squads.add(Squad());
    activeSquad = squads.single;
  });

  test('a dead carrier releases a living hostage exactly once', () async {
    final hostage = Creature();
    final carrier = Creature()
      ..squad = activeSquad
      ..alive = false
      ..prisoner = hostage;
    await squadHaulImmobileAllies(false);
    await squadHaulImmobileAllies(false);
    expect(carrier.prisoner, isNull);
    expect(encounter, [hostage]);
    expect(hostage.align, Alignment.conservative);
  });

  test(
    'a rescuer picks up an immobilized member without the escaped hostage',
    () async {
      final hostage = Creature();
      final carrier = Creature()
        ..squad = activeSquad
        ..prisoner = hostage;
      (carrier.body as HumanoidBody).lowerSpine = InjuryState.untreated;
      final rescuer = Creature()..squad = activeSquad;
      await squadHaulImmobileAllies(false);
      expect(rescuer.prisoner, carrier);
      expect(carrier.prisoner, isNull);
      expect(encounter, [hostage]);
    },
  );

  test('a mobile carrier keeps their hostage', () async {
    final hostage = Creature();
    final carrier = Creature()
      ..squad = activeSquad
      ..prisoner = hostage;
    await squadHaulImmobileAllies(false);
    expect(carrier.prisoner, hostage);
    expect(encounter, isEmpty);
  });
}
