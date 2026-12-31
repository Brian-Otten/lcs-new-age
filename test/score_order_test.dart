import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/title_screen/game_over.dart';
import 'package:lcs_new_age/title_screen/high_scores.dart';

void main() {
  HighScore win(int year, int month) => HighScore.fromJson({
    'year': year,
    'month': month,
    'endType': Ending.victory.index,
  });

  test('victories sort chronologically including tied months', () {
    final feb = win(2026, 2);
    final dec = win(2025, 12);
    final jan = win(2026, 1);
    expect(feb.compareTo(win(2026, 2)), 0);
    final rows = [feb, dec, jan]..sort((a, b) => a.compareTo(b));
    expect(rows, [dec, jan, feb]);
  });

  test('a distant stored year cannot reverse the victory order', () {
    final normal = win(2026, 1);
    final remote = win(999999, 1);
    expect(normal.compareTo(remote), isNegative);
    expect(remote.compareTo(normal), isPositive);
  });
}
