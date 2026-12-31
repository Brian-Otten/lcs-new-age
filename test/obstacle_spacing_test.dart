import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/sitemode/chase_sequence.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import 'test_support.dart';

class _Input extends Console {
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
    console = _Input();
    chase = chaseSequence = ChaseSequence(Site(SiteType.bank));
  });

  Vehicle pursue(int distance, {bool hasDriver = true}) {
    final car = Vehicle(VehicleTypeIds.policeCar);
    chase.enemycar.add(car);
    chase.enemyCarDistance[car] = distance;
    if (hasDriver) {
      encounter.add(
        Creature()
          ..carId = car.id
          ..isDriver = true
          ..rawSkill[Skill.driving] = 20,
      );
    }
    return car;
  }

  test('a lone pursuer drops back three units at an obstacle', () async {
    final car = pursue(10);
    await dodgedrive();
    expect(chase.enemyCarDistance, {car: 13});
  });

  test('each pursuing car loses distance once per obstacle', () async {
    final first = pursue(10);
    final second = pursue(20);
    final third = pursue(30);
    await dodgedrive();
    expect(chase.enemyCarDistance, {first: 13, second: 23, third: 33});
  });

  test('a crash leaves the surviving cars with their own distances', () async {
    final first = pursue(10);
    pursue(20, hasDriver: false);
    final last = pursue(30);
    await dodgedrive();
    expect(chase.enemyCarDistance, {first: 13, last: 33});
  });
}
