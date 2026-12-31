import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/base_mode.dart' show CantSeeReason;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/elections.dart';
import 'package:lcs_new_age/politics/politics.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _TrackingPolitics extends Politics {
  final samples = <double>[];

  @override
  Map<DeepAlignment, double> voterSpread(double percentLiberal) {
    samples.add(percentLiberal);
    return super.voterSpread(percentLiberal);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  test(
    'presidential voter weights are reused only within each election',
    () async {
      final oldState = gameState;
      addTearDown(() {
        gameState = oldState;
        reseedRNG();
      });
      final campaign = _TrackingPolitics();
      gameState = GameState()
        ..cantSeeReason = CantSeeReason.other
        ..politics = campaign;
      // At most one spread per issue for each primary and the general election.
      final limit = View.issues.length * (PoliticalParty.values.length + 1);
      for (final (support, winner) in [
        (95.0, PoliticalParty.democrat),
        (5.0, PoliticalParty.republican),
      ]) {
        campaign.publicOpinion.updateAll((_, _) => support);
        campaign.samples.clear();
        reseedRNG(seed: 42);
        await presidentialElection();
        expect(campaign.presidentParty, winner);
        expect(campaign.samples, isNotEmpty);
        expect(campaign.samples, everyElement(support));
        expect(campaign.samples.length, lessThanOrEqualTo(limit));
      }
    },
  );
}
