import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/disbanding.dart';
import 'package:lcs_new_age/basemode/liberal_agenda.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';

class _Input extends Console {
  int letter = 0;
  final months = <String>[];
  bool wait = false;

  String row(int y) => buffer[y].map((cell) => cell.glyph).join().trim();

  @override
  Future<String> getkey() async {
    if (row(24).startsWith('D - Disband')) {
      letter = 0;
      return 'd';
    }
    if (row(0).startsWith('Are you sure you want to disband')) {
      // The confirmation advances past separators automatically.
      final phrase = row(15).replaceAll(RegExp('[^a-zA-Z]'), '');
      return phrase[letter++];
    }
    expect(row(24), startsWith('R - Recreate'));
    months.add(row(0));
    return wait ? 'Enter' : 'r';
  }
}

void main() {
  late _Input input;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    final oldMonth = oldForceMonth;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      oldForceMonth = oldMonth;
    });
    oldForceMonth = -1;
    gameState = GameState()..date = DateTime(2023, 1, 2);
    console = input = _Input();
  });

  for (final (label, next, newGame) in [
    ('later that month', DateTime(2023, 1, 3), false),
    ('a year later', DateTime(2024, 1, 2), false),
    ('in a different campaign', DateTime(2023, 1, 2), true),
  ]) {
    test('recreating and disbanding $label offers R immediately', () async {
      expect(await liberalAgenda(), isTrue);
      expect(await showDisbandingScreen(), isFalse);
      if (newGame) gameState = GameState();
      gameState.date = next;
      expect(await liberalAgenda(), isTrue);
      expect(await showDisbandingScreen(), isFalse);
      expect(input.months, ['January 2023', 'January ${next.year}']);
    });
  }

  test('waiting skips daily prompts until the month changes', () async {
    expect(await liberalAgenda(), isTrue);
    input.wait = true;
    expect(await showDisbandingScreen(), isTrue);
    input.wait = false;
    gameState.date = DateTime(2023, 1, 3);
    expect(await showDisbandingScreen(), isTrue);
    gameState.date = DateTime(2023, 2, 1);
    expect(await showDisbandingScreen(), isFalse);
    expect(input.months, ['January 2023', 'February 2023']);
  });
}
