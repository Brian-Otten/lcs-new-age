import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/review_mode.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/loot.dart';
import 'package:lcs_new_age/items/loot_type.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;
  final screens = <String>[];

  @override
  Future<KeyEvent> getKeyEvent() async {
    screens.add(buffer.map((row) => row.map((c) => c.glyph).join()).join('\n'));
    return KeyDownEvent(
      logicalKey: LogicalKeyboardKey.keyA,
      physicalKey: PhysicalKeyboardKey.keyA,
      character: keys.removeAt(0),
      timeStamp: Duration.zero,
    );
  }
}

class _CountedLoot extends Loot {
  _CountedLoot() : super(LootTypeIds.fineCloth);
  int reads = 0;

  @override
  LootType get type {
    reads++;
    return super.type;
  }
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
    city.addDistrict('Center', '').addSites(List.filled(6, SiteType.warehouse));
  });

  test('navigation and squad selection leave inventory stacks alone', () async {
    for (var i = 0; i < 16; i++) {
      squads.add(Squad()..name = 'Team $i');
    }
    final items = <_CountedLoot>[];
    for (final site in sites) {
      final item = _CountedLoot();
      items.add(item);
      site.loot.add(item);
    }
    sites.last.siege.activeSiegeType = SiegeType.police;
    final input = _Input([']', '[', 'b', ']', 'x']);
    console = input;
    await reviewAssetsAndFormSquads();
    expect(input.screens.last, contains('Move Equipment (5)'));
    expect(activeSquad, same(squads[1]));
    expect(items.fold<int>(0, (n, item) => n + item.reads), items.length);
  });

  test('moving like stacks together refreshes the count on return', () async {
    sites[0].loot.add(Loot(LootTypeIds.fineCloth, stackSize: 2));
    sites[1].loot.add(Loot(LootTypeIds.fineCloth, stackSize: 3));
    final input = _Input(['8', '2', 'a', 'x', 'x']);
    console = input;
    await reviewAssetsAndFormSquads();
    expect(input.screens.first, contains('Move Equipment (2)'));
    expect(input.screens.last, contains('Move Equipment (1)'));
    expect(sites[0].loot, isEmpty);
    expect(sites[1].loot.single.stackSize, 5);
  });
}
