import 'dart:collection';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/siege.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _Record extends MapBase<Crime, int> {
  final data = {for (final crime in Crime.values) crime: 0};
  int scans = 0;
  @override
  Iterable<Crime> get keys {
    scans++;
    return data.keys;
  }

  @override
  int? operator [](Object? key) => data[key];
  @override
  void operator []=(Crime key, int value) => data[key] = value;
  @override
  void clear() => data.clear();
  @override
  int? remove(Object? key) => data.remove(key);
}

void main() {
  setUpAll(ensureGameDataLoaded);
  test(
    'a siege check reads heat once per active member and preserves its floor',
    () async {
      final previous = gameState;
      addTearDown(() => gameState = previous);
      gameState = GameState();
      final city = City('Town', 'T', '');
      cities.add(city);
      final district = city.addDistrict('Center', 'C');
      district.addSites([SiteType.policeStation, SiteType.warehouse]);
      final home = district.sites.last;
      final first = _Record();
      final second = _Record();
      final ordinary = Creature()
        ..location = home
        ..align = Alignment.liberal
        ..heat = 25
        ..wantedForCrimes = first;
      final wanted = Creature()
        ..location = home
        ..align = Alignment.liberal
        ..wantedForCrimes = second;
      wanted.wantedForCrimes[Crime.treason] = 1;
      pool.addAll([ordinary, wanted]);
      await siegeCheck();
      expect(first.scans, 1);
      expect(second.scans, 1);
      expect(ordinary.heat, 24);
      expect(wanted.heat, 10);
    },
  );
}
