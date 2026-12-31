import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/loot.dart';
import 'package:lcs_new_age/items/loot_type.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/sitemode/shop.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;
  final canSell = <bool>[];

  @override
  Future<String> getkey() async {
    canSell.add(buffer.any((row) => row[1].mouseClickKey == 'S'));
    return keys.removeAt(0);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState();
    ledger.forceSetFunds(0);
    final city = City('Seattle', 'SEA', '');
    cities.add(city);
    city.addDistrict('Downtown', '').addSites([
      SiteType.warehouse,
      SiteType.warehouse,
    ]);
    squads.add(Squad());
    activeSquad = squads.single;
    Creature()
      ..name = 'One'
      ..location = sites.first
      ..base = sites.first
      ..squad = activeSquad;
    // Members can share a location while assigned to different homes.
    Creature()
      ..name = 'Two'
      ..location = sites.first
      ..base = sites.last
      ..squad = activeSquad;
  });

  for (final selective in [false, true]) {
    final mode = selective ? 'selective' : 'bulk';
    test('$mode sales use the home inventory of the chosen buyer', () async {
      final leaderItem = Loot(LootTypeIds.dirtySock);
      sites.first.loot.add(leaderItem);
      sites.last.loot.add(Loot(LootTypeIds.cheapJewelry));
      console = _Input([
        if (selective) 'b',
        '2',
        's',
        if (selective) ...['f', 'a', 'Enter'] else 'l',
        ' ',
        'Enter',
        'Enter',
      ]);

      await shopTypes['PAWNSHOP']!.enter(squads.single);

      expect(sites.first.loot, [leaderItem]);
      expect(sites.last.loot, isEmpty);
      expect(ledger.funds, 50);
    });
  }

  test('the Sell button follows the chosen buyer in both directions', () async {
    sites.last.loot.add(Loot(LootTypeIds.cheapJewelry));
    final input = _Input(['2', '1', 'Enter']);
    console = input;
    await shopTypes['PAWNSHOP']!.enter(squads.single);
    expect(input.canSell, [false, true, false]);
  });
}
