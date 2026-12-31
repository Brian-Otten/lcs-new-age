import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _Input extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Site station;
  late Site camp;
  late Site warehouse;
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
      SiteType.policeStation,
      SiteType.homelessEncampment,
      SiteType.warehouse,
    ]);
    station = sites.first;
    camp = sites[1];
    warehouse = sites.last;
    squads.add(Squad());
  });

  Creature resident(Site home) {
    final p = Creature()
      ..align = Alignment.liberal
      ..location = home
      ..base = home;
    pool.add(p);
    return p;
  }

  test('a camp sweep takes all announced arrestees into custody', () async {
    final clean = resident(camp)
      ..squad = squads.single
      ..activity = Activity(ActivityType.clinic);
    final wanted = resident(camp)..wantedForCrimes[Crime.theft] = 1;
    final elsewhere = resident(warehouse);
    camp.siege.activeSiegeType = SiegeType.police;

    await giveUp(camp);

    expect(clean.location, same(station));
    expect(clean.isCriminal, isFalse);
    expect(clean.squad, isNull);
    expect(clean.activity.type, ActivityType.none);
    expect(wanted.location, same(station));
    expect(elsewhere.location, same(warehouse));
  });

  test('police at a warehouse still arrest only wanted residents', () async {
    final clean = resident(warehouse)..squad = squads.single;
    final wanted = resident(warehouse)..wantedForCrimes[Crime.theft] = 1;
    warehouse.siege.activeSiegeType = SiegeType.police;

    await giveUp(warehouse);

    expect(clean.location, same(warehouse));
    expect(clean.squad, same(squads.single));
    expect(wanted.location, same(station));
  });
}
