import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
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
  List<Creature>? firstDrivers;
  int presses = 0;
  @override
  Future<String> getkey() async {
    if (++presses > 8) fail('Did not reach the driving choices');
    if (buffer[12].map((cell) => cell.glyph).join().contains('Drive hard')) {
      firstDrivers ??= squad.where((p) => p.isDriver).toList();
      return 'p';
    }
    return ' ';
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late _Input input;
  late ChaseSequence chase;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    final oldChase = chaseSequence;
    addTearDown(() {
      chaseSequence?.chaseAnimation.stop();
      chaseSequence = oldChase;
      gameState = oldState;
      console = oldConsole;
      reseedRNG();
    });
    gameState = GameState()..mode = GameMode.site;
    input = _Input();
    console = input;
    reseedRNG(seed: 47);
    final city = City('Washington', 'DC', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.warehouse,
      SiteType.policeStation,
    ]);
    squads.add(Squad());
    activeSquad = squads.single;
    chase = chaseSequence = ChaseSequence(sites.first)..canpullover = true;
    final police = Vehicle(VehicleTypeIds.policeCar);
    chase.enemycar.add(police);
    chase.enemyCarDistance[police] = 15;
    encounter.add(
      Creature()
        ..typeId = CreatureTypeIds.cop
        ..align = Alignment.conservative
        ..carId = police.id
        ..isDriver = true,
    );
  });

  Vehicle addCar() {
    final car = Vehicle(VehicleTypeIds.sportsCar);
    vehiclePool.add(car);
    return car;
  }

  Creature rider(Vehicle car, {bool driving = false, int skill = 0}) =>
      Creature()
        ..align = Alignment.liberal
        ..squad = activeSquad
        ..carId = car.id
        ..isDriver = driving
        ..rawSkill[Skill.driving] = skill;

  test(
    'a lone passenger takes the wheel before the first chase action',
    () async {
      final passenger = rider(addCar());
      expect(await carChaseSequence(), ChaseOutcome.capture);
      expect(input.firstDrivers, [passenger]);
    },
  );

  test(
    'replace a missing driver without swapping another car’s driver',
    () async {
      final first = addCar();
      final second = addCar();
      final designated = rider(first, driving: true);
      rider(first, skill: 15);
      rider(second);
      final replacement = rider(second, skill: 15);
      expect(await carChaseSequence(), ChaseOutcome.capture);
      expect(input.firstDrivers, [designated, replacement]);
    },
  );

  test('without pursuit a departure does not assign a new driver', () async {
    final passenger = rider(addCar());
    encounter.clear();
    expect(await carChaseSequence(), ChaseOutcome.victory);
    expect(passenger.isDriver, isFalse);
    expect(input.presses, 0);
  });
}
