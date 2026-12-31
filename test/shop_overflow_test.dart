import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/sitemode/shop.dart';

import 'test_support.dart';

class _Input extends Console {
  // Liberal Tools, second page, last item, return to the store, leave.
  final keys = ['t', ']', 'b', 'Enter', 'Enter'];

  @override
  Future<String> getkey() async => keys.removeAt(0);
}

void main() {
  setUpAll(ensureGameDataLoaded);

  for (final carried in [0, 9, 10]) {
    test('buying with $carried throwables delivers exactly one item', () async {
      final oldState = gameState;
      final oldConsole = console;
      addTearDown(() {
        gameState = oldState;
        console = oldConsole;
      });
      console = _Input();
      gameState = GameState();
      final city = City('Seattle', 'SEA', '');
      cities.add(city);
      city.addDistrict('Downtown', '').addSites([SiteType.warehouse]);
      squads.add(Squad());
      activeSquad = squads.single;
      final buyer = Creature()
        ..name = 'Buyer'
        ..base = sites.single
        ..location = sites.single
        ..squad = activeSquad;
      const item = 'WEAPON_MOLOTOV';
      if (carried > 0) buyer.equippedWeapon = Weapon(item, stackSize: carried);
      ledger.forceSetFunds(100);

      await shopTypes['PAWNSHOP']!.enter(squads.single);

      expect(ledger.funds, 95);
      expect(buyer.weapon.typeName, item);
      expect(buyer.weapon.stackSize, carried == 10 ? 10 : carried + 1);
      final loot = sites.single.loot;
      if (carried == 10) {
        expect(loot.single.typeName, item);
        expect(loot.single.stackSize, 1);
      } else {
        expect(loot, isEmpty);
      }
    });
  }
}
