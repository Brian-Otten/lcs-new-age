import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/base_mode.dart' show CantSeeReason;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/constitution.dart';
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
    gameState = GameState()..cantSeeReason = CantSeeReason.hiding;
    politics.publicOpinion.updateAll((_, _) => 100);
    reseedRNG(seed: 2);
  });

  test(
    'term limits ratified while hiding advance the amendment number',
    () async {
      final previous = politics.constitutionalAmendments;
      await tryToPassTermLimits();
      expect(politics.termLimitsPassed, isTrue);
      expect(politics.constitutionalAmendments, previous + 1);
    },
  );

  test('a rejected amendment leaves the number unchanged', () async {
    final previous = politics.constitutionalAmendments;
    house.fillRange(0, house.length, DeepAlignment.archConservative);
    final adopted = await ratifyConstitutionalAmendment(
      DeepAlignment.eliteLiberal,
    );
    expect(adopted, isFalse);
    expect(politics.constitutionalAmendments, previous);
  });
}
