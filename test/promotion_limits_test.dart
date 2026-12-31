import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/level.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _Input extends Console {
  @override
  Future<String> getkey() async => ' ';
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
    console = _Input();
  });

  Creature member({Creature? boss, int juice = 0}) {
    final recruit = Creature()
      ..align = Alignment.liberal
      ..boss = boss
      ..juice = juice;
    pool.add(recruit);
    return recruit;
  }

  test('a Revolutionary at exactly 100 can succeed the founder', () async {
    final founder = member()..alive = false;
    final successor = member(boss: founder, juice: 100);
    final other = member(boss: founder, juice: 99);
    expect(levelTitle(successor.level, successor.align), 'Revolutionary');

    expect(await promoteSubordinates(founder), same(successor));
    expect(successor.boss, isNull);
    expect(other.boss, same(successor));
  });

  test('a recruit with one juice can replace a fallen supervisor', () async {
    final founder = member();
    final supervisor = member(boss: founder)..alive = false;
    final recruit = member(boss: supervisor);
    expect(await promoteSubordinates(supervisor), isNull);
    recruit.juice = 1;
    expect(await promoteSubordinates(supervisor), same(recruit));
    expect(recruit.boss, same(founder));
  });

  test(
    'the founder requires 100 and the first highest eligible recruit wins',
    () async {
      final founder = member()..alive = false;
      member(boss: founder, juice: 99);
      member(boss: founder, juice: 200)..brainwashed = true;
      expect(await promoteSubordinates(founder), isNull);
      member(boss: founder, juice: 100);
      final first = member(boss: founder, juice: 120);
      member(boss: founder, juice: 120);
      expect(await promoteSubordinates(founder), same(first));
    },
  );
}
