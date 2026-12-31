import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/base_actions.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.events);
  final List<Object> events;

  @override
  Future<String> getkey() async {
    final event = events.removeAt(0);
    if (event is String) return event;
    final (y, x) = event as (int, int);
    handleMouseClick(y, x);
    return super.getkey();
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
    squads.add(Squad());
    activeSquad = squads.single;
    for (final name in ['Pat', 'Sam']) {
      pool.add(Creature()
        ..name = name
        ..squad = activeSquad);
    }
    vehiclePool.addAll(
      List.generate(carsPerPage + 1, (_) => Vehicle(VehicleTypeIds.pickup)),
    );
  });

  void expectRoles(int index) {
    expect(pool.first.preferredCarId, vehiclePool[index].id);
    expect(pool.first.preferredDriver, isTrue);
    expect(pool.last.preferredCarId, vehiclePool[index].id);
    expect(pool.last.preferredDriver, isFalse);
  }

  test('the letter selects a driver and the car name a passenger', () async {
    console = _Input([(10, 1), (2, 0), (10, 5), (3, 0), (24, 1)]);
    await setVehicles();
    expectRoles(0);
  });

  test('both vehicle click targets follow the next page', () async {
    console = _Input([(17, 53), (10, 1), (2, 0), (10, 5), (3, 0), (24, 1)]);
    await setVehicles();
    expectRoles(carsPerPage);
  });

  test('keyboard case still selects the role', () async {
    console = _Input(['B', '1', 'b', '2', 'Enter']);
    await setVehicles();
    expectRoles(1);
  });
}
