import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/items/weapon_type.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/sitemode/shop.dart';

import 'test_support.dart';

class _Clicks extends Console {
  _Clicks(this.clicks);
  final List<(int, Object)> clicks;
  final itemKeys = <String?>[];

  @override
  Future<String> getkey() async {
    final title = buffer.first.map((c) => c.glyph).join();
    if (title.startsWith('What will you sell?')) {
      itemKeys.add(buffer[10][6].mouseClickKey);
      itemKeys.add(buffer[10][32].mouseClickKey);
    }
    if (clicks.isEmpty) return 'Enter';
    final (y, target) = clicks.removeAt(0);
    final x = target is String
        ? buffer[y].map((c) => c.glyph).join().indexOf(target)
        : target as int;
    expect(x, greaterThanOrEqualTo(0), reason: 'missing $target on row $y');
    final key = buffer[y][x].mouseClickKey;
    expect(key, isNotNull, reason: 'inactive cell at ($y, $x)');
    handleMouseClick(y, x);
    return checkkey();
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
  });

  test('click through both pages and sell the last weapon by its title',
      () async {
    final inventory = sites.single.loot;
    inventory.addAll(
      weaponTypes.keys.map(Weapon.new).where((w) => w.fenceValue > 0).take(19),
    );
    inventory.sort();
    final selected = inventory.last;
    final amount = selected.stackFenceValue.round();
    console = _Clicks([(10, 40), (17, 53), (10, 6), (17, 1), (24, 1)]);

    await shopTypes['PAWNSHOP']!.sellLoot(squads.single);

    expect(inventory, hasLength(18));
    expect(inventory, isNot(contains(selected)));
    expect(ledger.funds, amount);
  });

  test('only eligible clothing receives a clickable row', () async {
    final protected = Clothing('CLOTHING_CHEAPSUIT')..bloody = true;
    final suit = Clothing('CLOTHING_CHEAPSUIT');
    sites.single.loot.addAll([protected, suit]);
    final clicks = _Clicks([(10, 40)]);
    console = clicks;
    await shopTypes['PAWNSHOP']!.sellLoot(squads.single);
    expect(sites.single.loot, hasLength(2));
    final suitFirst = sites.single.loot.first == suit;
    expect(clicks.itemKeys, suitFirst ? ['A', null] : [null, 'B']);
  });

  for (final (label, confirm) in [('Yes', true), ('No', false)]) {
    test('clicking $label on a bulk sale confirmation', () async {
      final item = Weapon('WEAPON_9MM_HANDGUN');
      sites.single.loot.add(item);
      final amount = item.stackFenceValue.round();
      console = _Clicks([(11, 1), (18, label)]);
      await shopTypes['PAWNSHOP']!.sellLoot(squads.single);
      expect(sites.single.loot, confirm ? isEmpty : [item]);
      expect(ledger.funds, confirm ? amount : 0);
    });
  }
}
