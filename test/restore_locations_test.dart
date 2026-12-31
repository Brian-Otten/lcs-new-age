import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  late Map<String, dynamic> saved;

  setUp(() {
    final previous = gameState;
    addTearDown(() {
      gameState = previous;
      reseedRNG();
    });
    gameState = GameState();
    final city = City('Home', 'H', '', area: 17);
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.warehouse,
      SiteType.bank,
      SiteType.apartment,
    ]);
    sites.first.name = 'A renamed warehouse';
    saved = jsonDecode(jsonEncode(city));
    gameState = GameState()
      ..nextCityId = 50
      ..nextDistrictId = 60
      ..nextSiteId = 70;
  });

  Object counters() =>
      (gameState.nextCityId, gameState.nextDistrictId, gameState.nextSiteId);

  test(
    'reading a city leaves live counters and the next random roll alone',
    () {
      final before = counters();
      reseedRNG(seed: 851);
      final expectedRoll = nextRngSeed;
      reseedRNG(seed: 851);
      final restored = City.fromJson(saved);
      expect(jsonDecode(jsonEncode(restored)), equals(saved));
      expect(counters(), before);
      expect(nextRngSeed, expectedRoll);
    },
  );

  test('a broken last site cannot consume IDs in the current game', () {
    final before = counters();
    final districts = saved['districts'] as List<dynamic>;
    final district = districts.first as Map<String, dynamic>;
    final sites = district['sites'] as List<dynamic>;
    (sites.last as Map<String, dynamic>)['mapseed'] = null;
    expect(() => City.fromJson(saved), throwsA(isA<TypeError>()));
    expect(counters(), before);
  });

  test('a missing legacy area defaults to the saved city ID', () {
    saved.remove('area');
    final restored = City.fromJson(saved);
    expect(restored.area, restored.id);
    final next = City('Other', 'O', '');
    cities.add(next);
    next.addDistrict('New', '').addSites([SiteType.warehouse]);
    expect(next.area, 50);
    expect(next.districts.single.id, 60);
    expect(next.sites.single.id, 70);
  });
}
