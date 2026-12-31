import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activate_regulars.dart';
import 'package:lcs_new_age/common_actions/equipment.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/loot.dart';
import 'package:lcs_new_age/items/loot_type.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;
  final screens = <String>[];

  @override
  Future<String> getkey() async {
    screens.add(buffer.map((r) => r.map((c) => c.glyph).join()).join('\n'));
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
    final city = City('Seattle', 'SEA', '');
    cities.add(city);
    city.addDistrict('Downtown', '').addSites([SiteType.warehouse]);
    city.districts.single.addSites([SiteType.warehouse]);
    activeSite = sites.last;
    activeSite!.siege.activeSiegeType = SiegeType.police;
    squads.add(Squad());
    activeSquad = squads.single;
    Creature()
      ..name = 'One'
      ..location = sites.first
      ..base = sites.first
      ..squad = activeSquad;
  });

  test('base equipment cannot retrieve from a previous site', () async {
    final item = Weapon('WEAPON_22_REVOLVER');
    sites.last.loot.add(item);
    final input = _Input(['y', 'a', 'Enter', 'Enter']);
    console = input;
    await equip(sites.first.loot);
    expect(sites.first.loot, isEmpty);
    expect(sites.last.loot, [item]);
    expect(input.screens.first, isNot(contains('Y - Get things')));
  });

  test('individual equipment cannot stash gear at a previous site', () async {
    final item = Weapon('WEAPON_22_REVOLVER');
    sites.first.loot.add(item);
    final input = _Input(['z', 'a', 'Enter', 'Enter']);
    console = input;
    await equipLiberal(squads.single.members.single);
    // If Z was ignored, A equips the local weapon normally.
    expect(sites.last.loot, isEmpty);
    expect(squads.single.members.single.weapon.typeName, item.typeName);
    expect(input.screens.first, isNot(contains('Z - Stash things')));
  });

  test('viewing a safehouse leaves unrelated stacks untouched', () async {
    final stock = sites.last.loot;
    stock.addAll([Loot(LootTypeIds.dirtySock), Loot(LootTypeIds.dirtySock)]);
    console = _Input(['Enter']);
    await equip(sites.first.loot);
    expect(stock.map((i) => i.stackSize), [1, 1]);
  });
}
