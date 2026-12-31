import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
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

  test('one news entry per pursuing car lost at an obstacle', () async {
    sitestory = NewsStory();
    chase.enemycar.addAll([
      Vehicle(VehicleTypeIds.policeCar),
      Vehicle(VehicleTypeIds.policeCar),
    ]);
    // Driverless cars always fail the dodge check.
    expect(await dodgedrive(), isFalse);
    expect(chase.enemycar, isEmpty);
    expect(sitestory!.drama, [Drama.carCrash, Drama.carCrash]);
  });

  test('one news entry when the squad car crashes at an obstacle', () async {
    sitestory = NewsStory();
    chase.friendcar.add(Vehicle(VehicleTypeIds.sportsCar));
    expect(await dodgedrive(), isTrue);
    expect(sitestory!.drama, [Drama.carCrash]);
  });

  test('a pursuing car can crash without an active news story', () async {
    sitestory = null;
    chase.enemycar.add(Vehicle(VehicleTypeIds.policeCar));
    expect(await dodgedrive(), isFalse);
    expect(chase.enemycar, isEmpty);
  });
}
