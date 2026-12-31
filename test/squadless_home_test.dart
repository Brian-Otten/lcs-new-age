import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  late Site camp;
  late Site base;
  late Creature member;
  setUp(() {
    gameState = GameState();
    for (final name in ['North', 'South']) {
      final city = City(name, name, '');
      cities.add(city);
      city.addDistrict('A', 'A').addSites([
        SiteType.homelessEncampment,
        SiteType.warehouse,
      ]);
    }
    camp = cities.last.sites.first;
    base = cities.last.sites.last;
    member = Creature()..align = Alignment.liberal;
    pool.add(member);
  });

  test('a member missing both location and base gets the first camp', () {
    moveSquadlessToBases();
    expect(member.base, same(sites.first));
    expect(member.location, same(sites.first));
  });

  test('a besieged base supplies the city when location is missing', () {
    member.base = base;
    base.siege.activeSiegeType = SiegeType.police;
    moveSquadlessToBases();
    expect(member.base, same(camp));
    expect(member.location, same(camp));
  });

  test('a member inside a siege stays put', () {
    member.base = base;
    member.location = base;
    base.siege.activeSiegeType = SiegeType.police;
    moveSquadlessToBases();
    expect(member.location, same(base));
    expect(member.base, same(base));
  });

  test('members away from the squad remain away', () {
    member.vacationDaysLeft = 1;
    moveSquadlessToBases();
    expect(member.location, isNull);
    expect(member.base, isNull);
  });
}
