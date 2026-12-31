import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/disbanding.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/views.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState();
    console = Console();
  });

  int marker() {
    printMood();
    return console.buffer[22].indexWhere((cell) => cell.glyph == 'O');
  }

  test('media opinions do not move the public mood marker', () {
    publicOpinion.updateAll((_, _) => 60);
    for (final value in [0.0, 100.0]) {
      publicOpinion[View.amRadio] = value;
      publicOpinion[View.cableNews] = value;
      expect(politics.publicMood(), 60);
      expect(marker(), 32);
    }
  });

  test('the mood bar retains both endpoints', () {
    publicOpinion.updateAll((_, _) => 0);
    expect(marker(), 78);
    publicOpinion.updateAll((_, _) => 100);
    expect(marker(), 1);
  });
}
