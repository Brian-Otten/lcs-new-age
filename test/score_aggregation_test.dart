import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/title_screen/game_over.dart';
import 'package:lcs_new_age/title_screen/high_scores.dart';

void main() {
  test('each campaign contributes all eight totals exactly once', () {
    final game = GameState();
    game.stats
      ..recruits = 1
      ..martyrs = 2
      ..kills = 3
      ..kidnappings = 4
      ..flagsBought = 5
      ..flagsBurned = 6;
    game.ledger
      ..totalIncome = 7
      ..totalExpense = 8;
    final scores = HighScores(universalRecruits: 3, universalVictories: 1)
      ..addCampaign(game)
      ..addCampaign(game);
    expect(scores.universalRecruits, 5);
    expect(scores.universalMartyrs, 4);
    expect(scores.universalKills, 6);
    expect(scores.universalKidnappings, 8);
    expect(scores.universalFlagBuys, 10);
    expect(scores.universalFlagBurns, 12);
    expect(scores.universalFunds, 14);
    expect(scores.universalSpent, 16);
    expect(scores.universalVictories, 1);
    expect(scores.universalLosses, 0);
  });

  test('rank the earliest wins ahead of the highest scoring other endings', () {
    final scores = HighScores()..retainBestScores();
    for (final m in [2, 3, 7, 5, 4, 1, 6]) {
      scores.scoreList.add(
        HighScore.fromJson({
          'month': m,
          'year': 2024,
          'statFunds': m,
          'endType': (m <= 2 ? Ending.victory : Ending.dead).index,
        }),
      );
    }
    scores.retainBestScores();
    expect(scores.scoreList.map((s) => s.month), [1, 2, 7, 6, 5]);
    expect(HighScores.fromJson(scores.toJson()).wins, hasLength(2));
  });
}
