import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/daily/hostages/ransom.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';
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
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    console = _Input();
    gameState = GameState();
    final first = City('Home', 'H', '');
    final second = City('Away', 'A', '');
    cities.addAll([first, second]);
    first.addDistrict('Central', '').addSites([SiteType.homelessEncampment]);
    first.addDistrict('Outskirts', '', outOfTown: true).addSites([
      SiteType.warehouse,
      SiteType.policeStation,
    ]);
    second.addDistrict('Downtown', '').addSites([SiteType.warehouse]);
    vehiclePool.add(Vehicle(VehicleTypeIds.suv)..location = sites.first);
  });

  Creature orderTrip(Site destination) {
    final team = Squad()
      ..activity = Activity(ActivityType.visit, idString: destination.idString);
    squads.add(team);
    final driver = Creature()
      ..squad = team
      ..align = Alignment.liberal
      ..base = sites.first
      ..location = sites.first
      ..preferredDriver = true
      ..preferredCarId = vehiclePool.single.id;
    pool.add(driver);
    return driver;
  }

  for (final destination in [null, 'Site999']) {
    test(
      'an unavailable destination ($destination) skips only that visit',
      () async {
        final missing = orderTrip(sites.last);
        squads.first.activity.idString = destination;
        final individual = Activity(ActivityType.study, skill: Skill.driving);
        missing.activity = individual;
        final next = orderTrip(sites.last);
        ledger.forceSetFunds(100);

        await advanceSquads();

        expect(squads.first.activity.type, ActivityType.none);
        expect(missing.activity, same(individual));
        expect(missing.site, same(sites.first));
        expect(missing.car, isNull);
        expect(missing.skillXP(Skill.driving), 0);
        expect(next.site, same(sites.last));
        expect(next.car, same(vehiclePool.single));
        expect(ledger.expense[Expense.travel], 100);
        expect(ledger.funds, 0);
      },
    );
  }

  for (final obstacle in ['closure', 'siege', 'unpaid fare', 'missing car']) {
    test('a cancelled trip preserves individual orders after $obstacle', () async {
      final destination = sites.last;
      final driver = orderTrip(destination);
      final task = Activity(ActivityType.study, skill: Skill.driving);
      driver.activity = task;
      ledger.forceSetFunds(100);
      switch (obstacle) {
        case 'closure':
          destination.closed = 1;
        case 'siege':
          destination.siege.activeSiegeType = SiegeType.police;
        case 'unpaid fare':
          ledger.forceSetFunds(99);
        case 'missing car':
          vehiclePool.clear();
      }

      await advanceSquads();

      expect(squads.single.activity.type, ActivityType.none);
      expect(driver.activity, same(task));
      expect(driver.site, same(sites.first));
      expect(ledger.expense[Expense.travel], 0);
    });
  }

  test('a completed visit still overrides individual orders', () async {
    final driver = orderTrip(sites.last);
    driver.activity = Activity(ActivityType.study, skill: Skill.driving);
    ledger.forceSetFunds(100);
    await advanceSquads();
    expect(driver.site, same(sites.last));
    expect(driver.activity.type, ActivityType.visit);
  });

  test(
    'a pre-trip arrest leaves the fare and car for the next squad',
    () async {
      final arrested = orderTrip(sites.last);
      final next = orderTrip(sites.last);
      ledger.forceSetFunds(100);

      await handleRansomArrest(arrested, 0);
      expect(squads.first.members, isEmpty);
      await advanceSquads();

      expect(arrested.site?.type, SiteType.policeStation);
      expect(arrested.car, isNull);
      expect(next.site, same(sites.last));
      expect(next.car, same(vehiclePool.single));
      expect(ledger.expense[Expense.travel], 100);
      expect(ledger.funds, 0);
    },
  );

  test(
    'an unaffordable visit grants no experience and leaves the car available',
    () async {
      final failed = orderTrip(sites.last);
      final local = orderTrip(sites[1]);
      ledger.forceSetFunds(99);

      await advanceSquads();

      expect(failed.car, isNull);
      expect(failed.skillXP(Skill.driving), 0);
      expect(failed.site, same(sites.first));
      expect(local.site, same(sites[1]));
      expect(local.car, same(vehiclePool.single));
      expect(ledger.funds, 99);
      expect(ledger.expense[Expense.travel], 0);
    },
  );

  test('a squad missing its car does not spend the quoted fare', () async {
    final stranded = orderTrip(sites.last);
    ledger.forceSetFunds(100);
    vehiclePool.clear();

    await advanceSquads();

    expect(stranded.site, same(sites.first));
    expect(ledger.funds, 100);
    expect(ledger.expense[Expense.travel], 0);
  });

  test(
    'a paid trip still reserves the vehicle and charges only once',
    () async {
      final paid = orderTrip(sites.last);
      final waiting = orderTrip(sites[1]);
      ledger.forceSetFunds(100);

      await advanceSquads();

      expect(paid.site, same(sites.last));
      expect(paid.car, same(vehiclePool.single));
      expect(waiting.site, same(sites.first));
      expect(waiting.car, isNull);
      expect(ledger.funds, 0);
      expect(ledger.expense[Expense.travel], 100);
    },
  );
}
