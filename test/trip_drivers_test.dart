import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/basemode/base_actions.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import 'test_support.dart';

class _Input extends Console {
  final keys = [' ', '1', 'A', '2', 'Enter', ' '];
  @override
  Future<String> getkey() async => keys.removeAt(0);
}

void main() {
  setUpAll(ensureGameDataLoaded);

  test('changing drivers between trips leaves one driver per car', () async {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    console = _Input();
    gameState = GameState();
    final city = City('Home', 'H', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.homelessEncampment,
      SiteType.warehouse,
    ]);
    final team = Squad();
    squads.add(team);
    activeSquad = team;
    final car = Vehicle(VehicleTypeIds.suv)..location = sites.first;
    vehiclePool.add(car);
    for (var i = 0; i < 2; i++) {
      pool.add(
        Creature()
          ..squad = team
          ..base = sites.first
          ..location = sites.first,
      );
    }

    Future<void> visit(Site site) async {
      for (final member in pool) {
        member.carId = null; // Start-of-day reset in advanceDay.
      }
      team.activity = Activity(ActivityType.visit, idString: site.idString);
      await advanceSquads();
    }

    pool.first
      ..preferredCarId = car.id
      ..preferredDriver = true;
    await visit(sites.last);
    expect(pool.first.isDriver, isTrue);
    final previousXP = pool.first.skillXP(Skill.driving);

    // Remove the previous driver's preference, designate the other member.
    await setVehicles();
    expect(pool.first.preferredCarId, isNull);
    expect(pool.last.preferredDriver, isTrue);
    await visit(sites.first);
    expect(pool.first.car, same(car));
    expect(pool.first.isDriver, isFalse);
    expect(pool.last.isDriver, isTrue);
    expect(pool.first.skillXP(Skill.driving), previousXP);
    expect(pool.last.skillXP(Skill.driving), greaterThan(0));
  });
}
