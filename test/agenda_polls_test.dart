import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/liberal_agenda.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/views.dart';

import 'test_support.dart';

class _PollConsole extends Console {
  final rows = <String>[];
  final keys = [']', ']', ' '];

  @override
  Future<String> getkey() async {
    if (keys.length < 3) {
      rows.addAll(
        buffer
            .map((row) => row.map((cell) => cell.glyph).join())
            .where((line) => RegExp(r'^\d+\.\d% ').hasMatch(line)),
      );
    }
    return keys.removeAt(0);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  test('the two polling pages show each issue exactly once', () async {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState()..ccsState = CCSStrength.active;
    final screen = _PollConsole();
    console = screen;
    await liberalAgenda();
    expect(screen.rows, hasLength(View.values.length));
    expect(screen.rows.toSet(), hasLength(View.values.length));
    expect(screen.rows[13], contains('stricter environmental regulations'));
    expect(screen.rows[14], contains('corporate malfeasance'));
  });
}
