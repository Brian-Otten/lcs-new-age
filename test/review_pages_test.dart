import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/review_mode.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;
  final screens = <String>[];

  @override
  Future<String> getkey() async {
    screens.add(buffer.map((row) => row.map((c) => c.glyph).join()).join('\n'));
    return keys.removeAt(0);
  }
}

void main() {
  setUp(() {
    final previous = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = previous;
      console = oldConsole;
    });
    gameState = GameState();
  });

  Future<List<String>> review(int count, List<String> keys) async {
    for (var i = 0; i < count; i++) {
      squads.add(Squad()..name = 'Team $i');
    }
    final input = _Input(keys);
    console = input;
    await reviewAssetsAndFormSquads();
    return input.screens;
  }

  test('twelve squads leave equipment on a reachable second page', () async {
    final pages = await review(12, [']', '[', 'x']);
    expect(pages.first, contains('A - Team 0'));
    expect(pages[1], contains('8 - Review and Move Equipment'));
    expect(pages[1], isNot(contains('A - Team 0')));
    expect(pages.last, pages.first);
  });

  test(
    'eleven squads and all eight categories exactly fill one page',
    () async {
      final pages = await review(11, [']', 'Right', 'x']);
      expect(pages.first, contains('8 - Review and Move Equipment'));
      expect(pages, everyElement(pages.first));
    },
  );

  test('arrow and bracket navigation use the same squad offset', () async {
    final pages = await review(20, ['Right', '[', ']', 'a', 'x']);
    expect(pages[1], contains('A - Team 19'));
    expect(pages[2], pages.first);
    expect(activeSquad, same(squads.last));
  });
}
