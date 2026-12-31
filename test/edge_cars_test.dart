import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/sitemode/chase_sequence.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  Future<void> drawAtDistances(List<int> distances) async {
    final oldConsole = console;
    final oldState = gameState;
    addTearDown(() {
      console = oldConsole;
      gameState = oldState;
    });
    gameState = GameState();
    console = Console();
    final chase = ChaseSequence(Site(SiteType.homelessEncampment));
    for (final distance in distances) {
      final car = Vehicle(VehicleTypeIds.policeCar);
      chase.enemycar.add(car);
      chase.enemyCarDistance[car] = distance;
    }
    // animate draws the first frame synchronously before its first delay.
    final frame = chase.chaseAnimation.animate();
    chase.chaseAnimation.stop();
    await frame;
  }

  test('a second car at the left edge slips out of view', () async {
    await drawAtDistances([60, 60, 20]);
    expect(console.buffer[23][0].glyph, 'o');
    expect(console.buffer[23][40].glyph, 'o');
    expect(console.buffer[23][60].glyph, 'o');
  });

  test(
    'overlapping cars still use the column to their left when visible',
    () async {
      await drawAtDistances([59, 59]);
      expect(console.buffer[23][0].glyph, 'o');
      expect(console.buffer[23][1].glyph, 'o');
    },
  );
}
