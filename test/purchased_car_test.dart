import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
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
  _Input(this.keys);
  final List<String> keys;
  @override
  Future<String> getkey() async => keys.removeAt(0);
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Site home;
  late Creature buyer;
  late int price;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState();
    final city = City('City', 'City', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.warehouse,
      SiteType.policeStation,
      SiteType.homelessEncampment,
      SiteType.carDealership,
    ]);
    home = sites.first;
    final team = Squad()
      ..activity = Activity(ActivityType.visit, idString: sites.last.idString);
    squads.add(team);
    buyer = Creature()
      ..align = Alignment.liberal
      ..base = home
      ..location = home
      ..squad = team;
    pool.add(buyer);
    price = vehicleTypes.values
        .firstWhere((v) => v.availableAtDealership)
        .price;
    ledger.forceSetFunds(price);
  });

  test("a new car is at the buyer's base before its first trip", () async {
    console = _Input([' ', 'g', 'a', 'a', 'Enter', ' ']);
    await advanceSquads();
    expect(ledger.funds, 0);
    expect(ledger.expense[Expense.cars], price);
    expect(buyer.location, same(home));
    final bought = vehiclePool.single;
    expect(buyer.preferredCar, same(bought));
    expect(bought.location, same(home));

    final other = Vehicle(VehicleTypeIds.suv)..location = sites[2];
    vehiclePool.add(other);
    home.siege.activeSiegeType = SiegeType.police;
    await giveUp(home);
    expect(vehiclePool, [other]);
  });

  test(
    'canceling the color selection does not deliver or charge for a car',
    () async {
      console = _Input([' ', 'g', 'a', 'Enter', 'Enter']);
      await advanceSquads();
      expect(vehiclePool, isEmpty);
      expect(buyer.preferredCar, isNull);
      expect(ledger.funds, price);
      expect(ledger.expense[Expense.cars], 0);
    },
  );
}
