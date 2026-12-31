import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/base_mode.dart' show CantSeeReason;
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/congress.dart';
import 'package:lcs_new_age/politics/politics.dart';

import 'test_support.dart';

class _CongressConsole extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState()..cantSeeReason = CantSeeReason.other;
    politics.supremeCourtPurged = true;
    politics.termLimitsPassed = true;

    // Whichever bills are chosen, they will move left and face a veto.
    laws.updateAll((_, _) => DeepAlignment.moderate);
    exec[Exec.president] = DeepAlignment.archConservative;
  });

  List<DeepAlignment> chamber(int seats, int yes) => List.generate(
    seats,
    (i) =>
        i < yes ? DeepAlignment.eliteLiberal : DeepAlignment.archConservative,
  );

  test('the roll call waits for upcoming deadlines, never negative time', () async {
    final oldConsole = console;
    addTearDown(() => console = oldConsole);
    console = _CongressConsole();
    cantSeeReason = CantSeeReason.none;
    // Keep both chambers close, with no supermajority or new amendment.
    politics.house = chamber(435, 217);
    politics.senate = chamber(100, 50);
    final waits = <int>[];
    await runZoned(
      congress,
      zoneSpecification: ZoneSpecification(
        createTimer: (self, parent, zone, delay, callback) {
          waits.add(delay.inMilliseconds);
          return parent.createTimer(zone, Duration.zero, callback);
        },
      ),
    );
    expect(waits, everyElement(greaterThanOrEqualTo(0)));
    expect(waits, contains(inInclusiveRange(1, 499)));
  });

  test('290 House votes and 67 Senate votes override a veto', () async {
    politics.house = chamber(435, 290);
    politics.senate = chamber(100, 67);
    await congress();
    expect(laws.values, contains(DeepAlignment.liberal));
  });

  test('289 House votes fall short of an override', () async {
    politics.house = chamber(435, 289);
    politics.senate = chamber(100, 67);
    await congress();
    expect(laws.values, everyElement(DeepAlignment.moderate));
  });

  test('66 Senate votes fall short even with enough House votes', () async {
    politics.house = chamber(435, 290);
    politics.senate = chamber(100, 66);
    await congress();
    expect(laws.values, everyElement(DeepAlignment.moderate));
  });
}
