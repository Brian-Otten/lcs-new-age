import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/gamestate/crime_squad.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  late Map<String, dynamic> record;
  setUp(() {
    final original = gameState;
    addTearDown(() => gameState = original);
    gameState = GameState();
    final squad = Squad()..name = 'Stored group';
    squads.add(squad);
    final first = Creature()..name = 'First';
    final second = Creature()..name = 'Second';
    pool.addAll([first, second]);
    second.squad = squad;
    first.squad = squad;
    record = jsonDecode(jsonEncode(gameState.lcs));

    gameState = GameState()..nextSquadId = 57;
    pool.add(Creature()..name = 'Same ID in another game');
  });

  test('stored squads use their own roster, even before switching games', () {
    final preview = CrimeSquad.fromJson(record);
    final squad = preview.squads.single;
    expect(squad.members, orderedEquals(preview.pool.reversed));
    expect(squad.members.first.name, 'Second');
    expect(squad.members.last, isNot(same(pool.single)));
    expect(jsonDecode(jsonEncode(preview)), record);
    expect(gameState.nextSquadId, 57);
  });

  test('a preview round trip keeps the roster when the live pool is empty', () {
    pool.clear();
    final preview = CrimeSquad.fromJson(record);
    final next = CrimeSquad.fromJson(jsonDecode(jsonEncode(preview)));
    final squad = next.squads.single;
    expect(squad.members, orderedEquals(next.pool.reversed));
    gameState.lcs = next;
    next.pool.last.squad = null;
    expect(squad.members, [next.pool.first]);
    expect(squad.toJson()['members'], [next.pool.first.id]);
  });

  test('a stale member ID skips only the missing person', () {
    final saved = (record['squads'] as List).single as Map<String, dynamic>;
    saved['members'] = [1, 120, 0];
    final preview = CrimeSquad.fromJson(record);
    expect(preview.squads.single.members, orderedEquals(preview.pool.reversed));
  });

  test('a missing squad ID cannot borrow an ID from another game', () {
    final saved = (record['squads'] as List).single as Map<String, dynamic>;
    saved.remove('id');
    expect(() => CrimeSquad.fromJson(record), throwsA(isA<TypeError>()));
    expect(gameState.nextSquadId, 57);
    expect(Squad.temporary().id, -1);
    expect(Squad().id, 57);
  });
}
