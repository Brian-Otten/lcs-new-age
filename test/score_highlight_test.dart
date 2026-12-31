import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/title_screen/game_over.dart';
import 'package:lcs_new_age/title_screen/high_scores.dart';
import 'package:lcs_new_age/utils/colors.dart';

void main() {
  setUp(() {
    final old = console;
    addTearDown(() => console = old);
    console = Console();
  });

  HighScore entry(String slogan, Ending end) => HighScore.fromJson({
    'slogan': slogan,
    'endType': end.index,
    'month': 1,
    'year': 2026,
    'statKills': 1,
  });

  test('only the reloaded winning campaign gets a bright heading and text', () {
    final winner = entry('New', Ending.victory);
    final scores = HighScores()
      ..scoreList.addAll([entry('Old', Ending.victory), winner, winner]);
    drawHighScores(HighScores.fromJson(scores.toJson()), winner);
    expect(console.buffer[2][0].foreground, green);
    expect(console.buffer[3][0].foreground, lightGray);
    expect(console.buffer[6][0].foreground, lightGreen);
    expect(console.buffer[7][0].foreground, lightGreen);
    expect(console.buffer[11][0].foreground, lightGray);
  });

  test('the ending and statistics distinguish tied scores', () {
    final last = entry('Tie', Ending.dead);
    final scores = HighScores()
      ..scoreList.addAll([
        entry('Tie', Ending.prison),
        entry('Tie', Ending.dead)..statMartyrs = 1,
        last,
      ]);
    drawHighScores(HighScores.fromJson(scores.toJson()), last);
    expect(console.buffer[3][0].foreground, lightGray);
    expect(console.buffer[7][0].foreground, lightGray);
    expect(console.buffer[11][0].foreground, darkRed);
    drawHighScores(scores);
    expect(console.buffer[11][0].foreground, lightGray);
  });
}
