import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/elections.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _ElectionConsole extends Console {
  @override
  Future<String> getkey() async => ' ';

  String get tally => buffer[20].map((cell) => cell.glyph).join();
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late _ElectionConsole screen;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      reseedRNG();
    });
    gameState = GameState();
    console = screen = _ElectionConsole();
    politics.termLimitsPassed = true;
    laws[Law.elections] = DeepAlignment.eliteLiberal;
    publicOpinion.updateAll((_, _) => 100);
    reseedRNG(seed: 17);
  });

  // Both shortened counts have a 60 ms budget. Delay the first displayed
  // frame beyond the deadline for the whole election.
  Future<void> delayedCount(Future<void> Function() count) => runZoned(
    count,
    zoneSpecification: ZoneSpecification(
      createTimer: (self, parent, zone, delay, callback) =>
          parent.createTimer(zone, const Duration(milliseconds: 80), callback),
    ),
  );

  test('a late House frame still shows the final net change', () async {
    politics.house = List.filled(12, DeepAlignment.archConservative);
    await delayedCount(houseElections);
    expect(screen.tally, contains('L+: +12'));
    expect(screen.tally, contains('C+: -12'));
  });

  test('a late Senate frame still shows the final net change', () async {
    politics.senate = List.filled(4, DeepAlignment.archConservative);
    await delayedCount(() => senateElections(0));
    expect(screen.tally, contains('C+: -2'));
  });
}
