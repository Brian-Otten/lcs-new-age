import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/body.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import 'test_support.dart';

class _Input extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Vehicle car;
  late Squad team;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    console = _Input();
    gameState = GameState();
    final city = City('City', 'City', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.homelessEncampment,
      SiteType.warehouse,
    ]);
    car = Vehicle(VehicleTypeIds.suv)..location = sites.first;
    vehiclePool.add(car);
    team = Squad()
      ..activity = Activity(ActivityType.visit, idString: sites.last.idString);
    squads.add(team);
  });

  Creature member({bool driver = false, bool injured = false}) {
    final p = Creature()
      ..squad = team
      ..location = sites.first
      ..base = sites.first
      ..preferredCarId = car.id
      ..preferredDriver = driver;
    if (injured) {
      p.rawSkill[Skill.driving] = 15;
      (p.body as HumanoidBody).neck = InjuryState.treated;
      expect(p.body.fullParalysis, isTrue);
    }
    pool.add(p);
    return p;
  }

  test(
    'an incapacitated driver stays a passenger during automatic selection',
    () async {
      final injured = member(driver: true, injured: true);
      final replacement = member();
      await advanceSquads();

      expect(injured.car, same(car));
      expect(injured.isDriver, isFalse);
      expect(replacement.isDriver, isTrue);
      expect(replacement.skillXP(Skill.driving), 10);
    },
  );

  test(
    'an unassigned teammate can drive for an incapacitated passenger',
    () async {
      final injured = member(injured: true);
      final replacement = member()..preferredCarId = null;
      await advanceSquads();

      expect(injured.car, same(car));
      expect(injured.isDriver, isFalse);
      expect(replacement.car, same(car));
      expect(replacement.isDriver, isTrue);
    },
  );

  test('a car with no driver stays available for the next squad', () async {
    final injured = member(driver: true, injured: true)..isDriver = true;
    team = Squad()
      ..activity = Activity(ActivityType.visit, idString: sites.last.idString);
    squads.add(team);
    final other = member(driver: true);
    await advanceSquads();

    expect(injured.car, isNull);
    expect(injured.isDriver, isFalse);
    expect(other.car, same(car));
    expect(other.isDriver, isTrue);
  });

  test(
    'multiple eligible drivers still favor the first best skill roll',
    () async {
      final other = member(driver: true);
      final best = member(driver: true)..rawSkill[Skill.driving] = 4;
      final tied = member(driver: true)..rawSkill[Skill.driving] = 4;
      await advanceSquads();
      expect(other.isDriver, isFalse);
      expect(best.isDriver, isTrue);
      expect(tied.isDriver, isFalse);
    },
  );

  test(
    'a valid designated driver takes precedence over a skilled passenger',
    () async {
      final driver = member(driver: true);
      final passenger = member()..rawSkill[Skill.driving] = 15;
      await advanceSquads();
      expect(driver.isDriver, isTrue);
      expect(passenger.isDriver, isFalse);
    },
  );
}
