import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/sitemode/chase_sequence.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import 'test_support.dart';

class _Member extends Fake implements Creature {
  _Member(this.number);
  final int number;
  int reads = 0;
  @override
  int get id {
    reads++;
    return number;
  }
}

class _Squad extends Squad {
  int reads = 0;
  @override
  int get id {
    reads++;
    return super.id;
  }
}

class _Car extends Vehicle {
  _Car() : super(VehicleTypeIds.bug);
  int reads = 0;
  @override
  int get id {
    reads++;
    return super.id;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final prior = gameState;
    final previousChase = chaseSequence;
    gameState = GameState();
    chaseSequence = null;
    addTearDown(() {
      chaseSequence?.chaseAnimation.stop();
      gameState = prior;
      chaseSequence = previousChase;
    });
  });

  test('unassigned people skip roster, squad and vehicle lookups', () {
    final people = List.generate(75, _Member.new);
    final groups = List.generate(12, (_) => _Squad());
    final cars = List.generate(20, (_) => _Car());
    pool.addAll(people);
    squads.addAll(groups);
    vehiclePool.addAll(cars);
    final p = Creature();
    for (var i = 0; i < 75; i++) {
      expect(p.boss, isNull);
      expect(p.squad, isNull);
      expect(p.car, isNull);
      expect(p.preferredCar, isNull);
    }
    expect(people.map((p) => p.reads), everyElement(0));
    expect(groups.map((s) => s.reads), everyElement(0));
    expect(cars.map((v) => v.reads), everyElement(0));
  });

  test('assignment changes and removals are visible immediately', () {
    final boss = Creature();
    final member = Creature();
    final group = Squad();
    pool.addAll([boss, member]);
    squads.add(group);
    member.boss = boss;
    member.squad = group;
    expect(member.boss, same(boss));
    expect(member.squad, same(group));
    member.squad = null;
    expect(group.members, isEmpty);
    pool.remove(boss);
    expect(member.boss, isNull);
    expect(member.squad, isNull);
  });

  test('both vehicle roles prefer the fleet and then search the chase', () {
    final city = City('Washington', 'DC', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([SiteType.warehouse]);
    final chase = chaseSequence = ChaseSequence(sites.single);
    final vehicle = Vehicle(VehicleTypeIds.suv);
    final other = Vehicle(VehicleTypeIds.policeCar, id: vehicle.id);
    vehiclePool.add(vehicle);
    chase.enemycar.add(other);
    final passenger = Creature()
      ..carId = vehicle.id
      ..preferredCarId = vehicle.id;
    expect(passenger.car, same(vehicle));
    expect(passenger.preferredCar, same(vehicle));
    vehiclePool.remove(vehicle);
    expect(passenger.car, same(other));
    expect(passenger.preferredCar, same(other));
    chase.enemycar.clear();
    expect(passenger.car, isNull);
    expect(passenger.preferredCar, isNull);
  });
}
