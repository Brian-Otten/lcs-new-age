import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/monthly/sleeper_update.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    addTearDown(() {
      gameState = oldState;
      reseedRNG();
    });
    gameState = GameState();
  });

  test(
    'a sleeper still acts after the founder leaves the first roster slot',
    () async {
      final founder = Creature();
      final sleeper = Creature()..sleeperAgent = true;
      pool.addAll([founder, sleeper]);
      pool.remove(founder);

      await updateSleepers({});

      expect(sleeper.infiltration, greaterThan(0));
    },
  );

  test(
    'living sleepers act once in reverse order, ignoring other members',
    () async {
      final first = Creature()..sleeperAgent = true;
      final ordinary = Creature();
      final dead = Creature()
        ..sleeperAgent = true
        ..alive = false;
      final last = Creature()..sleeperAgent = true;
      pool.addAll([first, ordinary, dead, last]);
      reseedRNG(seed: 55);
      final lastGain = 0.01 * lcsRandom(5) + 0.01;
      final firstGain = 0.01 * lcsRandom(5) + 0.01;
      reseedRNG(seed: 55);

      await updateSleepers({});

      expect(last.infiltration, lastGain);
      expect(first.infiltration, firstGain);
      expect(ordinary.infiltration, 0);
      expect(dead.infiltration, 0);
    },
  );
}
