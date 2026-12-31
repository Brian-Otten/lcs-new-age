import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';

void main() {
  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState();
  });

  test('advance each calendar day once through a full year', () async {
    for (int day = 2; day <= 366; day++) {
      await advanceRosterDay();
      expect(gameState.date, DateTime(2023, 1, day));
    }
  });

  test('a shifted local save still reaches the first of the month', () async {
    // A midnight January start in Sydney drifts to 23:00 when DST ends.
    // Another 24 hours on September 30 then skips October 1 entirely.
    gameState.date = DateTime(2023, 9, 30, 23);
    await advanceRosterDay();
    expect(gameState.date, DateTime(2023, 10, 1));
  });

  test(
    'a local midnight before clocks go back advances to the next date',
    () async {
      gameState.date = DateTime(2023, 10, 29);
      await advanceRosterDay();
      expect(gameState.date, DateTime(2023, 10, 30));
    },
  );
}
