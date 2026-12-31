import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/base_mode.dart' show CantSeeReason;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/constitution.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/politics/politics.dart';
import 'package:lcs_new_age/politics/views.dart';

import 'test_support.dart';

class _CountingPolitics extends Politics {
  int polls = 0;

  @override
  double publicMood() {
    polls++;
    return super.publicMood();
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late _CountingPolitics campaign;
  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    campaign = _CountingPolitics();
    gameState = GameState()
      ..cantSeeReason = CantSeeReason.hiding
      ..politics = campaign;
    house.fillRange(0, house.length, DeepAlignment.eliteLiberal);
    senate.fillRange(0, senate.length, DeepAlignment.moderate);
    publicOpinion.updateAll((_, _) => 50);
  });

  test('senators share one general poll and refresh it next vote', () async {
    const level = DeepAlignment.eliteLiberal;
    await ratifyConstitutionalAmendment(level);
    expect(campaign.polls, 1);
    publicOpinion.updateAll((_, _) => 90);
    await ratifyConstitutionalAmendment(level);
    expect(campaign.polls, 2);
  });

  test('a law-specific state vote does not replace the Senate poll', () async {
    publicOpinion[View.deathPenalty] = 100;
    await ratifyConstitutionalAmendment(
      DeepAlignment.eliteLiberal,
      lawview: Law.deathPenalty,
    );
    expect(campaign.polls, 1);
  });
}
