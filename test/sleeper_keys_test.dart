import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activate_sleepers.dart';
import 'package:lcs_new_age/basemode/activities.dart';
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
    for (var i = 0; i < 10; i++) {
      pool.add(
        Creature()
          ..name = 'Agent $i'
          ..align = Alignment.liberal
          ..location = sites.first
          ..workLocation = sites.first
          ..sleeperAgent = true,
      );
    }
  });

  test('a hidden tenth shortcut cannot reassign the next page', () async {
    console = _Input(['j', 'c', 'Enter', 'Enter']);
    await activateSleepers();
    expect(pool.last.activity.type, ActivityType.none);
  });

  test('unlisted advocacy digits preserve a selected order', () async {
    console = _Input(['a', '2', '4', 'Enter']);
    await activateSleeper(pool.first);
    expect(pool.first.activity.type, ActivityType.sleeperLiberal);
  });

  test('unlisted espionage digits cannot clear or block a valid order',
      () async {
    console = _Input(['b', '2', '9', 'Enter']);
    await activateSleeper(pool.first);
    expect(pool.first.activity.type, ActivityType.sleeperEmbezzle);
    console = _Input(['b', '2', '4', '3', 'Enter']);
    await activateSleeper(pool.first);
    expect(pool.first.activity.type, ActivityType.sleeperSteal);
  });

  test(
    'the last visible agent and the first on the next page are selectable',
    () async {
      console = _Input([
        'i',
        'c',
        'Enter',
        ']',
        'b',
        'a',
        'c',
        'Enter',
        'Enter',
      ]);
      await activateSleepers();
      expect(pool[8].activity.type, ActivityType.sleeperJoinLcs);
      expect(pool.last.activity.type, ActivityType.sleeperJoinLcs);
    },
  );

  test(
    'the bulk menu still accepts J and ignores an unlisted activity',
    () async {
      console = _Input(['7', '8', 'j', 'Enter']);
      await activateSleepersBulk();
      expect(pool.last.activity.type, ActivityType.sleeperJoinLcs);
    },
  );
}
