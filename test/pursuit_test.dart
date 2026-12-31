import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/sitemode/chase_sequence.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import 'test_support.dart';

class _ChaseConsole extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late ChaseSequence chase;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    final oldChase = chaseSequence;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      chaseSequence = oldChase;
    });
    gameState = GameState();
    console = _ChaseConsole();
    chase = chaseSequence = ChaseSequence(Site(SiteType.homelessEncampment));
  });

  Vehicle addPursuer(int distance) {
    final car = Vehicle(VehicleTypeIds.policeCar);
    chase.enemycar.add(car);
    chase.enemyCarDistance[car] = distance;
    encounter.add(
      Creature()
        ..carId = car.id
        ..isDriver = true,
    );
    return car;
  }

  test(
    'losing a car drops its driver, passengers and combat distance',
    () async {
      final lost = addPursuer(62);
      encounter.add(Creature()..carId = lost.id);
      final remaining = addPursuer(14);

      await enemyCarUpdate();

      expect(chase.enemycar, [remaining]);
      expect(encounter.single.carId, remaining.id);
      expect(chase.enemyCarDistance, {remaining: 14});
    },
  );

  test('an injured driver pulling over also leaves targeting range', () async {
    addPursuer(4);
    encounter.single.blood = 1;
    await enemyCarUpdate();
    expect(chase.enemycar, isEmpty);
    expect(encounter, isEmpty);
    expect(chase.enemyCarDistance, isEmpty);
  });

  test(
    'continuing on foot clears car tracking even if no enemies remain',
    () async {
      squads.add(Squad());
      activeSquad = squads.single;
      mode = GameMode.carChase;
      addPursuer(10);
      encounter.clear();

      expect(await footChaseSequence(), ChaseOutcome.victory);
      expect(chase.enemycar, isEmpty);
      expect(chase.enemyCarDistance, isEmpty);
      expect(chase.chaseAnimation.halting, isTrue);
      expect(mode, GameMode.base);
    },
  );
}
