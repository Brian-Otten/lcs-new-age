import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/review_mode.dart';
import 'package:lcs_new_age/common_actions/equipment.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/loot.dart';
import 'package:lcs_new_age/items/loot_type.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _BaseInput extends Console {
  // Select the tenth base, cycle back and choose the second, then assign A.
  _BaseInput([List<String>? keys])
      : keys = keys ?? ['0', '1', '0', '2', 'a', 'x'];

  final List<String> keys;

  @override
  Future<String> getkey() async => keys.removeAt(0);

  @override
  Future<KeyEvent> getKeyEvent() async => KeyDownEvent(
    logicalKey: LogicalKeyboardKey.keyA,
    physicalKey: PhysicalKeyboardKey.keyA,
    character: await getkey(),
    timeStamp: Duration.zero,
  );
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
    console = _BaseInput();
    final city = City('Test', 'T', '');
    cities.add(city);
    city
        .addDistrict('Center', '')
        .addSites(List.filled(10, SiteType.warehouse));
  });

  test(
    'More Bases wraps back to the first nine destinations for gear',
    () async {
      final item = Loot(LootTypeIds.fineCloth);
      sites.first.loot.add(item);
      await equipmentBaseAssign();
      expect(sites[1].loot, contains(item));
      expect(sites.last.loot, isEmpty);
    },
  );

  test('More Bases wraps for squadless members too', () async {
    final member = Creature()
      ..align = Alignment.liberal
      ..location = sites.first
      ..base = sites.first;
    pool.add(member);
    await assignNewBasesToTheSquadless();
    expect(member.base, same(sites[1]));
  });

  test('paging alone selects the first visible destination for gear', () async {
    final item = Loot(LootTypeIds.fineCloth);
    sites[1].loot.add(item);
    console = _BaseInput(['0', 'a', 'x']);
    await equipmentBaseAssign();
    expect(sites.last.loot, [item]);
    console = _BaseInput(['0', '1', '0', 'a', 'x']);
    await equipmentBaseAssign();
    expect(sites.first.loot, [item]);
  });

  test('squadless transfers follow the visible page in both directions',
      () async {
    final member = Creature()
      ..align = Alignment.liberal
      ..location = sites[1]
      ..base = sites[1];
    pool.add(member);
    console = _BaseInput(['0', 'a', 'x']);
    await assignNewBasesToTheSquadless();
    expect(member.base, same(sites.last));
    console = _BaseInput(['0', '1', '0', 'a', 'x']);
    await assignNewBasesToTheSquadless();
    expect(member.base, same(sites.first));
  });
}
