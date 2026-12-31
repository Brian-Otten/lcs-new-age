import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/review_mode.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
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
  });

  Creature member(String name, [Creature? boss]) {
    final recruit = Creature()
      ..name = name
      ..align = Alignment.liberal
      ..juice = 1000
      ..boss = boss;
    pool.add(recruit);
    return recruit;
  }

  test('unused promotion shortcuts on a short roster are harmless', () async {
    member('Chief');
    console = _Input(['b', 's', 'Enter']);
    await promoteliberals();
    expect(pool.single.hireId, isNull);
  });

  test('T cannot promote a recruit hidden on the next page', () async {
    for (var i = 0; i < 17; i++) {
      member('Other $i');
    }
    final chief = member('Chief');
    final boss = member('Boss', chief);
    final recruit = member('Recruit', boss);
    console = _Input(['t', 'Enter']);
    await promoteliberals();
    expect(recruit.boss, same(boss));

    console = _Input([']', 'a', 'Enter']);
    await promoteliberals();
    expect(recruit.boss, same(chief));
  });
}
