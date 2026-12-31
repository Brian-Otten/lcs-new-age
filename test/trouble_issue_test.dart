import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/activities/trouble.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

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
      reseedRNG();
    });
    gameState = GameState();
    console = _Input();
  });

  // The same initial roll should produce a different protest only after
  // the practice targeted by the leaflets is abolished.
  for (final (law, issue, replacement, seed) in [
    (Law.deathPenalty, View.deathPenalty, View.healthcare, 77),
    (Law.torture, View.torture, View.retirement, 130),
  ]) {
    for (final abolished in [false, true]) {
      test(
        abolished
            ? 'reroll a protest about abolished $issue'
            : 'keep a protest about active $issue',
        () async {
          laws[law] = abolished
              ? DeepAlignment.eliteLiberal
              : DeepAlignment.moderate;
          final activist = Creature()..align = Alignment.liberal;
          pool.add(activist);
          reseedRNG(seed: seed);
          await doActivityTrouble([activist]);
          final influenced = politics.backgroundInfluence.entries
              .where((entry) => entry.value > 0)
              .map((entry) => entry.key);
          expect(influenced, [if (abolished) replacement else issue]);
          expect(activist.juice, 1);
        },
      );
    }
  }
}
