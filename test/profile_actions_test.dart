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
  late Creature member;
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
    member = Creature()
      ..align = Alignment.liberal
      ..location = sites.first
      ..base = sites.first;
    pool.add(member);
  });

  test('a sleeper profile cannot assign a regular task', () async {
    member.sleeperAgent = true;
    final input = _Input(['a', 'a', 'Enter', 'Enter', 'Enter']);
    console = input;
    await reviewMode(ReviewMode.sleepers);
    expect(input.screens[1], isNot(contains('Assign a Task')));
    expect(input.screens.join(), isNot(contains('Taking Action')));
  });

  test('an active member can still open the task menu', () async {
    final input = _Input(['a', 'a', 'Enter', 'Enter', 'Enter']);
    console = input;
    await reviewMode(ReviewMode.liberals);
    expect(input.screens[1], contains('Assign a Task'));
    expect(input.screens[2], contains('Taking Action'));
  });

  test('a stale recruiter id does not crash the hidden K action', () async {
    member.hireId = 9999;
    final input = _Input(['a', 'k', 'Enter']);
    console = input;
    await reviewMode(ReviewMode.liberals);
    expect(input.screens[1], isNot(contains('Kill LCS Member')));
    expect(member.alive, isTrue);
  });
}
