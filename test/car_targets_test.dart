import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/activities/car_theft.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.events);
  final List<Object> events;

  @override
  Future<String> getkey() async {
    final event = events.removeAt(0);
    if (event case (int y, int x)) {
      handleMouseClick(y, x);
      return checkkey();
    }
    return event as String;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState();
  });

  for (final x in [0, 6]) {
    test('clicking a vehicle at column $x selects that type', () async {
      final thief = Creature()
        ..activity = Activity(ActivityType.stealCars)
        ..rawSkill[Skill.streetSmarts] = 50;
      final scene = CarTheftScene(thief);
      // Select vehicle, look around, find it and leave before approaching.
      console = _Input([(2, x), 'Enter', 'Enter', 'Enter']);
      await scene.play();
      expect(thief.activity.type, ActivityType.stealCars);
      final first = vehicleTypes.values.firstWhere((v) => v.difficultyToFind < 10);
      expect(scene.cartype, same(first));
      expect(vehiclePool, isEmpty);
    });
  }

  test('backing out of the list still cancels the order', () async {
    final thief = Creature()..activity = Activity(ActivityType.stealCars);
    console = _Input(['Enter']);
    await CarTheftScene(thief).play();
    expect(thief.activity.type, ActivityType.none);
    expect(vehiclePool, isEmpty);
  });
}
