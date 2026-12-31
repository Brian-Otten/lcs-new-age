import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/chase_sequence.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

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
    final oldChase = chaseSequence;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      chaseSequence?.chaseAnimation.stop();
      chaseSequence = oldChase;
    });
    gameState = GameState()..mode = GameMode.carChase;
    console = _Input();
    final city = City('Washington', 'DC', '');
    cities.add(city);
    city.addDistrict('Downtown', '').addSites([
      SiteType.whiteHouse,
      SiteType.ceoHouse,
    ]);
    chaseSequence = ChaseSequence(city);
    squads.add(Squad());
    activeSquad = squads.single;
    reseedRNG(seed: 55);
  });

  Vehicle squadCar() {
    final car = Vehicle(VehicleTypeIds.sportsCar);
    vehiclePool.add(car);
    chaseSequence!.friendcar.add(car);
    return car;
  }

  Creature occupant(Vehicle car) => Creature()
    ..squad = activeSquad
    ..align = Alignment.liberal
    ..carId = car.id
    ..location = sites.first;

  test('a dead driver is removed without a second death on impact', () async {
    final car = squadCar();
    final driver = occupant(car)
      ..isDriver = true
      ..die();
    await crashfriendlycar(car);
    expect(stats.martyrs, 1);
    expect(squad, isEmpty);
    expect(driver.squad, isNull);
    expect(driver.car, isNull);
    expect(driver.location, isNull);
  });

  test('a passenger killed on impact still counts as a casualty', () async {
    final car = squadCar();
    final passenger = occupant(car)..blood = 1;
    await crashfriendlycar(car);
    expect(passenger.alive, isFalse);
    expect(stats.martyrs, 1);
    expect(passenger.squad, isNull);
    expect(passenger.location, isNull);
  });

  for (final alreadyDead in [true, false]) {
    test(
      'a hauled member is counted once (already dead: $alreadyDead)',
      () async {
        final car = squadCar();
        final carrier = occupant(car)..rawAttributes[Attribute.strength] = 100;
        final hauled = Creature()
          ..align = Alignment.liberal
          ..location = sites.first;
        if (alreadyDead) hauled.die();
        carrier.prisoner = hauled;

        await crashfriendlycar(car);

        expect(carrier.alive, isTrue);
        expect(carrier.prisoner, isNull);
        expect(hauled.alive, isFalse);
        expect(hauled.location, isNull);
        expect(stats.martyrs, 1);
      },
    );
  }
}
