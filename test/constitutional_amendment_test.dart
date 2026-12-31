import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/base_mode.dart' show CantSeeReason;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/constitution.dart';
import 'package:lcs_new_age/politics/states.dart' as us;
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _VotingState extends us.State {
  _VotingState(this.mood) : super('Test state', 0);

  final double mood;

  @override
  double rollMood(double baseMood) => mood;
}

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

  group('constitutional vote thresholds', () {
    setUp(() {
      final original = us.states.toList();
      addTearDown(() => us.states.setAll(0, original));
      us.states.fillRange(0, us.states.length, _VotingState(100));
      house.fillRange(0, house.length, DeepAlignment.eliteLiberal);
      senate.fillRange(0, senate.length, DeepAlignment.eliteLiberal);
    });

    test('the House needs 290 of 435 votes', () async {
      house.fillRange(289, house.length, DeepAlignment.archConservative);
      const level = DeepAlignment.eliteLiberal;
      expect(await ratifyConstitutionalAmendment(level), isFalse);
      house[289] = level;
      expect(await ratifyConstitutionalAmendment(level), isTrue);
    });

    test('the Senate needs 67 of 100 votes', () async {
      senate.fillRange(66, senate.length, DeepAlignment.archConservative);
      const level = DeepAlignment.eliteLiberal;
      expect(await ratifyConstitutionalAmendment(level), isFalse);
      senate[66] = level;
      expect(await ratifyConstitutionalAmendment(level), isTrue);
    });

    test('ratification needs 38 of 50 states even by convention', () async {
      us.states.fillRange(37, us.states.length, _VotingState(0));
      for (final bypass in [false, true]) {
        us.states[37] = _VotingState(0);
        Future<bool> vote() => ratifyConstitutionalAmendment(
          DeepAlignment.eliteLiberal,
          bypassCongress: bypass,
        );
        expect(await vote(), isFalse);
        us.states[37] = _VotingState(100);
        expect(await vote(), isTrue);
      }
    });
  });
}
