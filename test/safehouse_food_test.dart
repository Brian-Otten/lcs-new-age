import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/base_mode.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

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
    console = Console();
    final city = City('Test', 'T', '');
    cities.add(city);
    city.addDistrict('Center', '').addSites([SiteType.warehouse]);
  });

  String draw() {
    printLocation(sites.first);
    return console.buffer
        .map((row) => row.map((c) => c.glyph).join())
        .join('\n');
  }

  test('the food estimate counts the same people as the siege', () {
    final site = sites.first;
    site.compound.rations = 6;
    pool.addAll([
      Creature()
        ..align = Alignment.liberal
        ..location = site,
      Creature()
        ..align = Alignment.conservative
        ..location = site,
      Creature()
        ..align = Alignment.liberal
        ..location = site
        ..alive = false,
    ]);
    final screen = draw();
    expect(screen, contains('1 Eating'));
    expect(screen, contains('6 days of Food Left.'));
    expect(screen, isNot(contains('only a few days')));
  });

  test('no diners means no shortage warning or remaining day estimate', () {
    final screen = draw();
    expect(screen, contains('0 Eating'));
    expect(screen, isNot(contains('Food Left')));
    expect(screen, isNot(contains('Not Enough Food')));
  });

  test('one remaining day agrees with the shortage message', () {
    sites.first.compound.rations = 1;
    pool.add(
      Creature()
        ..align = Alignment.liberal
        ..location = sites.first,
    );
    final screen = draw();
    expect(screen, contains('1 day of Food Left.'));
    expect(screen, contains('only a few days'));
  });
}
