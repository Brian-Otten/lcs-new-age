import 'package:flutter_test/flutter_test.dart';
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
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import 'test_support.dart';

class _Input extends Console {
  @override
  Future<String> getkey() async => 'c';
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
    gameState = GameState()..mode = GameMode.site;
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
    // Keep an unrelated member alive so the campaign continues after the loss.
    pool.add(Creature()..align = Alignment.liberal);
    encounter.add(Creature()..align = Alignment.conservative);
  });

  Creature fallen() {
    final member = Creature()
      ..squad = activeSquad
      ..location = sites.first
      ..align = Alignment.liberal;
    pool.add(member);
    member.die();
    return member;
  }

  test('foot chase defeat can remove every fallen squad member once', () async {
    final first = fallen();
    final second = fallen();
    final result = await footChaseSequence(showStandardText: false);
    expect(result, ChaseOutcome.death);
    expect(squad, isEmpty);
    expect(first.squad, isNull);
    expect(second.squad, isNull);
    expect(first.location, isNull);
    expect(second.location, isNull);
    expect(stats.martyrs, 2);
    expect(mode, GameMode.base);
  });

  test(
    'car chase defeat loses the car without counting its occupants again',
    () async {
      final car = Vehicle(VehicleTypeIds.sportsCar);
      vehiclePool.add(car);
      final driver = fallen()
        ..carId = car.id
        ..isDriver = true;
      final result = await carChaseSequence();
      expect(result, ChaseOutcome.death);
      expect(vehiclePool, isEmpty);
      expect(squad, isEmpty);
      expect(driver.squad, isNull);
      expect(driver.location, isNull);
      expect(stats.martyrs, 1);
      expect(mode, GameMode.base);
    },
  );
}
