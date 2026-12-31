import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/saveload/save_load.dart';
import 'package:lcs_new_age/title_screen/high_scores.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  SaveFile slot(String key, int campaign, int recruits) => SaveFile(
    gameId: key,
    version: '1.5.0',
    lastPlayed: null,
    saveData: {'uniqueGameId': campaign},
    gameState: GameState()
      ..uniqueGameId = campaign
      ..stats.recruits = recruits,
  );

  test(
    'a misplaced copy cannot count twice or replace current progress',
    () async {
      SharedPreferences.setMockInitialValues({});
      final saves = [slot('11', 22, 4), slot('22', 22, 8), slot('33', 33, 3)];
      for (final records in [saves, saves.reversed.toList()]) {
        final totals = await loadHighScores(savedGames: records);
        expect(totals.universalRecruits, 11);
      }
    },
  );

  test(
    'a misplaced campaign without a matching save does not add totals',
    () async {
      SharedPreferences.setMockInitialValues({});
      final totals = await loadHighScores(savedGames: [slot('11', 22, 4)]);
      expect(totals.universalRecruits, 0);
    },
  );
}
