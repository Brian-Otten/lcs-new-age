import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_actions/equipment.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/item.dart';
import 'package:lcs_new_age/items/loot.dart';
import 'package:lcs_new_age/items/loot_type.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/sitemode/shop.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.events);
  final List<Object> events;

  @override
  Future<String> getkey() async {
    final event = events.removeAt(0);
    if (event case (int y, int x)) {
      expect(buffer[y][x].mouseClickKey?.codePoint,
          x == 40 ? Key.escape : Key.enter);
      handleMouseClick(y, x);
      return checkkey();
    }
    return event as String;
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
    city.addDistrict('Downtown', '').addSites([SiteType.warehouse]);
    squads.add(Squad());
    activeSquad = squads.single;
    Creature()
      ..name = 'One'
      ..location = sites.first
      ..base = sites.first
      ..squad = activeSquad;
    sites.single.loot.add(Loot(LootTypeIds.cheapJewelry, stackSize: 5));
  });

  for (final (label, action, cancel) in <(String, Object, bool)>[
    ('Escape', 'Escape', true),
    ('Cancel button', (24, 40), true),
    ('Enter', 'Enter', false),
    ('Enter button', (24, 1), false),
    ('Space', ' ', false),
    ('X', 'x', false),
  ]) {
    test('$label on a pending safehouse transfer', () async {
      final destination = <Item>[];
      console = _Input(['a', '3', 'Enter', action, 'Enter']);
      await moveLoot(destination, sites.single.loot);
      expect(sites.single.loot.single.stackSize, cancel ? 5 : 2);
      if (cancel) {
        expect(destination, isEmpty);
      } else {
        expect(destination.single.stackSize, 3);
      }
    });

    test('$label on a pending selective sale', () async {
      console = _Input(['f', 'a', '3', 'Enter', action, 'Enter', 'Enter']);
      await shopTypes['PAWNSHOP']!.sellLoot(squads.single);
      expect(sites.single.loot.single.stackSize, cancel ? 5 : 2);
      expect(ledger.funds, cancel ? 0 : 150);
    });
  }
}
