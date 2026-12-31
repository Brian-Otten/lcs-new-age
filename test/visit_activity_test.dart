import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/saveload/save_load.dart';

import 'test_support.dart';

class _World extends GameState {
  int scans = 0;
  @override
  List<Site> get sites {
    scans++;
    return super.sites;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final previous = gameState;
    addTearDown(() => gameState = previous);
  });

  test('repeated visit descriptions reuse the current world index', () {
    final world = _World();
    gameState = world;
    final city = City('Home', 'H', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.warehouse,
      SiteType.bank,
    ]);
    final bank = city.sites.last;
    final trip = Activity(ActivityType.visit, idString: bank.idString);
    expect(trip.location, same(bank));
    world.scans = 0;
    for (var i = 0; i < 50; i++) {
      expect(trip.description, 'Visiting ${bank.name}');
    }
    trip.idString = city.sites.first.idString;
    expect(trip.location, same(city.sites.first));
    expect(world.scans, 0);
    gameState = GameState();
    expect(trip.location, isNull);
  });

  test('unassigned or non-site IDs never match another destination', () {
    final world = _World();
    gameState = world;
    final trip = Activity(ActivityType.visit);
    expect(trip.location, isNull);
    expect(world.scans, 0);
    trip.idString = 'District0';
    expect(trip.location, isNull);
  });

  test('a warmed index includes sites added to legacy campaigns', () {
    final data = jsonDecode(
      File('test/saves/felix_1_0.json').readAsStringSync(),
    );
    final save = SaveFile.fromJson(data);
    gameState = GameState.fromJson(save.saveData);
    final before = siteMap.length;
    applyBugFixes(save.version);
    expect(siteMap.length, greaterThan(before));
    final added = sites.firstWhere((s) => s.type == SiteType.nursingHome);
    final trip = Activity(ActivityType.visit, idString: added.idString);
    expect(trip.location, same(added));
  });
}
