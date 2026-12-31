import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/shopsnstuff.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import 'test_support.dart';

class _CountingVehicle extends Vehicle {
  _CountingVehicle() : super(VehicleTypeIds.bug);
  int reads = 0;
  @override
  int get id {
    reads++;
    return super.id;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  test('the dealership resolves the current car in one pass', () {
    gameState = GameState();
    final fleet = List.generate(20, (_) => _CountingVehicle());
    vehiclePool.addAll(fleet);
    final buyer = Creature()
      ..preferredCarId = fleet.first.id
      ..carId = fleet.last.id;
    for (final car in fleet) {
      car.reads = 0;
    }

    expect(dealershipCarForSale(buyer), same(fleet.last));
    expect(fleet.map((v) => v.reads), everyElement(1));
    vehiclePool.removeLast();
    expect(dealershipCarForSale(buyer), isNull);
  });

  test('an unassigned buyer skips the fleet even with a preferred car', () {
    gameState = GameState();
    final car = _CountingVehicle();
    vehiclePool.add(car);
    final buyer = Creature()..preferredCarId = car.id;
    car.reads = 0;

    expect(dealershipCarForSale(buyer), isNull);
    expect(car.reads, 0);
  });
}
