import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/flag.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/flag.dart';
import 'package:lcs_new_age/items/flag_type.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';

import 'test_support.dart';

class _CountingFlag extends Flag {
  _CountingFlag(super.typeName);
  int reads = 0;
  @override
  FlagType get type {
    reads++;
    return super.type;
  }
}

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

  test(
    'opening the menu reads each stored flag only once across redraws',
    () async {
      final flag = _CountingFlag(flagTypes.values.first.idName);
      sites.first.loot.add(flag);
      console = _Input(['?', '?', 'Escape']);
      await selectAndFlyFlag(sites.first);
      expect(flag.reads, 1);
      expect(sites.first.hasFlag, isFalse);
    },
  );

  test(
    'switching during a siege uses a stored flag and stows the old one',
    () async {
      final home = sites.first;
      final first = flagTypes.values.first;
      final other = flagTypes.values.last;
      home.hasFlag = true;
      home.flyingFlagId = other.idName;
      home.loot.add(Flag.fromType(first, stackSize: 2));
      final funds = ledger.funds;
      console = _Input(['a', 'Enter']);
      await selectAndFlyFlag(home, ownedOnly: true);
      expect(home.flyingFlag, same(first));
      expect(
        home.loot.map((i) => i.typeName),
        unorderedEquals([first.idName, other.idName]),
      );
      expect(home.loot.every((i) => i.stackSize == 1), isTrue);
      expect(ledger.funds, funds);
    },
  );

  test('an empty stack cannot be flown from storage', () async {
    final home = sites.first;
    home.loot.add(Flag.fromType(flagTypes.values.first, stackSize: 0));
    console = _Input(['a', 'Enter']);
    await selectAndFlyFlag(home, ownedOnly: true);
    expect(home.hasFlag, isFalse);
  });
}
