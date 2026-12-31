import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/review_mode.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;
  final screens = <String>[];

  @override
  Future<String> getkey() async {
    screens.add(buffer.map((row) => row.map((c) => c.glyph).join()).join('\n'));
    return keys.removeAt(0);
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
    city.addDistrict('Center', '').addSites([SiteType.warehouse]);
    for (final name in ['Zed', 'Amy', 'Lou']) {
      pool.add(
        Creature()
          ..name = name
          ..align = Alignment.liberal
          ..location = sites.first,
      );
    }
  });

  test(
    'sorting while placing a member does not replace the wrong row',
    () async {
      // Select Zed, sort by name, then place Zed at the middle row.
      final input = _Input(['z', 'a', 't', 'b', 'z', 'b', 'Enter']);
      console = input;
      await reviewMode(ReviewMode.liberals);
      final list = input.screens.last;
      expect(list, contains('A - Amy'));
      expect(list, contains('B - Zed'));
      expect(list, contains('C - Lou'));
      expect(pool.map((p) => p.name), ['Amy', 'Zed', 'Lou']);
    },
  );

  test('ordinary reordering moves a member both down and up', () async {
    console = _Input(['z', 'a', 'z', 'c', 'z', 'b', 'z', 'a', 'Enter']);
    await reviewMode(ReviewMode.liberals);
    expect(pool.map((p) => p.name), ['Lou', 'Amy', 'Zed']);
  });
}
