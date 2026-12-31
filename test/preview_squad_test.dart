import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final previous = gameState;
    addTearDown(() => gameState = previous);
    gameState = GameState();
  });

  test('campaigns with the same active ID return their own squads', () {
    final live = Squad(id: 9);
    squads.add(live);
    activeSquad = live;
    final saved = Squad(id: 9);
    final preview = GameState();
    preview.lcs.squads.add(saved);
    preview.activeSquad = saved;
    expect(preview.activeSquad, same(saved));
    expect(activeSquad, same(live));
    preview.lcs.squads.clear();
    expect(preview.activeSquad, isNull);
    expect(activeSquad, same(live));
  });

  test(
    'a stale preview selection cannot become valid by changing the live squad',
    () {
      final preview = GameState()..activeSquadId = 35;
      expect(preview.activeSquad, isNull);
      squads.add(Squad(id: 35));
      expect(preview.activeSquad, isNull);
      preview.activeSquad = null;
      expect(preview.activeSquadId, -1);
    },
  );
}
