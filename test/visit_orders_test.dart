import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/basemode/plan_site_visit.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/title_screen/world.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;
  @override
  Future<String> getkey() async => keys.removeAt(0);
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
    makeWorld();
    final home = cities[1].sites.firstWhere(
      (s) => s.type == SiteType.homelessEncampment,
    );
    squads.add(Squad());
    activeSquad = squads.single;
    pool.add(
      Creature.fromId(CreatureTypeIds.politicalActivist)
        ..location = home
        ..base = home
        ..squad = activeSquad,
    );
  });

  test(
    'backing out of page two of Manhattan starts the districts at page one',
    () async {
      console = _Input(['b', ']', 'Enter', 'a', 'a', 'Enter']);
      await planSiteVisit();
      expect(activeSquad!.activity.location?.type, SiteType.departmentStore);
    },
  );

  for (final closed in [true, false]) {
    test(
      'a disabled ${closed ? "closed" : "besieged"} site leaves the list open',
      () async {
        final shopping = cities[1].districts.first.sites;
        if (closed) {
          shopping.first.closed = 3;
        } else {
          shopping.first.siege.activeSiegeType = SiegeType.police;
        }
        console = _Input(['a', 'a', 'b', 'Enter', 'Enter']);
        await planSiteVisit();
        expect(activeSquad!.activity.location, same(shopping[1]));
      },
    );
  }

  test('the intercity shortcut is disabled below the quoted fare', () async {
    vehiclePool.add(Vehicle(VehicleTypeIds.suv));
    pool.first.preferredCarId = vehiclePool.single.id;
    ledger.forceSetFunds(intercityTicketPrice - 1);
    console = _Input(['f', 'a', 'a', 'a', 'Enter']);
    await planSiteVisit();
    expect(activeSquad!.activity.type, ActivityType.visit);
    expect(activeSquad!.activity.location?.city, same(cities[1]));
  });

  test('a car and the exact fare enable planning an intercity visit', () async {
    vehiclePool.add(Vehicle(VehicleTypeIds.suv));
    pool.first.preferredCarId = vehiclePool.single.id;
    ledger.forceSetFunds(intercityTicketPrice);
    console = _Input(['f', 'a', 'a', 'a', 'Enter']);
    await planSiteVisit();
    expect(activeSquad!.activity.location?.city, same(cities.first));
    expect(ledger.funds, intercityTicketPrice);
  });
}
