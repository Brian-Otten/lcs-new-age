import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/siege.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _CountingSite extends Site {
  _CountingSite(super.type, [super.city, super.district]);
  int reads = 0;
  @override
  String get idString {
    reads++;
    return super.idString;
  }
}

class _AutoConsole extends Console {
  @override
  Future<String> getkey() async => 'x';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late _CountingSite home;
  late Site other;

  setUp(() {
    final old = console;
    addTearDown(() => console = old);
    console = _AutoConsole();
    gameState = GameState();
    final city = City('Test', 'T', '');
    cities.add(city);
    final district = city.addDistrict('A', 'A');
    district.addSites([SiteType.policeStation, SiteType.homelessEncampment]);
    other = district.sites.last;
    home = _CountingSite(SiteType.warehouse, city, district);
    district.sites.add(home);
  });

  test(
    'each safehouse reuses its roster and refreshes it the next day',
    () async {
      final member = Creature()
        ..align = Alignment.liberal
        ..location = home
        ..heat = 25
        ..offendedCIA = 2
        ..offendedCorps = 3;
      pool.add(member);
      for (var i = 0; i < 30; i++) {
        pool.add(Creature()..location = other);
      }
      home.reads = 0;
      await siegeCheck();
      expect(home.reads, 1);
      expect(member.heat, 24);
      expect(home.extraHeatFromCIA, 1);
      expect(home.extraHeatFromCorps, 1);
      expect(other.extraHeatFromCorps, 0);

      member.location = other;
      await siegeCheck();
      expect(home.extraHeatFromCorps, 0);
      expect(other.extraHeatFromCorps, 1);
    },
  );

  test(
    'a body removed in a raid no longer contributes to later heat',
    () async {
      final deceased = Creature()
        ..location = home
        ..alive = false
        ..offendedCorps = 10
        ..offendedCIA = 10;
      pool.add(deceased);
      home.siege.timeUntilCops = 1;
      await siegeCheck();
      expect(pool, isEmpty);
      expect(home.extraHeatFromCorps, 0);
      expect(home.extraHeatFromCIA, 0);
    },
  );
}
