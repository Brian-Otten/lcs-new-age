import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/base_mode.dart' show CantSeeReason;
import 'package:lcs_new_age/basemode/blind_time_log.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/justice/prison.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature prisoner;
  setUp(() {
    final oldState = gameState;
    addTearDown(() {
      gameState = oldState;
      clearBlindLog();
      reseedRNG();
    });
    gameState = GameState()..cantSeeReason = CantSeeReason.prison;
    // Fail the Heart check and have less Wisdom than Heart.
    prisoner = Creature()
      ..align = Alignment.liberal
      ..birthDate = DateTime(gameState.date.year - 25)
      ..rawAttributes[Attribute.heart] = 4
      ..rawAttributes[Attribute.wisdom] = 1;
  });

  test('rehabilitation applies the reported Wisdom gain', () async {
    await rehabilitation(prisoner);
    expect(prisoner.rawAttributes[Attribute.wisdom], 2);
    expect(prisoner.juice, 0);
  });

  for (final (before, after) in [(70, 20), (10, 0)]) {
    test('rehabilitation reduces $before juice to $after', () async {
      prisoner.juice = before;
      reseedRNG(seed: 2); // Select the juice loss outcome.
      await rehabilitation(prisoner);
      expect(prisoner.juice, after);
      expect(prisoner.rawAttributes[Attribute.wisdom], 1);
    });
  }
}
