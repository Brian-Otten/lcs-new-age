import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/invest_in_location.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/compound_upgrades.dart';
import 'package:lcs_new_age/location/location_type.dart';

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
    final previous = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = previous;
      console = oldConsole;
    });
    gameState = GameState();
    final city = City('Test', 'T', '');
    cities.add(city);
    city.addDistrict('Center', '').addSites([SiteType.warehouse]);
  });

  test('buying a front keeps the original site names for later', () async {
    final site = sites.first;
    final original = (site.name, site.shortName);
    ledger.forceSetFunds(CompoundUpgrade.businessFront.price);
    console = _Input(['f', 'Enter']);
    await investInLocation(site);
    expect(site.businessFront, isTrue);
    expect(site.getName(short: true), site.frontShortName);
    expect(site.getName(), site.frontName);
    expect((site.name, site.shortName), original);
    CompoundUpgrade.businessFront.removeFrom(site);
    expect(site.getName(), original.$1);
    expect(site.getName(short: true), original.$2);
  });

  test('resetting the site also clears its front names', () {
    final site = sites.first
      ..businessFront = true
      ..frontName = 'Sample Company'
      ..frontShortName = 'Sample';
    site.init();
    expect(site.businessFront, isFalse);
    expect(site.frontName, isNull);
    expect(site.frontShortName, isNull);
  });

  test('removing an older front restores the original short label', () {
    final site = sites.first
      ..businessFront = true
      ..frontName = 'Sample Company'
      ..shortName = 'Sample';
    site.businessFront = false;
    expect(site.getName(short: true), site.type.shortName);
    expect(site.getName(), site.name);
  });
}
