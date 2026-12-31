import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/ammo.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/chase_sequence.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(String action)
    : keys = [' ', 'e', '1', 's', 'Enter', action, ...List.filled(15, ' ')];
  final List<String> keys;

  @override
  Future<String> getkey() async => keys.removeAt(0);
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature runner;

  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState();
    final city = City('Washington', 'DC', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.warehouse,
      SiteType.policeStation,
    ]);
    runner = Creature()
      ..location = sites.first
      ..base = sites.first
      ..align = Alignment.liberal
      ..birthDate = DateTime(1995)
      ..rawAttributes[Attribute.agility] = 20
      ..equippedWeapon = (Weapon('WEAPON_22_REVOLVER')
        ..loadedAmmoId = 'AMMO_22'
        ..ammo = 6)
      ..spareAmmo = Ammo('AMMO_22', stackSize: 9)
      ..equippedClothing = (Clothing('CLOTHING_CLOTHES')..bloody = true);
    pool.add(runner);
    reseedRNG(seed: 123);
  });

  for (final inSquad in [false, true]) {
    test(
      'equipment taken off during a solo escape survives saving (squad: $inSquad)',
      () async {
        if (inSquad) {
          squads.add(Squad());
          runner.squad = squads.single;
        }
        console = _Input('d');

        expect(await soloChaseSequence(runner, 1), ChaseOutcome.escape);

        expect(runner.equippedWeapon, isNull);
        expect(runner.equippedClothing, isNull);
        expect(runner.spareAmmo, isNull);
        cleanGoneSquads();
        gameState = GameState.fromJson(jsonDecode(jsonEncode(gameState)));
        expect(squads, hasLength(inSquad ? 1 : 0));
        final loot = sites.first.loot;
        expect(loot, hasLength(3));
        expect(loot.whereType<Weapon>().single.ammo, 6);
        expect(loot.whereType<Ammo>().single.stackSize, 9);
        expect(loot.whereType<Clothing>().single.bloody, isTrue);
      },
    );
  }

  test('surrender does not transfer confiscated items to the base', () async {
    console = _Input('g');

    expect(await soloChaseSequence(runner, 1), ChaseOutcome.capture);

    expect(sites.first.loot, isEmpty);
    expect(runner.location, same(sites.last));
  });
}
