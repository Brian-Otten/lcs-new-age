import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/base_actions.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/utils/colors.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import 'test_support.dart';

class _Member extends Fake implements Creature {
  int reads = 0;
  @override
  bool get alive => true;

  @override
  int? get preferredCarId {
    reads++;
    return null;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final previous = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = previous;
      console = oldConsole;
    });
    gameState = GameState();
    console = Console();
    squads.add(Squad());
    activeSquad = squads.single;
    vehiclePool.addAll(
      List.generate(19, (_) => Vehicle(VehicleTypeIds.pickup)),
    );
  });

  test('drawing a full page reads each preference once', () {
    final driver = _Member();
    activeSquad!.members.add(driver);
    final other = _Member();
    pool.addAll([driver, other]);
    printCars(0);
    expect(driver.reads, 1);
    expect(other.reads, 1);
  });

  test('the four colors and the second page keep their meanings', () {
    for (final index in [0, 1, 18]) {
      pool.add(
        Creature()
          ..squad = activeSquad
          ..preferredCarId = vehiclePool[index].id,
      );
    }
    for (final index in [1, 2]) {
      pool.add(Creature()..preferredCarId = vehiclePool[index].id);
    }
    printCars(0);
    expect(console.buffer[10][2].foreground, lightGreen);
    expect(console.buffer[10][28].foreground, red);
    expect(console.buffer[10][54].foreground, yellow);
    expect(console.buffer[11][2].foreground, lightGray);
    printCars(1);
    expect(console.buffer[10][2].foreground, lightGreen);
  });
}
