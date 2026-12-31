import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/loot.dart';
import 'package:lcs_new_age/items/loot_type.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/monthly/lcs_monthly.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.events);
  final List<Object> events;

  @override
  Future<String> getkey() async {
    final event = events.removeAt(0);
    if (event case (int y, int x)) {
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
  });

  for (final x in [0, 6]) {
    test('clicking the document at column $x publishes one copy', () async {
      final item = Loot(LootTypeIds.amRadioFiles, stackSize: 2);
      sites.single.loot.add(item);
      console = _Input([(2, x), 'Enter']);
      expect(await chooseSpecialEdition(), same(item.type));
      expect(sites.single.loot.single.stackSize, 1);
    });
  }

  test('backing out leaves the document in storage', () async {
    final item = Loot(LootTypeIds.judgeFiles);
    sites.single.loot.add(item);
    console = _Input(['Enter']);
    expect(await chooseSpecialEdition(), isNull);
    expect(sites.single.loot.single, same(item));
    expect(item.stackSize, 1);
  });
}
