import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/base_mode.dart' show CantSeeReason;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/congress.dart';
import 'package:lcs_new_age/politics/elections.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/politics/politics.dart';

import 'test_support.dart';

class _CountingPolitics extends Politics {
  final calls = <Law, int>{};

  @override
  double publicSupportForLaw(Law law) {
    calls.update(law, (count) => count + 1, ifAbsent: () => 1);
    return super.publicSupportForLaw(law);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late _CountingPolitics campaign;
  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    campaign = _CountingPolitics()..termLimitsPassed = true;
    gameState = GameState()
      ..cantSeeReason = CantSeeReason.other
      ..politics = campaign;
    laws.updateAll((_, _) => DeepAlignment.moderate);
    campaign.publicOpinion.updateAll((_, _) => 100);
  });

  test('ballot measures poll once per law and refresh next election', () async {
    await ballotMeasures();
    expect(laws.values, contains(DeepAlignment.liberal));
    expect(campaign.calls.keys, unorderedEquals(Law.values));
    expect(campaign.calls.values, everyElement(1));

    laws.updateAll((_, _) => DeepAlignment.moderate);
    campaign.publicOpinion.updateAll((_, _) => 0);
    await ballotMeasures();
    expect(laws.values, contains(DeepAlignment.conservative));
    expect(campaign.calls.values, everyElement(2));
  });

  test(
    'both chambers share the poll taken when each bill was proposed',
    () async {
      campaign.house.fillRange(
        0,
        campaign.house.length,
        DeepAlignment.moderate,
      );
      campaign.senate.fillRange(
        0,
        campaign.senate.length,
        DeepAlignment.moderate,
      );
      exec[Exec.president] = DeepAlignment.eliteLiberal;
      await congress();
      expect(laws.values, contains(DeepAlignment.liberal));
      expect(campaign.calls.keys, unorderedEquals(Law.values));
      expect(campaign.calls.values, everyElement(1));
    },
  );
}
